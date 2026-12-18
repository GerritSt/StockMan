-- A separate, unsynced relation keeps this stress test out of the publication.
-- Include identical indexes. Foreign key targets and authentication stay fixed.
begin;
create unlogged table stress (like lab_weights including all);
insert into stress
select md5('stress-' || i || '-' || w.id::text)::uuid, w.farm_id,
  w.animal_id, w.actor_id, w.observed_utc, w.local_day, w.grams, w.received_at
from lab_weights w cross join generate_series(1,10) as i
where w.farm_id = 'east';
analyze stress;
do $$
begin
  if (select count(*) from stress) <> 1000000 then
    raise exception 'Unexpected stress fixture count';
  end if;
end $$;
select 'million_event_table_bytes', pg_total_relation_size('stress'),
       'including_indexes', pg_indexes_size('stress');
explain (analyze, buffers, timing off)
select local_day, grams from stress
where farm_id='east' and animal_id=md5('animal-42')::uuid
order by local_day desc limit 10;
rollback;
