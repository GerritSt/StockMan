"""Executable design with synthetic data. No network, production auth or device secrets."""
import json
import sqlite3
from datetime import datetime
from uuid import uuid4


class Device:
    """Partition local data by signed-in user, business and farm.

    This SQLite example models recovery, not encryption or access control.
    The caller supplies a previously authorised scope in the test harness.
    """

    def __init__(self, path, user, business, farm):
        self.db = sqlite3.connect(path)
        self.user, self.business, self.farm = user, business, farm
        self.scope = json.dumps([user, business, farm])
        self.db.executescript("""
            pragma foreign_keys = on;
            create table if not exists observations (
                scope text, event_id text, payload text not null,
                receipt text, primary key (scope, event_id)
            );
            create table if not exists outbox (
                scope text, event_id text,
                status text not null check (status in ('pending', 'rejected')),
                primary key (scope, event_id),
                foreign key (scope, event_id) references observations
            );
        """)

    def close(self):
        self.db.close()

    def capture(self, animal, grams, observed_at):
        moment = datetime.fromisoformat(observed_at)
        if moment.utcoffset() is None or type(grams) is not int or grams <= 0 or not animal:
            raise ValueError('Expected a tagged animal, positive integer grams and time with offset')
        event = dict(event_id=str(uuid4()), business=self.business, farm=self.farm,
                     actor=self.user, animal=animal, observed_at=observed_at,
                     local_day=moment.date().isoformat(), grams=grams)
        with self.db:
            self.db.execute("insert into observations values (?,?,?,null)",
                            (self.scope, event['event_id'], json.dumps(event)))
            self.db.execute("insert into outbox values (?,?,'pending')",
                            (self.scope, event['event_id']))
        return event['event_id']

    def pending(self):
        rows = self.db.execute("""
            select payload from observations join outbox using (scope, event_id)
            where scope=? and status='pending' order by observations.rowid
        """, (self.scope,))
        return [json.loads(row[0]) for row in rows]

    def acknowledge(self, event_id, receipt):
        if not receipt:
            raise ValueError('A receipt is required')
        with self.db:
            removed = self.db.execute("""
                delete from outbox where scope=? and event_id=? and status='pending'
            """, (self.scope, event_id))
            if not removed.rowcount:
                old = self.db.execute("""
                    select receipt from observations where scope=? and event_id=?
                """, (self.scope, event_id)).fetchone()
                if old != (receipt,):
                    raise ValueError('Unknown, rejected or conflicting receipt')
                return
            self.db.execute("update observations set receipt=? where scope=? and event_id=?",
                            (receipt, self.scope, event_id))

    def reject(self, event_id):
        with self.db:
            self.db.execute("""
                update outbox set status='rejected'
                where scope=? and event_id=? and status='pending'
            """, (self.scope, event_id))

    def counts(self):
        return dict(self.db.execute("""
            select coalesce(status,'acknowledged'), count(*)
            from observations left join outbox using (scope, event_id)
            where scope=? group by status
        """, (self.scope,)))
