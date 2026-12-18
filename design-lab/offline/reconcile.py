"""Exercise SQLite -> throwaway Postgres -> second actor with actual replay."""
import base64
import json
import re
import subprocess
import sys
import tempfile
from contextlib import closing
from pathlib import Path

from device import Device


def query(container, sql):
    if not re.fullmatch('[0-9a-f]{64}', container):
        raise ValueError('Expected the disposable Docker container ID')
    result = subprocess.run([
        'docker', 'exec', '-i', container, 'psql', '-X', '-qAt',
        '-v', 'ON_ERROR_STOP=1', '-U', 'postgres', '-d', 'stockman_lab'
    ], input=sql, text=True, capture_output=True)
    if result.returncode:
        raise RuntimeError(result.stderr)
    return result.stdout.strip()


def upload(container, events):
    # Only local synthetic fixtures. Encode the JSON so no values become SQL syntax.
    batch = base64.b64encode(json.dumps(events).encode()).decode()
    return json.loads(query(container, f"""
        begin;
        set local role herd_operator;
        set local lab.actor='worker';
        select json_object_agg(event_id, herd_lab.submit_weight(
          business, farm, animal, event_id, observed_at, local_day, grams))
        from jsonb_to_recordset(convert_from(decode('{batch}', 'base64'), 'UTF8')::jsonb)
        as items(business text, farm text, animal text, event_id uuid,
                 observed_at timestamptz, local_day date, grams int);
        commit;
    """))


def exercise(container, path):
    query(container, r"""
        begin;
        create role herd_operator nologin nosuperuser nobypassrls;
        \i /tmp/model.sql
        insert into businesses values ('A','Test farm business');
        insert into memberships values ('A','worker',false,true),('A','reader',false,true);
        insert into farms values ('A','north');
        insert into assignments values ('A','worker','north','record'),('A','reader','north','read');
        insert into camps values ('A','north','one');
        insert into animals select 'A','north','cow'||i,'one',lpad(i::text,4,'0')
            from generate_series(1,50) i;
        commit;
    """)

    def reopen():
        return closing(Device(path, 'worker', 'A', 'north'))

    for start, end in [(1, 20), (21, 50)]:
        with reopen() as phone:
            for i in range(start, end + 1):
                phone.capture(f'cow{i}', 348500 + i, '2026-12-17T00:05:00+02:00')
    with reopen() as phone:
        events = phone.pending()
        originals = upload(container, events)
        # Deliberately leave local receipts unset as if a reply never arrived.
    with reopen() as phone:
        replay = upload(container, phone.pending())
        if replay != originals or len(replay) != 50:
            raise RuntimeError('A retry changed receipt identity or lost events')
        for event_id, receipt in replay.items():
            phone.acknowledge(event_id, receipt)
    with reopen() as phone:
        if phone.counts() != {'acknowledged': 50}:
            raise RuntimeError('The durable outbox did not drain')

    received = json.loads(query(container, """
        begin;
        set local role herd_operator;
        set local lab.actor='reader';
        select json_agg(json_build_array(event_id,animal_id,grams,local_day,actor_id))
        from herd_lab.weighings;
        commit;
    """))
    expected = [[e['event_id'], e['animal'], e['grams'], e['local_day'], e['actor']] for e in events]
    if sorted(received) != sorted(expected):
        raise RuntimeError('Reader and writer disagree on the recorded history')
    print('PASS: 50 observations, 100 submissions, 50 stable receipts and 50 reader matches')


if __name__ == '__main__':
    with tempfile.TemporaryDirectory() as directory:
        exercise(sys.argv[1], Path(directory) / 'phone.db')
