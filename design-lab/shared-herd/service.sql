-- Design check for docs/architecture/sharing.md. Not a deployed migration.
-- One farm record, kept in order for everyone on that farm and for nobody else.
-- The tables are closed to the app. It can only call the functions at the end.
create schema herd;
revoke all on schema herd from public;

create table herd.farms (
  id uuid primary key,
  name text not null check (length(name) between 1 and 80),
  sample boolean not null,
  last_nr bigint not null default 0
);
-- `person` is the ID that stands on the records. It stays when an account is deleted.
create table herd.members (
  farm uuid not null references herd.farms,
  person uuid not null,
  account uuid references auth.users on delete set null,
  profile text not null check (profile in ('farmer', 'foreman', 'worker')),
  removed_at timestamptz,
  primary key (farm, person),
  unique (farm, account)
);
create table herd.invites (
  code_hash bytea primary key,
  farm uuid not null references herd.farms,
  profile text not null check (profile in ('farmer', 'foreman', 'worker')),
  expires_at timestamptz not null,
  used_by uuid
);
-- Ten wrong codes in an hour, then wait.
create table herd.wrong_codes (
  account uuid not null references auth.users on delete cascade,
  tried_at timestamptz not null default now()
);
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
alter table herd.farms enable row level security;
alter table herd.members enable row level security;
alter table herd.invites enable row level security;
alter table herd.wrong_codes enable row level security;
alter table herd.records enable row level security;

-- Who is asking? Fails for a stranger and for someone who was removed.
create function herd.me(p_farm uuid) returns herd.members
language plpgsql stable security definer set search_path = '' as $$
declare m herd.members;
begin
  select * into m from herd.members where farm = p_farm and account = auth.uid() and removed_at is null;
  if not found then raise exception 'not on this farm' using errcode = '42501'; end if;
  return m;
end $$;

create function herd.manager(p_farm uuid) returns herd.members
language plpgsql stable security definer set search_path = '' as $$
declare m herd.members := herd.me(p_farm);
begin
  if m.profile = 'worker' then raise exception 'not for this profile' using errcode = '42501'; end if;
  return m;
end $$;

