\set ON_ERROR_STOP on
begin;
do $$ begin
  if current_database() <> 'stockman_lab' then
    raise exception 'This exercise requires a new disposable stockman_lab database';
  end if;
end $$;
create role herd_operator nologin nosuperuser nobypassrls;
\ir model.sql

insert into businesses values ('A','Atlas'),('B','Beacon');
insert into memberships values
  ('A','owner',true,true), ('B','other',true,true),
  ('A','worker',false,true), ('A','reader',false,true),
  ('A','unassigned',false,true), ('A','mixed',false,true);
insert into farms values ('A','north'), ('A','south'), ('B','east');
insert into assignments values
  ('A','worker','north','record'), ('A','reader','north','read'),
  ('A','mixed','north','record'), ('A','mixed','south','read');
insert into camps values ('A','north','one'), ('A','south','two'), ('B','east','one');
insert into animals values
  ('A','north','cow1','one','0017'), ('A','south','cow2','two','0017'),
  ('B','east','cow1','one','0017');

-- Assert that the statement fails for exactly the expected reason.
create function expect_denied(statement text, expected text default '42501')
returns void language plpgsql security invoker as $$
begin
  begin
    execute statement;
  exception when others then
    if sqlstate = expected then return; end if;
    raise;
  end;
  raise exception 'An operation unexpectedly succeeded: %', statement;
end $$;
create function check_that(ok boolean, label text) returns void language plpgsql as $$
begin
  if ok is not true then raise exception 'FAIL: %', label; end if;
  raise notice 'PASS: %', label;
end $$;

select expect_denied($q$insert into assignments values ('A','worker','east','record')$q$, '23503');
select expect_denied($q$insert into animals values ('A','north','cow3','two','007')$q$, '23503');

set local role herd_operator;
select check_that(not exists(select from animals), 'no identity sees no herd');
set local lab.actor='owner';
select check_that((select count(*) from animals where tag='0017')=2, 'owner sees only two farms');
select check_that(not exists(select from farms where business_id='B'), 'other business excluded');
set local lab.actor='unassigned';
select check_that(not exists(select from animals), 'membership alone grants no animals');
set local lab.actor='worker';
select check_that((select count(*) from farms)=1 and (select count(*) from camps)=1
  and (select count(*) from animals where tag='0017')=1, 'worker scope');
select expect_denied($q$update memberships set is_owner=true$q$);
select expect_denied($q$insert into assignments values ('A','worker','south','record')$q$);
select expect_denied($q$insert into weighings
  (business_id, farm_id, animal_id, event_id, actor_id, observed_at, local_day, grams)
  values ('A','north','cow1',gen_random_uuid(),'owner',now(),current_date,100)$q$);
select expect_denied($q$select submit_weight('A','south','cow2',gen_random_uuid(),now(),current_date,100)$q$);
select expect_denied($q$select submit_weight('B','east','cow1',gen_random_uuid(),now(),current_date,100)$q$);
select expect_denied($q$select submit_weight('A','north','cow2',gen_random_uuid(),now(),current_date,100)$q$, '23503');
select expect_denied($q$select submit_weight('A','north','cow1',gen_random_uuid(),now(),current_date,0)$q$, '23514');

do $$
declare
  eid uuid := gen_random_uuid();
  t timestamptz := '2026-12-17 00:05:00+02';
  d date := '2026-12-17';
  receipt timestamptz;
begin
  receipt := submit_weight('A','north','cow1',eid,t,d,348500);
  perform check_that(receipt = submit_weight('A','north','cow1',eid,t,d,348500),
                     'retry receives original receipt');
  perform expect_denied(format(
    'select submit_weight(''A'',''north'',''cow1'',%L,%L,%L,348501)',eid,t,d),'P0001');
  perform submit_weight('A','north','cow1',gen_random_uuid(),t,d,348500);
  perform check_that((select count(*) from weighings where local_day=d)=2,
                     'two identical genuine measurements survive');
end $$;
select expect_denied('update weighings set grams=1');
select expect_denied('delete from weighings');
set local lab.actor='reader';
select check_that((select count(*) from weighings)=2, 'reader can read assigned history');
select expect_denied($q$select submit_weight('A','north','cow1',gen_random_uuid(),now(),current_date,100)$q$);
set local lab.actor='mixed';
select check_that(allowed('A','north',true) and allowed('A','south')
  and not allowed('A','south',true), 'different permissions on different farms');
set local lab.actor='other';
select check_that(not exists(select from weighings), 'same animal ID in another business reveals no history');

reset role;
update memberships set active=false where business_id='A' and user_id='worker';
set local role herd_operator;
set local lab.actor='worker';
select check_that(not exists(select from animals) and not exists(select from weighings)
  and not exists(select from assignments), 'revocation overrides surviving grants');
select expect_denied($q$select submit_weight('A','north','cow1',gen_random_uuid(),now(),current_date,100)$q$);
set local lab.actor='owner';
select check_that((select count(*) from weighings where actor_id='worker')=2,
                  'revocation preserves attribution');
rollback;
