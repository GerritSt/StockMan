-- Who can reach a shared farm, and does it keep every record once? Run it with run.sh.
-- Invented people: Anna the farmer, Dora the foreman, Ben the worker, and Carl, a stranger with
-- a farm of his own.
\set ON_ERROR_STOP on

-- Tools ------------------------------------------------------------------------------------

create schema test;
grant usage on schema test to anon, authenticated;

create function test.id(int) returns uuid language sql immutable as
  $$ select lpad($1::text, 32, '0')::uuid $$;

-- From here on, act as the app does when this account is signed in.
create function test.sign_in(account uuid) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claims', json_build_object('sub', account)::text, false);
  perform set_config('role', 'authenticated', false);
end $$;

create function test.yes(ok boolean, what text) returns void language plpgsql as $$
begin
  if ok is not true then raise exception 'NOT TRUE: %', what; end if;
end $$;

-- This call must fail, with exactly this error code.
create function test.refused(call text, code text) returns void language plpgsql as $$
begin
  begin
    execute call;
  exception when others then
    if sqlstate = code then return; end if;
    raise exception 'expected %, got % (%) for: %', code, sqlstate, sqlerrm, call;
  end;
  raise exception 'WAS ALLOWED: %', call;
end $$;

-- This code must let nobody in.
create function test.no_entry(code text, person uuid) returns void language plpgsql as $$
begin
  if exists (select 1 from public.join_farm(code, person)) then
    raise exception 'GOT IN with %', code;
  end if;
end $$;

create function test.record(farm uuid, person uuid, device uuid, n int, what text default 'weighed')
returns jsonb language sql immutable as $$
  select jsonb_build_object('id', md5(device::text || n)::uuid, 'farm', farm, 'person', person,
    'device', device, 'n', n, 'kind', what)
$$;

-- The accounts, the person each one is on a farm, the farms and the phones.
select test.id(1) as anna, test.id(2) as ben, test.id(3) as carl, test.id(4) as dora,
  test.id(11) as p_anna, test.id(12) as p_ben, test.id(13) as p_carl, test.id(14) as p_dora,
  test.id(100) as farm, test.id(200) as carls_farm,
  test.id(51) as phone_anna, test.id(52) as phone_ben, test.id(53) as phone_carl \gset
insert into auth.users (id) values (:'anna'), (:'ben'), (:'carl'), (:'dora');


-- 1. Records arrive once, unchanged and in order ----------------------------------------------

select test.sign_in(:'anna');
select share_farm(:'farm', 'Sample farm', true, :'p_anna');
select share_farm(:'farm', 'Sample farm', true, :'p_anna'); -- the reply was lost
select test.yes((select count(*) = 1 from my_farms()), 'sharing twice gives one farm');

select test.record(:'farm', :'p_anna', :'phone_anna', 1) as one,
  test.record(:'farm', :'p_anna', :'phone_anna', 2) as two,
  test.record(:'farm', :'p_anna', :'phone_anna', 3) as three \gset
select test.yes(send_records(:'farm', jsonb_build_array(:'one'::jsonb, :'two'::jsonb)) = 2, 'two records are numbered 1 and 2');
select test.yes(send_records(:'farm', jsonb_build_array(:'one'::jsonb, :'two'::jsonb, :'three'::jsonb)) = 3,
  'sending again after a lost reply adds only the new one');
select test.yes((select array_agg(nr) = '{1,2,3}' and array_agg(body) = array[:'one', :'two', :'three']::jsonb[]
  from fetch_records(:'farm', 0)), 'all three come back in order, as they were sent');
select test.yes((select array_agg(nr) = '{3}' from fetch_records(:'farm', 2)), 'only what is new after 2');
select test.yes(send_records(:'farm', '[]') = 3, 'sending nothing is fine');

select test.refused(format('select send_records(%L, %L)', :'farm', jsonb_build_array(records.body)), records.code)
from (values
  (test.record(:'farm', :'p_anna', :'phone_anna', 1, 'changed'), '22023'),        -- a sent record never changes
  (test.record(:'farm', :'p_ben', :'phone_anna', 9), '42501'),                    -- in someone else's name
  (test.record(:'carls_farm', :'p_anna', :'phone_anna', 9), '42501'),             -- meant for another farm
  (test.record(:'farm', :'p_anna', :'phone_anna', 2) || jsonb_build_object('id', test.id(9)), '23505'), -- number used before
  (test.record(:'farm', :'p_anna', :'phone_anna', 9) - 'id', '23502'),            -- without an ID
  (test.record(:'farm', :'p_anna', :'phone_anna', 9) - 'person', '42501')         -- without a person
) as records (body, code);
select test.refused(format('select send_records(%L, null)', :'farm'), '22023');
select test.refused(format('select send_records(%L, %L)', :'farm', '{}'), '22023');

select test.refused(format('select send_records(%L, %L)', :'farm', jsonb_build_array(
  test.record(:'farm', :'p_anna', :'phone_anna', 4), test.record(:'farm', :'p_ben', :'phone_anna', 5))), '42501');