create function public.share_farm(p_farm uuid, p_name text, p_sample boolean, p_person uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then raise exception 'sign in first' using errcode = '42501'; end if;
  insert into herd.farms (id, name, sample) values (p_farm, p_name, p_sample) on conflict do nothing;
  if found then
    insert into herd.members (farm, person, account, profile) values (p_farm, p_person, auth.uid(), 'farmer');
  else
    perform herd.me(p_farm); -- a repeat by the same person is fine, anyone else is refused
  end if;
end $$;

-- 8 digits, easy to read out and type. Works once, for one day.
create function public.invite(p_farm uuid, p_profile text) returns text
language plpgsql security definer set search_path = '' as $$
declare code text; b bytea;
begin
  perform herd.manager(p_farm);
  loop
    b := decode(replace(gen_random_uuid()::text, '-', ''), 'hex'); -- its first six bytes are random
    code := lpad(((get_byte(b, 0)::bigint << 40 | get_byte(b, 1)::bigint << 32 | get_byte(b, 2)::bigint << 24
      | get_byte(b, 3) << 16 | get_byte(b, 4) << 8 | get_byte(b, 5)) % 100000000)::text, 8, '0');
    insert into herd.invites values (sha256(convert_to(code, 'UTF8')), p_farm, p_profile, now() + interval '1 day')
      on conflict do nothing;
    if found then return code; end if;
  end loop;
end $$;

create function public.cancel_invite(p_farm uuid, p_code text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform herd.manager(p_farm);
  delete from herd.invites where farm = p_farm and used_by is null and code_hash = sha256(convert_to(p_code, 'UTF8'));
end $$;

-- No row means the code does not work. It is not an error, or the count of wrong tries would be rolled back.
create function public.join_farm(p_code text, p_person uuid)
returns table (farm uuid, name text, sample boolean, person uuid, profile text)
language plpgsql security definer set search_path = '' as $$
declare i herd.invites; m herd.members;
begin
  if auth.uid() is null then raise exception 'sign in first' using errcode = '42501'; end if;
  perform pg_advisory_xact_lock(hashtextextended(auth.uid()::text, 0)); -- one try at a time for each account
  if (select count(*) from herd.wrong_codes w where w.account = auth.uid() and w.tried_at > now() - interval '1 hour') >= 10 then
    raise exception 'too many tries, wait an hour' using errcode = '22023';
  end if;
  select * into i from herd.invites v
    where v.code_hash = sha256(convert_to(regexp_replace(p_code, '[^0-9]', '', 'g'), 'UTF8')) for update;
  select * into m from herd.members x where x.farm = i.farm and x.account = auth.uid();
  if i.farm is null or i.expires_at < now() or i.used_by <> auth.uid() or (i.used_by is not null and m.removed_at is not null) then
    insert into herd.wrong_codes (account) values (auth.uid());
    return;
  end if;
  if m.farm is null then
    insert into herd.members (farm, person, account, profile) values (i.farm, p_person, auth.uid(), i.profile) returning * into m;
  elsif m.removed_at is not null then -- someone who comes back keeps the same ID
    update herd.members x set removed_at = null, profile = i.profile where x.farm = m.farm and x.person = m.person returning * into m;
  end if;
  update herd.invites v set used_by = auth.uid() where v.code_hash = i.code_hash;
  return query select f.id, f.name, f.sample, m.person, m.profile from herd.farms f where f.id = m.farm;
end $$;

create function public.my_farms()
returns table (farm uuid, name text, sample boolean, person uuid, profile text)
language sql stable security definer set search_path = '' as $$
  select f.id, f.name, f.sample, m.person, m.profile
  from herd.members m join herd.farms f on f.id = m.farm
  where m.account = auth.uid() and m.removed_at is null
$$;

create function public.farm_people(p_farm uuid) returns table (person uuid, profile text, removed boolean)
language plpgsql stable security definer set search_path = '' as $$
begin
  perform herd.me(p_farm);
  return query select m.person, m.profile, m.removed_at is not null from herd.members m where m.farm = p_farm;
end $$;

-- p_profile null removes the person. A farm always keeps one farmer.
create function public.change_person(p_farm uuid, p_person uuid, p_profile text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform herd.manager(p_farm);
  perform 1 from herd.farms where id = p_farm for update;
  update herd.members set profile = coalesce(p_profile, profile),
      removed_at = case when p_profile is null then now() end
    where farm = p_farm and person = p_person and account is not null;
  if not found then raise exception 'no such person' using errcode = '22023'; end if;
  if not exists (select 1 from herd.members where farm = p_farm and profile = 'farmer' and removed_at is null) then
    raise exception 'a farm needs a farmer' using errcode = '22023';
  end if;
end $$;

-- Whole or not at all. Sending again changes nothing. The farm's row is locked,
-- so numbers appear in order and a phone that asks "after 40" never misses one.
create function public.send_records(p_farm uuid, p_records jsonb) returns bigint
language plpgsql security definer set search_path = '' as $$
declare m herd.members; r jsonb; old jsonb; nr bigint;
begin
  select last_nr into nr from herd.farms where id = p_farm for update;
  m := herd.me(p_farm); -- after the lock, so a removal just before counts
  if jsonb_typeof(p_records) <> 'array' or jsonb_array_length(p_records) > 500 or length(p_records::text) > 2000000 then
    raise exception 'too much at once' using errcode = '22023';
  end if;
  for r in select value from jsonb_array_elements(p_records) loop
    if (r->>'farm')::uuid is distinct from p_farm or (r->>'person')::uuid is distinct from m.person then
      raise exception 'not your record' using errcode = '42501';
    end if;
    select body into old from herd.records where farm = p_farm and id = (r->>'id')::uuid;
    if found then
      if old <> r then raise exception 'this record was sent before with other content' using errcode = '22023'; end if;
      continue;
    end if;
    nr := nr + 1;
    insert into herd.records (farm, nr, id, person, device, n, body)
      values (p_farm, nr, (r->>'id')::uuid, m.person, (r->>'device')::uuid, (r->>'n')::int, r);
  end loop;
  update herd.farms set last_nr = nr where id = p_farm;
  return nr;
end $$;

create function public.fetch_records(p_farm uuid, p_after bigint) returns table (nr bigint, body jsonb)
language plpgsql stable security definer set search_path = '' as $$
begin
  perform herd.me(p_farm);
  return query select r.nr, r.body from herd.records r where r.farm = p_farm and r.nr > p_after order by r.nr limit 500;
end $$;

revoke all on all functions in schema herd from public;
revoke execute on function public.share_farm, public.invite, public.cancel_invite, public.join_farm, public.my_farms, public.farm_people,
  public.change_person, public.send_records, public.fetch_records from public, anon;
grant execute on function public.share_farm, public.invite, public.cancel_invite, public.join_farm, public.my_farms, public.farm_people,
  public.change_person, public.send_records, public.fetch_records to authenticated;
