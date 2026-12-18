-- Private, metadata-only review for an authorised PostgreSQL development project.
-- No credentials, rows, object contents, policy expressions or function bodies.
begin read only;
set local statement_timeout = '15s';
set local lock_timeout = '2s';

with expected(relation_name, columns_used) as (
  values
    ('farmers','id name surname email phone profile_image_url last_signin'),
    ('farms','id farmer_id name location type size'),
    ('camps','id farm_id name location size'),
    ('cattle','id farm_id camp_id tag_number tag_colour sex breed birth_date wean_date wean_weight group_name note status current_pregnancy_status'),
    ('weight_logs','id cattle_id date weight'),
    ('treatment_logs','id cattle_id date treatment_name dosage notes'),
    ('pregnancies','id cattle_id conception_date conception_method expected_calving_date pregnancy_status end_date notes'),
    ('calvings','id pregnancy_id cow_id calf_id calving_date outcome notes'),
    ('cattle_documents','id cattle_id file_path title type')
), targets as (
  select *, to_regclass(format('public.%I', relation_name)) as relation_id
  from expected
)
select t.relation_name,
       case when c.oid is null then 'missing or invisible'
            when c.relkind not in ('r','p') then 'review relation type'
            else 'present' end as inventory,
       array(select col from unnest(string_to_array(columns_used, ' ')) col
             where not exists (select from pg_attribute a
                 where a.attrelid=t.relation_id and a.attname=col
                 and a.attnum>0 and not a.attisdropped)) as missing_client_fields,
       c.relrowsecurity as rls_enabled,
       (select count(*) from pg_policy p where p.polrelid=t.relation_id) as policy_count,
       (select count(*) from pg_constraint k where k.conrelid=t.relation_id
           and k.contype='f') as foreign_keys,
       (select count(*) from pg_index i where i.indrelid=t.relation_id
           and i.indisunique and i.indisvalid) as unique_indexes,
       exists(select from pg_publication_tables pt where pt.schemaname='public'
              and pt.tablename=t.relation_name and pt.pubname='supabase_realtime') as realtime
from targets t left join pg_class c on c.oid=t.relation_id
order by 1;

select a.attrelid::regclass as relation_name, a.attname as field,
       format_type(a.atttypid,a.atttypmod) as data_type, a.attnotnull as required
from pg_attribute a join pg_class c on c.oid=a.attrelid
where c.relnamespace='public'::regnamespace
  and c.relname in ('farmers','farms','camps','cattle','weight_logs','treatment_logs',
                    'pregnancies','calvings','cattle_documents')
  and a.attnum>0 and not a.attisdropped
order by 1, a.attnum;

select schemaname, tablename, cmd, permissive, roles, count(*) as policy_count
from pg_policies
where (schemaname='public' and tablename in
      ('farmers','farms','camps','cattle','weight_logs','treatment_logs',
       'pregnancies','calvings','cattle_documents'))
   or (schemaname='storage' and tablename in ('buckets','objects'))
group by 1,2,3,4,5 order by 1,2,3;
rollback;
