#!/usr/bin/env bash
# Needs PostgreSQL 16 programs. Makes a throwaway database without a network port and removes it.
set -euo pipefail
cd "$(dirname "$0")"
bin=${PG_BIN:-/usr/lib/postgresql/16/bin}
dir=$(mktemp -d); cp ./*.sql "$dir"
as() { if [ "$(id -u)" = 0 ]; then runuser -u postgres -- "$@"; else "$@"; fi; }
[ "$(id -u)" = 0 ] && chown -R postgres "$dir"
trap 'as "$bin/pg_ctl" -D "$dir/db" -m immediate stop >/dev/null 2>&1 || true; rm -rf "$dir"' EXIT
cd "$dir"
as "$bin/initdb" -D "$dir/db" -U postgres -A trust >/dev/null
as "$bin/pg_ctl" -D "$dir/db" -o "-k $dir -c listen_addresses=''" -l "$dir/log" -w start >/dev/null
sql() { as psql -X -q -v ON_ERROR_STOP=1 -h "$dir" -U postgres "$@"; }
sql -o /dev/null -f "$dir/verify.sql"
# Two phones send 40 times each at the same moment while a third keeps asking "what is new?".
send() { for n in $(seq 1 40); do echo "set role authenticated; set app.account='$1'; select send_records(u(100), jsonb_build_array(rec(100, $2, $3, $n)));"; done; }
send 00000000-0000-0000-0000-000000000001 11 61 | sql -o /dev/null & a=$!
send 00000000-0000-0000-0000-000000000004 14 64 | sql -o /dev/null & b=$!
after=4; got=0
for _ in $(seq 1 400); do
  read -r rows last < <(sql -At -F ' ' -c "select count(*), coalesce(max(nr), $after) from herd.records where farm = u(100) and nr > $after")
  [ "$((after + rows))" = "$last" ] || { echo "a number was skipped"; exit 1; }
  got=$((got + rows)); after=$last
  [ "$got" = 80 ] && break
done
wait "$a" "$b"
[ "$got" = 80 ] || { echo "got $got of 80"; exit 1; }
echo "Two phones at once: 80 records, none skipped, none doubled."