select test.yes((select count(*) = 3 from fetch_records(:'farm', 0)), 'one wrong record keeps the whole parcel out');

-- A parcel holds 500 records at most, both ways.
select test.sign_in(:'carl');
select share_farm(:'carls_farm', 'Other farm', false, :'p_carl');
select jsonb_agg(test.record(:'carls_farm', :'p_carl', :'phone_carl', i) order by i) as records from generate_series(1, 501) i \gset
select test.refused(format('select send_records(%L, %L)', :'carls_farm', :'records'), '22023');
select send_records(:'carls_farm', :'records'::jsonb - 500);
select test.yes(send_records(:'carls_farm', :'records'::jsonb - 0) = 501, 'the next parcel goes on at 501');
select test.yes((select array_agg(nr) = array(select generate_series(1, 500)::bigint) from fetch_records(:'carls_farm', 0)),
  'the first 500, in order');
select test.yes((select array_agg(nr) = '{501}' from fetch_records(:'carls_farm', 500)), 'then the last one');
\echo Records: kept once, unchanged and in order.


-- 2. A stranger gets nothing -------------------------------------------------------------------

select test.sign_in(:'anna');
select invite(:'farm', 'worker') as ben_code, invite(:'farm', 'foreman') as dora_code,
  invite(:'farm', 'worker') as spare_code, invite(:'farm', 'farmer') as cancelled_code \gset
select test.yes(:'ben_code' ~ '^[0-9]{8}$', 'a code has 8 digits');
select cancel_invite(:'farm', substr(:'cancelled_code', 1, 4) || ' ' || substr(:'cancelled_code', 5));

select test.sign_in(:'carl');
select test.yes((select count(*) = 1 and min(name) = 'Other farm' from my_farms()), 'only his own farm');
select test.refused(call, '42501') from (values
  (format('select * from fetch_records(%L, 0)', :'farm')),
  (format('select * from farm_people(%L)', :'farm')),
  (format('select send_records(%L, %L)', :'farm', jsonb_build_array(test.record(:'farm', :'p_carl', :'phone_carl', 1)))),
  (format('select send_records(%L, %L)', :'farm', jsonb_build_array(test.record(:'farm', :'p_anna', :'phone_carl', 1)))),
  (format('select invite(%L, %L)', :'farm', 'farmer')),
  (format('select cancel_invite(%L, %L)', :'farm', :'ben_code')),
  (format('select change_person(%L, %L, null)', :'farm', :'p_anna')),
  (format('select share_farm(%L, %L, false, %L)', :'farm', 'Mine now', :'p_carl')),
  (format('select * from fetch_records(%L, 0)', test.id(999))), -- a farm that doesn't exist
  ('select * from herd.records'), ('select * from herd.members'), ('select * from herd.farms'),
  ('select * from herd.invites'), ('select * from herd.wrong_codes'),
  (format('select herd.caller(%L)', :'carls_farm')) -- not even about his own farm
) as calls (call);

-- Without an account, both as someone who never signed in and with a sign-in that names nobody.
select test.sign_in(null);
select test.refused(call, '42501') from (values
  (format('select share_farm(%L, %L, false, %L)', test.id(300), 'x', :'p_carl')),
  (format('select * from join_farm(%L, %L)', :'ben_code', :'p_carl')),
  (format('select * from fetch_records(%L, 0)', :'farm'))) as calls (call);
select test.yes((select count(*) = 0 from my_farms()), 'nobody has no farms');
set role anon;
select test.refused(call, '42501') from (values
  (format('select share_farm(%L, %L, false, %L)', test.id(300), 'x', :'p_carl')),
  ('select * from my_farms()'),
  (format('select invite(%L, %L)', :'farm', 'farmer')),
  (format('select cancel_invite(%L, %L)', :'farm', :'ben_code')),
  (format('select * from join_farm(%L, %L)', :'ben_code', :'p_carl')),
  (format('select * from farm_people(%L)', :'farm')),
  (format('select change_person(%L, %L, null)', :'farm', :'p_anna')),
  (format('select send_records(%L, %L)', :'farm', '[]')),
  (format('select * from fetch_records(%L, 0)', :'farm')),
  ('select * from herd.records')) as calls (call);
\echo Strangers: refused everywhere, with and without an account.


-- 3. A code works once, for one account ---------------------------------------------------------

select test.sign_in(:'ben');
select test.yes((select person = :'p_ben' and profile = 'worker' and name = 'Sample farm' and sample
  from join_farm(substr(:'ben_code', 1, 4) || ' ' || substr(:'ben_code', 5), :'p_ben')), 'Ben joins as a worker');
select test.yes((select person = :'p_ben' from join_farm(:'ben_code', test.id(99))), 'again after a lost reply');
select test.yes((select count(*) = 3 from fetch_records(:'farm', 0)), 'Ben gets the whole farm');
select send_records(:'farm', jsonb_build_array(test.record(:'farm', :'p_ben', :'phone_ben', 1)));
select test.yes((select profile = 'worker' from join_farm(:'dora_code', :'p_ben')),
  'someone on the farm who types a second code keeps the profile');

