-- Grow only East. North and South deliberately use the same visible tag.
insert into lab_animals (id, farm_id, tag)
select md5('animal-' || i)::uuid, 'east', 'E' || lpad(i::text, 5, '0')
from generate_series(1,9999) as i;

-- Keep the large fixture deterministic and free of duplicate event IDs.
insert into lab_weights (id, farm_id, animal_id, actor_id, observed_utc, local_day, grams)
select md5('event-' || i)::uuid, 'east',
  case when i % 10000 = 0 then '00000000-0000-4000-8000-000000000003'::uuid
       else md5('animal-' || (i % 10000))::uuid end,
  a.user_id,
  to_char(timestamp '2025-01-01' + i * interval '1 minute', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
  (timestamp '2025-01-01 02:00' + i * interval '1 minute')::date,
  200000 + i % 320001
from generate_series(1,100000) as i
cross join lab_access a where a.farm_id = 'east';
select 'source_100k_bytes', pg_total_relation_size('lab_weights'),
       pg_total_relation_size('lab_animals'), pg_database_size(current_database());
-- Approximate uncompressed application data. Protocol and cloud meters differ.
select 'east_payload_bytes',
  (select sum(octet_length(row_to_json(a)::text)) from lab_animals a where farm_id='east')
  + (select sum(octet_length(row_to_json(w)::text)) from
      (select id,farm_id,animal_id,actor_id,observed_utc,local_day,grams
       from lab_weights where farm_id='east') w);
