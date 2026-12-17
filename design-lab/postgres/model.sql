-- Proposed contract. The harness supplies an isolated actor and rolls everything back.
create schema herd_lab;
set local search_path = herd_lab, pg_catalog;

create table businesses (
  id text primary key,
  name text not null
);
create table memberships (
  business_id text references businesses,
  user_id text,
  is_owner boolean not null default false,
  active boolean not null default true,
  primary key (business_id, user_id)
);
create table farms (
  business_id text references businesses,
  id text,
  primary key (business_id, id)
);
create table assignments (
  business_id text,
  user_id text,
  farm_id text,
  permission text not null check (permission in ('read','record')),
  primary key (business_id, user_id, farm_id),
  foreign key (business_id, user_id) references memberships,
  foreign key (business_id, farm_id) references farms
);
create table camps (
  business_id text,
  farm_id text,
  id text,
  primary key (business_id, farm_id, id),
  foreign key (business_id, farm_id) references farms
);
create table animals (
  business_id text,
  farm_id text not null,
  id text,
  camp_id text not null,
  tag text not null check (btrim(tag) <> ''),
  primary key (business_id, id),
  unique (business_id, farm_id, id),
  foreign key (business_id, farm_id, camp_id) references camps
);
create index animal_lookup on animals (business_id, farm_id, tag);

-- One concrete observation to test the contract. No mutable history or transfer API.
create table weighings (
  business_id text,
  event_id uuid,
  farm_id text not null,
  animal_id text not null,
  actor_id text not null,
  observed_at timestamptz not null check (isfinite(observed_at)),
  local_day date not null check (isfinite(local_day)),
  grams integer not null check (grams > 0),
  received_at timestamptz not null default clock_timestamp(),
  primary key (business_id, event_id),
  foreign key (business_id, farm_id, animal_id) references animals (business_id, farm_id, id),
  foreign key (business_id, actor_id) references memberships
);
create index weight_history on weighings (business_id, farm_id, animal_id, observed_at desc);

-- The test harness sets lab.actor. It is controllable by the SQL test client.
-- This is NOT authentication. A deployed design must derive identity from verified auth.
create function actor() returns text language sql stable as
$$ select nullif(current_setting('lab.actor', true), '') $$;

alter table memberships enable row level security;
create policy own_active_membership on memberships for select
  using (user_id = actor() and active);
alter table assignments enable row level security;
create policy own_assignment on assignments for select
  using (user_id = actor() and exists (
    select from memberships m where m.business_id = assignments.business_id
    and m.user_id = actor() and m.active
  ));

-- Invoker functions inherit membership and assignment policies.
create function allowed(b text, f text, writing boolean default false)
returns boolean language sql stable security invoker
set search_path = pg_catalog, herd_lab as $$
  select exists (
    select from memberships m
    where m.business_id = b and m.user_id = actor() and m.active
    and (m.is_owner or exists (
      select from assignments a where a.business_id = b and a.user_id = actor()
      and a.farm_id = f and (not writing or a.permission = 'record')
    ))
  )
$$;

alter table businesses enable row level security;
create policy member_business on businesses for select using (
  exists (select from memberships m where m.business_id = businesses.id
          and m.user_id = actor() and m.active)
);
alter table farms enable row level security;
create policy farm_access on farms for select using (allowed(business_id, id));
alter table camps enable row level security;
create policy camp_access on camps for select using (allowed(business_id, farm_id));
alter table animals enable row level security;
create policy herd_access on animals for select using (allowed(business_id, farm_id));
alter table weighings enable row level security;
create policy weight_access on weighings for select using (allowed(business_id, farm_id));
create policy record_weight on weighings for insert
  with check (actor_id = actor() and allowed(business_id, farm_id, true));

-- Unique constraint handles concurrent attempts. Compare the immutable request
-- after the conflict. Do not acknowledge a hidden or incompatible prior row.
create function submit_weight(b text, f text, animal text, event uuid,
                              observed timestamptz, day date, mass integer)
returns timestamptz language plpgsql security invoker
set search_path = pg_catalog, herd_lab as $$
declare
  prior weighings%rowtype;
begin
  if not allowed(b, f, true) then
    raise insufficient_privilege using message = 'Farm recording denied';
  end if;
  insert into weighings (business_id, farm_id, animal_id, event_id,
                         actor_id, observed_at, local_day, grams)
    values (b, f, animal, event, actor(), observed, day, mass)
    on conflict (business_id, event_id) do nothing;
  select * into prior from weighings where business_id=b and event_id=event;
  if not found or (prior.farm_id, prior.animal_id, prior.actor_id, prior.observed_at,
                   prior.local_day, prior.grams) is distinct from
                  (f, animal, actor(), observed, day, mass) then
    raise exception using errcode = 'P0001', message = 'Event conflict';
  end if;
  return prior.received_at;
end $$;

revoke all on all functions in schema herd_lab from public;
grant usage on schema herd_lab to herd_operator;
grant select on all tables in schema herd_lab to herd_operator;
grant insert (business_id, farm_id, animal_id, event_id, actor_id,
              observed_at, local_day, grams) on weighings to herd_operator;
grant execute on all functions in schema herd_lab to herd_operator;