select test.sign_in(:'dora');
select test.no_entry(:'ben_code', :'p_dora'); -- used
select test.refused(format('select * from join_farm(%L, %L)', :'dora_code', :'p_ben'), '23505'); -- as someone else
select test.yes((select profile = 'foreman' from join_farm(:'dora_code', :'p_dora')), 'and that code was not used up');

select test.sign_in(:'carl');
select test.no_entry(:'cancelled_code', :'p_carl');
select test.no_entry(null, :'p_carl');
reset role;
update herd.invites set expires_at = now() - interval '1 minute' where code_hash = herd.code_hash(:'spare_code');
select test.sign_in(:'carl');
select test.no_entry(:'spare_code', :'p_carl'); -- a day old
select test.no_entry('1', :'p_carl') from generate_series(1, 7);
select test.refused(format('select * from join_farm(%L, %L)', '2', :'p_carl'), '22023'); -- the eleventh
reset role;
update herd.wrong_codes set tried_at = tried_at - interval '61 minutes';
select test.sign_in(:'carl');
select test.no_entry('3', :'p_carl'); -- may try again after an hour
\echo Codes: once, for one account, for one day. Ten wrong ones and that account waits.


-- 4. Profiles, and leaving the farm --------------------------------------------------------------

select test.sign_in(:'ben');
select test.refused(call, '42501') from (values -- a worker does not manage people
  (format('select invite(%L, %L)', :'farm', 'farmer')),
  (format('select cancel_invite(%L, %L)', :'farm', :'spare_code')),
  (format('select change_person(%L, %L, %L)', :'farm', :'p_ben', 'farmer')),
  (format('select change_person(%L, %L, null)', :'farm', :'p_anna'))) as calls (call);

select test.sign_in(:'dora');
select test.refused(call, '22023') from (values
  (format('select change_person(%L, %L, null)', :'farm', :'p_anna')),       -- the last farmer
  (format('select change_person(%L, %L, %L)', :'farm', :'p_anna', 'worker')),
  (format('select change_person(%L, %L, null)', :'farm', :'p_carl'))) as calls (call); -- not on this farm
select test.refused(format('select invite(%L, %L)', :'farm', 'owner'), '23514'); -- no such profile

select change_person(:'farm', :'p_ben', null);
select change_person(:'farm', :'p_ben', null); -- the reply was lost
select test.refused(format('select change_person(%L, %L, %L)', :'farm', :'p_ben', 'worker'), '22023');
select test.yes((select removed from farm_people(:'farm') where person = :'p_ben'), 'Ben is shown as removed');
select invite(:'farm', 'foreman') as ben_again \gset

select test.sign_in(:'ben');
select test.yes((select count(*) = 0 from my_farms()), 'the farm is gone for Ben');
select test.refused(call, '42501') from (values
  (format('select * from fetch_records(%L, 0)', :'farm')),
  (format('select * from farm_people(%L)', :'farm')),
  (format('select send_records(%L, %L)', :'farm', jsonb_build_array(test.record(:'farm', :'p_ben', :'phone_ben', 2)))),
  (format('select share_farm(%L, %L, false, %L)', :'farm', 'Mine', :'p_ben'))) as calls (call);
select test.no_entry(:'ben_code', :'p_ben'); -- the old code does not let him back in
select test.yes((select person = :'p_ben' and profile = 'foreman' from join_farm(:'ben_again', test.id(99))),
  'a new code does, as the same person');
select invite(:'farm', 'farmer') as bens_own_code \gset

-- A code dies with the right to invite. Otherwise Ben could keep one ready to come back in.
select test.sign_in(:'dora');
select change_person(:'farm', :'p_ben', null);
select test.sign_in(:'ben');
select test.no_entry(:'bens_own_code', :'p_ben');

-- With a second farmer, the first can go.
select test.sign_in(:'anna');
select change_person(:'farm', :'p_dora', 'farmer');
select test.sign_in(:'dora');
select change_person(:'farm', :'p_anna', 'worker');
select test.sign_in(:'anna');
select test.refused(format('select invite(%L, %L)', :'farm', 'farmer'), '42501');
\echo People: a removed person is out, and a farm always keeps a farmer.


-- 5. A deleted account --------------------------------------------------------------------------

reset role;
delete from auth.users where id = :'anna';
select test.yes((select count(*) = 3 from herd.records where person = :'p_anna'), 'the work of a deleted account stays');
select test.sign_in(:'anna'); -- a sign-in can live on for a while after the account is gone
select test.refused(format('select * from fetch_records(%L, 0)', :'farm'), '42501');
select test.sign_in(:'dora');
select test.yes((select removed from farm_people(:'farm') where person = :'p_anna'), 'and shows as removed');
reset role;
\echo Deleted account: the door is closed and the work is kept.
