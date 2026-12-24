#!/usr/bin/env bash
# Checks the online part of a shared farm in a database that is thrown away afterwards.
#
#   bash supabase/tests/run.sh         makes its own PostgreSQL 16, without a network port
#   bash supabase/tests/run.sh local   uses an empty local Supabase, after `supabase start`
#
# It can't be pointed at a real project, because it makes and deletes accounts.
set -euo pipefail
cd "$(dirname "$0")/.."
export PGOPTIONS="-c client_min_messages=warning"
work=$(mktemp -d)

if [ "${1:-}" = local ]; then
  trap 'rm -rf "$work"' EXIT
  sql() { PGPASSWORD=postgres psql -X -q -v ON_ERROR_STOP=1 -h 127.0.0.1 -p 54322 -U postgres "$@"; }
else
  bin=${PG_BIN:-/usr/lib/postgresql/16/bin}
  as_postgres() { if [ "$(id -u)" = 0 ]; then runuser -u postgres -- "$@"; else "$@"; fi; }
  if [ "$(id -u)" = 0 ]; then chown postgres "$work"; fi
  trap 'as_postgres "$bin/pg_ctl" -D "$work/db" -m immediate stop >/dev/null 2>&1 || true; rm -rf "$work"' EXIT
  as_postgres "$bin/initdb" -D "$work/db" -U postgres -A trust >/dev/null
  as_postgres "$bin/pg_ctl" -D "$work/db" -o "-k $work -c listen_addresses=''" -l "$work/log" -w start >/dev/null
  sql() { as_postgres psql -X -q -v ON_ERROR_STOP=1 -h "$work" -U postgres "$@"; }
  # What Supabase has from the start: accounts, the two roles, and its habit of opening every
  # new function to everyone. The migration has to close that again.
  sql <<'SQL'
    create role anon nologin;
    create role authenticated nologin;
    alter default privileges in schema public grant execute on functions to anon, authenticated;
    create schema auth;
    grant usage on schema auth to anon, authenticated;
    create table auth.users (id uuid primary key);
    create function auth.uid() returns uuid language sql stable as
      $$ select (nullif(current_setting('request.jwt.claims', true), '')::json ->> 'sub')::uuid $$;
SQL
fi

# The SQL that Gerrit pastes from the guide, so that the guide is tested too.
from_guide() { awk -v start="-- $1" 'index($0, start) == 1 {on = 1} /^```/ {on = 0} on' README.md; }
migration() { sql -o /dev/null < migrations/20261228000000_shared_farm.sql; }

migration
from_guide "Check" | sql -At | grep -qx "Ready: 5 closed tables, 9 functions, 0 open without an account"
sql -o /dev/null < tests/shared_farm.sql

# Two phones send 40 records each at the same moment, while a third keeps asking what is new.
# On a farm of its own, with accounts 21 and 22.
sql -o /dev/null <<'SQL'
  insert into auth.users (id) select test.id(i) from generate_series(21, 40) i;
  select test.sign_in(test.id(21));
  select share_farm(test.id(500), 'Busy farm', true, test.id(121));
  select invite(test.id(500), 'worker') as code \gset
  select test.sign_in(test.id(22));
  select * from join_farm(:'code', test.id(122));
SQL
send() { # account, first number, last number
  echo "select test.sign_in(test.id($1));"
  for n in $(seq "$2" "${3:-$2}"); do
    echo "select send_records(test.id(500), jsonb_build_array(test.record(test.id(500), test.id(1$1), test.id($1), $n)));"
  done
}
send 21 1 40 | sql -o /dev/null & first=$!
send 22 1 40 | sql -o /dev/null & second=$!
newest=0; got=0
for _ in $(seq 1 400); do
  read -r rows last < <(sql -At -F ' ' -c \
    "select count(*), coalesce(max(nr), $newest) from herd.records where farm = test.id(500) and nr > $newest")
  if [ "$((newest + rows))" != "$last" ]; then echo "A number was skipped."; exit 1; fi
  got=$((got + rows)); newest=$last
  if [ "$got" = 80 ]; then break; fi
done
wait "$first" "$second"
if [ "$got" != 80 ]; then echo "Got $got of 80 records."; exit 1; fi
echo "Two phones at once: 80 records, none skipped, none doubled."

# From here on, putting someone on a farm takes a moment, so that calls really overlap.
sql <<'SQL'
  create function test.slow() returns trigger language plpgsql as $$ begin perform pg_sleep(1); return new; end $$;
  create trigger slow after insert or update on herd.members for each row execute function test.slow();
SQL

# Eighteen people type the same code at the same moment.
code=$(sql -At -c "select test.sign_in(test.id(21))" -c "select invite(test.id(500), 'worker')" | tail -1)
tries=()
for account in $(seq 23 40); do
  sql -At -c "select test.sign_in(test.id($account))" -c "select person from join_farm('$code', test.id(1$account))" >> "$work/joined" &
  tries+=($!)
done
for try in "${tries[@]}"; do wait "$try"; done
joined=$(grep -c . "$work/joined" || true)
if [ "$joined" != 1 ]; then echo "$joined people got in with one code."; exit 1; fi
echo "One code, eighteen people at once: one got in."

# Someone sends a record while the farmer is removing them. The removal was first, so it counts.
sql -o /dev/null -c "select test.sign_in(test.id(21))" -c "select change_person(test.id(500), test.id(122), null)" & removal=$!
for _ in $(seq 1 100); do # until the removal holds the farm
  if [ "$(sql -At -c "select count(*) from pg_stat_activity where wait_event = 'PgSleep'")" = 1 ]; then break; fi
done
if send 22 41 | sql -o /dev/null 2>/dev/null; then echo "A removed person could still send."; exit 1; fi
wait "$removal"
echo "Removed while sending: refused."

# A second paste is refused, and so is a project that has other tables, such as the older app's.
# Taking it out leaves an empty project, where it can go in again.
if migration 2>/dev/null; then echo "It went in twice."; exit 1; fi
from_guide "Take out" | sql -o /dev/null
sql -c "create table public.older_app (id int)"
if migration 2>/dev/null; then echo "It went into a project that is in use."; exit 1; fi
sql -c "drop table public.older_app"
migration
from_guide "Take out" | sql -o /dev/null
sql -o /dev/null -c "drop schema test cascade" -c "delete from auth.users where id in (select lpad(i::text, 32, '0')::uuid from generate_series(1, 40) i)"
echo "Guide: checked, taken out and put in again."
