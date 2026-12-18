-- Disposable CLI stack only. The test harness provides UUIDs from local GoTrue.
create table public.lab_access (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users,
  farm_id text not null,
  can_write boolean not null,
  unique (user_id, farm_id)
);
create table public.lab_animals (
  id uuid primary key,
  farm_id text not null,
  tag text not null,
  unique (farm_id, tag),
  unique (farm_id, id)
);
create table public.lab_weights (
  id uuid primary key,
  farm_id text not null,
  animal_id uuid not null,
  actor_id uuid not null references auth.users,
  observed_utc text not null,
  local_day date not null,
  grams integer not null check (grams > 0),
  received_at timestamptz not null default now(),
  foreign key (farm_id, animal_id) references public.lab_animals(farm_id, id)
);
create index on public.lab_weights (farm_id, animal_id, local_day);

alter table public.lab_access enable row level security;
alter table public.lab_animals enable row level security;
alter table public.lab_weights enable row level security;
revoke all on lab_access, lab_animals, lab_weights from public, anon, authenticated;
grant select on lab_access, lab_animals, lab_weights to authenticated;
grant insert (id, farm_id, animal_id, actor_id, observed_utc, local_day, grams)
  on lab_weights to authenticated;
create policy own_grants on lab_access for select to authenticated
  using (user_id = (select auth.uid()));
create policy herd on lab_animals for select to authenticated
  using (farm_id in (select farm_id from lab_access));
create policy history on lab_weights for select to authenticated
  using (farm_id in (select farm_id from lab_access));
create policy weighing on lab_weights for insert to authenticated
  with check (actor_id = (select auth.uid()) and
              farm_id in (select farm_id from lab_access where can_write));

insert into lab_access(user_id,farm_id,can_write) values
  (:'operator','north',true), (:'reader','north',false), (:'other','east',true),
  (:'alice','west',true), (:'bob','west',true);
insert into lab_animals values
  ('00000000-0000-4000-8000-000000000001','north','0017'),
  ('00000000-0000-4000-8000-000000000002','south','0017'),
  ('00000000-0000-4000-8000-000000000003','east','0017'),
  ('00000000-0000-4000-8000-000000000004','west','0017');

-- The caller stays subject to RLS. Never update a prior observation on retry.
create function public.lab_submit(event jsonb) returns text
language plpgsql security invoker set search_path = public, pg_temp as $$
declare
  v lab_weights := jsonb_populate_record(null::lab_weights,event);
  prior lab_weights;
begin
  insert into lab_weights(id,farm_id,animal_id,actor_id,observed_utc,local_day,grams)
    values(v.id,v.farm_id,v.animal_id,v.actor_id,v.observed_utc,v.local_day,v.grams)
    on conflict (id) do nothing;
  if found then return 'accepted'; end if;
  select * into prior from lab_weights where id = v.id;
  if found and (to_jsonb(prior) - 'received_at') = (to_jsonb(v) - 'received_at')
    then return 'replay'; end if;
  return 'conflict';
end $$;
revoke all on function lab_submit(jsonb) from public, anon;
grant execute on function lab_submit(jsonb) to authenticated;

alter table lab_access replica identity full;
alter table lab_animals replica identity full;
alter table lab_weights replica identity full;
create publication powersync for table lab_access, lab_animals, lab_weights;
notify pgrst, 'reload schema';
