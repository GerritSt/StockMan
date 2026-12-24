\set ON_ERROR_STOP on
-- Stand-ins for what Supabase provides.
create schema auth;
create table auth.users (id uuid primary key);
create function auth.uid() returns uuid language sql stable as $$ select nullif(current_setting('app.account', true), '')::uuid $$;
create role anon nologin; create role authenticated nologin;
grant usage on schema auth to authenticated, anon;
\ir service.sql

create function u(int) returns uuid language sql immutable as $$ select lpad($1::text, 32, '0')::uuid $$;
insert into auth.users select u(i) from generate_series(1, 4) i;  -- 1 farmer, 2 worker, 3 stranger with a farm, 4 foreman
create function refused(q text, code text default '42501') returns void language plpgsql as $$
begin
  begin execute q; exception when others then
    if sqlstate = code then return; end if;
    raise exception 'expected %, got % (%) for: %', code, sqlstate, sqlerrm, q;
  end;
  raise exception 'was allowed: %', q;
end $$;
create function rec(farm int, person int, device int, n int, what text default 'x') returns jsonb language sql immutable as
  $$ select jsonb_build_object('id', u(device * 1000 + n), 'farm', u(farm), 'person', u(person), 'device', u(device), 'n', n, 'data', what) $$;
create function no_entry(c text, person uuid) returns void language plpgsql as $$
begin if exists (select 1 from join_farm(c, person)) then raise exception 'got in with %', c; end if; end $$;
create table note (code text, code2 text, code3 text);
grant select, insert, update on note to authenticated;

set role authenticated;
set app.account = '00000000-0000-0000-0000-000000000001';
select share_farm(u(100), 'Sample', true, u(11)); select share_farm(u(100), 'Sample', true, u(11));
select send_records(u(100), jsonb_build_array(rec(100, 11, 51, 1), rec(100, 11, 51, 2)));
select send_records(u(100), jsonb_build_array(rec(100, 11, 51, 1), rec(100, 11, 51, 2), rec(100, 11, 51, 3))); -- reply was lost
do $$ begin assert (select count(*) = 3 and max(nr) = 3 from fetch_records(u(100), 0)), 'doubled or lost'; end $$;
select refused($$select send_records(u(100), jsonb_build_array(rec(100, 11, 51, 1, 'changed')))$$, '22023');
select refused($$select send_records(u(100), jsonb_build_array(rec(100, 12, 51, 9)))$$);           -- in someone else's name
select refused($$select send_records(u(100), jsonb_build_array(rec(200, 11, 51, 9)))$$);           -- for another farm
insert into note values (invite(u(100), 'worker'), invite(u(100), 'foreman'), invite(u(100), 'worker'));
create temp table gone as select invite(u(100), 'farmer') as code;
select cancel_invite(u(100), (select code from gone));

-- Nobody without membership gets anything.
set app.account = '00000000-0000-0000-0000-000000000003';
select share_farm(u(200), 'Other', false, u(13));
select refused($$select * from fetch_records(u(100), 0)$$); select refused($$select * from farm_people(u(100))$$);
select refused($$select send_records(u(100), jsonb_build_array(rec(100, 13, 53, 1)))$$);
select refused($$select invite(u(100), 'farmer')$$); select refused($$select change_person(u(100), u(11), null)$$);
select refused($$select share_farm(u(100), 'Mine', false, u(13))$$);
select no_entry('00000000', u(13));
do $$ begin assert (select count(*) = 1 and min(name) = 'Other' from my_farms()), 'sees another farm'; end $$;
select refused($$select * from herd.records$$); select refused($$select * from herd.members$$); select refused($$select herd.me(u(200))$$);

-- A worker joins, records, and cannot invite. A code works once, for one account.
set app.account = '00000000-0000-0000-0000-000000000002';
select * from join_farm((select substr(code, 1, 4) || ' ' || substr(code, 5) from note), u(12));
select * from join_farm((select code from note), u(12)); -- reply was lost
do $$ begin assert (select count(*) = 3 from fetch_records(u(100), 0)), 'worker does not see the herd'; end $$;
select send_records(u(100), jsonb_build_array(rec(100, 12, 52, 1)));
select refused($$select invite(u(100), 'farmer')$$); select refused($$select change_person(u(100), u(12), 'farmer')$$);
set app.account = '00000000-0000-0000-0000-000000000004';
select no_entry((select code from note), u(14));
select * from join_farm((select code2 from note), u(14));

-- A foreman may do what a farmer may, but a farm keeps a farmer.
select refused($$select change_person(u(100), u(11), null)$$, '22023'); select refused($$select change_person(u(100), u(11), 'worker')$$, '22023');
select change_person(u(100), u(12), null);
set app.account = '00000000-0000-0000-0000-000000000002';
select refused($$select * from fetch_records(u(100), 0)$$); select refused($$select send_records(u(100), jsonb_build_array(rec(100, 12, 52, 2)))$$);
select no_entry((select code from note), u(12)); -- the old code does not let them back in
select * from join_farm((select code3 from note), u(99)); -- a new one does, with the same ID
do $$ begin assert (select person = u(12) from my_farms()), 'came back as someone else'; end $$;
reset role;
update herd.invites set used_by = null, expires_at = now() - interval '1 minute';
set role authenticated; set app.account = '00000000-0000-0000-0000-000000000003';
select no_entry((select code3 from note), u(13));
do $$ begin assert (select code ~ '^[0-9]{8}$' from note), 'not 8 digits'; end $$;
select no_entry((select code from gone), u(13));  -- a code that was taken back
select no_entry('1', u(13)) from generate_series(1, 7);  -- with the three before, ten wrong codes
select refused($$select * from join_farm('2', u(13))$$, '22023');
set app.account = ''; select refused($$select share_farm(u(300), 'x', false, u(15))$$); select refused($$select * from fetch_records(u(100), 0)$$);
set role anon; select refused($$select * from my_farms()$$);
reset role;
-- Deleting an account closes the door and keeps the work.
delete from auth.users where id = u(2);
do $$ begin assert (select count(*) = 1 from herd.records where person = u(12)), 'work was lost'; end $$;
\echo Access: all refusals and repeats as expected.
