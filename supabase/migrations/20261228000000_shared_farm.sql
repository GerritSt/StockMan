-- The online part of a shared farm. Design: docs/architecture/sharing.md.
-- How to put it in a project, check it and take it out again: supabase/README.md.
--
-- It keeps the records of a farm in one order, for the people on that farm and for nobody else.
-- The tables are closed. The app can only call the nine functions in parts 3, 4 and 5.
--
--   1. Tables     farms, members, invites, wrong codes, records
--   2. Who asks   two checks that every function about one farm starts with
--   3. The farm   share_farm, my_farms
--   4. People     invite, cancel_invite, join_farm, farm_people, change_person
--   5. Records    send_records, fetch_records
--   6. Doors      who may call what
--
-- One rule keeps it safe when several phones call at once: whoever sends records, joins, or
-- changes a person first locks the row of that farm. So these happen one after the other.
--
-- Error codes for the app: 42501 = you may not do this, 22023 = this can't be done.

begin; -- everything or nothing

do $$
begin
  if exists (select 1 from pg_tables where schemaname = 'public') then
    raise exception 'This project already has tables. Use a new, empty project.';
  end if;
end $$;


-- 1. Tables ---------------------------------------------------------------------------------

create schema herd;

create table herd.farms (
  id uuid primary key,
  name text not null check (length(name) between 1 and 80),
  sample boolean not null,
  last_nr bigint not null default 0 -- the number of the newest record
);

-- `person` is the ID that stands on the records. `account` is the sign-in of that person.
-- When the account is deleted, the person and the records stay.
create table herd.members (
  farm uuid not null references herd.farms,
  person uuid not null,
  account uuid references auth.users on delete set null,
  profile text not null check (profile in ('farmer', 'foreman', 'worker')),
  removed_at timestamptz,
  primary key (farm, person),
  unique (farm, account)
);

-- The code itself is not kept, only its fingerprint.
create table herd.invites (
  code_hash bytea primary key,
  farm uuid not null references herd.farms,
  made_by uuid not null, -- a person on that farm
  profile text not null check (profile in ('farmer', 'foreman', 'worker')),
  expires_at timestamptz not null,
  used_at timestamptz
);

create table herd.wrong_codes (
  account uuid not null references auth.users on delete cascade,
  tried_at timestamptz not null default now()
);
create index on herd.wrong_codes (account);

-- `body` is the whole record as the phone made it. `nr` is its place in the order of the farm.
-- `device` and `n` are the phone and the number that phone gave it.
create table herd.records (
  farm uuid not null references herd.farms,
  nr bigint not null,
  id uuid not null,
  person uuid not null,
  device uuid not null,
  n int not null check (n > 0),
  received_at timestamptz not null default now(),
  body jsonb not null,
  primary key (farm, nr),
  unique (farm, id),
  unique (farm, device, n)
);


-- 2. Who asks -------------------------------------------------------------------------------

-- The caller, as a person on this farm. Refuses a stranger and someone who was removed.
create function herd.caller(p_farm uuid) returns herd.members
language plpgsql stable security definer set search_path = '' as $$
declare
  me herd.members;
begin
  select * into me from herd.members m
    where m.farm = p_farm and m.account = auth.uid() and m.removed_at is null;
  if not found then
    raise exception 'not on this farm' using errcode = '42501';
  end if;
  return me;
end $$;

-- The same, for what only a farmer or a foreman may do.
create function herd.managing_caller(p_farm uuid) returns herd.members
language plpgsql stable security definer set search_path = '' as $$
declare
  me herd.members := herd.caller(p_farm);
begin
  if me.profile = 'worker' then
    raise exception 'not for this profile' using errcode = '42501';
  end if;
  return me;
end $$;

-- The fingerprint of a code. Spaces and dashes in what was typed don't matter.
create function herd.code_hash(p_code text) returns bytea
language sql immutable set search_path = '' as $$
  select sha256(convert_to(regexp_replace(p_code, '[^0-9]', '', 'g'), 'UTF8'))
$$;


-- 3. The farm -------------------------------------------------------------------------------

-- Puts a farm online. The caller becomes its farmer. Calling it again changes nothing.
create function public.share_farm(p_farm uuid, p_name text, p_sample boolean, p_person uuid)
returns void
language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then
    raise exception 'sign in first' using errcode = '42501';
  end if;
  insert into herd.farms (id, name, sample) values (p_farm, p_name, p_sample) on conflict do nothing;
  if found then
    insert into herd.members (farm, person, account, profile)
      values (p_farm, p_person, auth.uid(), 'farmer');
  else
    perform herd.caller(p_farm); -- the farm was there already: refuse anyone who is not on it
  end if;
end $$;

-- The farms the caller is on.
create function public.my_farms()
returns table (farm uuid, name text, sample boolean, person uuid, profile text)
language sql stable security definer set search_path = '' as $$
  select f.id, f.name, f.sample, m.person, m.profile
  from herd.members m
  join herd.farms f on f.id = m.farm
  where m.account = auth.uid() and m.removed_at is null
$$;


-- 4. People ---------------------------------------------------------------------------------

-- Gives a code of 8 digits that carries a profile. It works once, for one day.
create function public.invite(p_farm uuid, p_profile text) returns text
language plpgsql security definer set search_path = '' as $$
declare
  me herd.members := herd.managing_caller(p_farm);
  random_part text;
  code text;
begin
  loop
    random_part := left(replace(gen_random_uuid()::text, '-', ''), 12);
    code := lpad((('x' || random_part)::bit(48)::bigint % 100000000)::text, 8, '0');
    insert into herd.invites (code_hash, farm, made_by, profile, expires_at)
      values (herd.code_hash(code), p_farm, me.person, p_profile, now() + interval '1 day')
      on conflict do nothing;
    if found then
      return code;
    end if; -- otherwise this code exists already, so draw another one
  end loop;
end $$;

-- Takes back a code that was not used yet.
create function public.cancel_invite(p_farm uuid, p_code text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform herd.managing_caller(p_farm);
  delete from herd.invites i
    where i.farm = p_farm and i.code_hash = herd.code_hash(p_code) and i.used_at is null;
end $$;

-- Joins the farm of a code and gives that farm back.
-- No row means that the code doesn't work. That is not an error on purpose: an error would
-- also undo the line in wrong_codes, and then nobody could be stopped from guessing.
create function public.join_farm(p_code text, p_person uuid)
returns table (farm uuid, name text, sample boolean, person uuid, profile text)
language plpgsql security definer set search_path = '' as $$
declare
  hash bytea := herd.code_hash(p_code);
  code_farm uuid;
  code herd.invites;
  me herd.members;
begin
  if auth.uid() is null then
    raise exception 'sign in first' using errcode = '42501';
  end if;

  -- Ten wrong codes in an hour, then wait. One try at a time for each account.
  perform pg_advisory_xact_lock(hashtextextended(auth.uid()::text, 0));
  delete from herd.wrong_codes w
    where w.account = auth.uid() and w.tried_at <= now() - interval '1 hour';
  if (select count(*) from herd.wrong_codes w where w.account = auth.uid()) >= 10 then
    raise exception 'too many wrong codes' using errcode = '22023';
  end if;

  -- Lock the farm first. Only what is read after that is sure to be up to date.
  select i.farm into code_farm from herd.invites i where i.code_hash = hash;
  perform 1 from herd.farms f where f.id = code_farm for update;
  select * into me from herd.members m where m.farm = code_farm and m.account = auth.uid();

  -- Someone who is on the farm already just gets it back, also after a lost reply.
  if me.person is null or me.removed_at is not null then
    -- The code must be fresh, and its maker must still be allowed to invite.
    select i.* into code from herd.invites i
      join herd.members maker on maker.farm = i.farm and maker.person = i.made_by
      where i.code_hash = hash and i.used_at is null and i.expires_at > now()
        and maker.account is not null and maker.removed_at is null and maker.profile <> 'worker';
    if not found then
      insert into herd.wrong_codes (account) values (auth.uid());
      return;
    end if;

    if me.person is null then
      insert into herd.members (farm, person, account, profile)
        values (code.farm, p_person, auth.uid(), code.profile);
    else -- someone who comes back stays the same person
      update herd.members m set removed_at = null, profile = code.profile
        where m.farm = me.farm and m.person = me.person;
    end if;
    update herd.invites i set used_at = now() where i.code_hash = hash;
  end if;

  return query select * from public.my_farms() mine where mine.farm = code_farm;
end $$;

-- Everyone who is or was on the farm. Names are in the records, not here.
create function public.farm_people(p_farm uuid)
returns table (person uuid, profile text, removed boolean)
language plpgsql stable security definer set search_path = '' as $$
begin
  perform herd.caller(p_farm);
  return query
    select m.person, m.profile, m.removed_at is not null or m.account is null
    from herd.members m
    where m.farm = p_farm;
end $$;

-- Gives someone another profile. Without a profile it removes them from the farm.
create function public.change_person(p_farm uuid, p_person uuid, p_profile text) returns void
language plpgsql security definer set search_path = '' as $$
declare
  them herd.members;
begin
  perform 1 from herd.farms f where f.id = p_farm for update;
  perform herd.managing_caller(p_farm); -- after the lock, so a removal just before this counts

  select * into them from herd.members m
    where m.farm = p_farm and m.person = p_person and m.account is not null;
  if not found then
    raise exception 'no such person' using errcode = '22023';
  end if;
  if them.removed_at is not null then
    if p_profile is null then
      return; -- removed already
    end if;
    raise exception 'this person was removed' using errcode = '22023'; -- only a new code lets them in
  end if;

  if them.profile = 'farmer' and p_profile is distinct from 'farmer' and not exists (
    select 1 from herd.members m
    where m.farm = p_farm and m.person <> p_person
      and m.profile = 'farmer' and m.removed_at is null and m.account is not null
  ) then
    raise exception 'a farm needs a farmer' using errcode = '22023';
  end if;

  if p_profile is null then
    update herd.members m set removed_at = now() where m.farm = p_farm and m.person = p_person;
  else
    update herd.members m set profile = p_profile where m.farm = p_farm and m.person = p_person;
  end if;
end $$;


-- 5. Records --------------------------------------------------------------------------------

-- Takes up to 500 records, all or none, and gives back the newest number of the farm.
-- A record that came before is skipped, so a phone can send again after a lost reply.
create function public.send_records(p_farm uuid, p_records jsonb) returns bigint
language plpgsql security definer set search_path = '' as $$
declare
  me herd.members;
  newest bigint;
  sent jsonb;
  earlier jsonb;
begin
  -- The lock makes the numbers appear in order, so a phone that asks "what is new after 40?"
  -- never misses one.
  select f.last_nr into newest from herd.farms f where f.id = p_farm for update;
  me := herd.caller(p_farm); -- after the lock, so a removal just before this counts

  if jsonb_typeof(p_records) is distinct from 'array' then
    raise exception 'not a list of records' using errcode = '22023';
  end if;
  if jsonb_array_length(p_records) > 500 or length(p_records::text) > 2000000 then
    raise exception 'too much at once' using errcode = '22023';
  end if;

  for sent in select value from jsonb_array_elements(p_records) loop
    if (sent->>'farm')::uuid is distinct from p_farm
      or (sent->>'person')::uuid is distinct from me.person then
      raise exception 'not your record' using errcode = '42501';
    end if;

    select r.body into earlier from herd.records r
      where r.farm = p_farm and r.id = (sent->>'id')::uuid;
    if not found then
      newest := newest + 1;
      insert into herd.records (farm, nr, id, person, device, n, body)
        values (p_farm, newest, (sent->>'id')::uuid, me.person,
          (sent->>'device')::uuid, (sent->>'n')::int, sent);
    elsif earlier <> sent then
      raise exception 'this record was sent before with other content' using errcode = '22023';
    end if;
  end loop;

  update herd.farms f set last_nr = newest where f.id = p_farm;
  return newest;
end $$;

-- The next 500 records after a number, in order. A phone asks again until it gets none.
create function public.fetch_records(p_farm uuid, p_after bigint)
returns table (nr bigint, body jsonb)
language plpgsql stable security definer set search_path = '' as $$
begin
  perform herd.caller(p_farm);
  return query
    select r.nr, r.body from herd.records r
    where r.farm = p_farm and r.nr > p_after
    order by r.nr
    limit 500;
end $$;


-- 6. Doors ----------------------------------------------------------------------------------

-- Nobody reaches the tables or the checks directly. Row level security without any policy is a
-- second lock, in case someone opens the schema later.
revoke all on schema herd from public;
revoke all on all functions in schema herd from public;
alter table herd.farms enable row level security;
alter table herd.members enable row level security;
alter table herd.invites enable row level security;
alter table herd.wrong_codes enable row level security;
alter table herd.records enable row level security;

-- Supabase opens every new function in `public` to everyone, also without an account (`anon`).
-- So first close all nine, then open them to people who are signed in (`authenticated`).
revoke all on function
  public.share_farm, public.my_farms,
  public.invite, public.cancel_invite, public.join_farm, public.farm_people, public.change_person,
  public.send_records, public.fetch_records
from public, anon, authenticated;
grant execute on function
  public.share_farm, public.my_farms,
  public.invite, public.cancel_invite, public.join_farm, public.farm_people, public.change_person,
  public.send_records, public.fetch_records
to authenticated;

commit;
