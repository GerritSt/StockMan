import sqlite3
import tempfile
import unittest
from pathlib import Path

from device import Device

AT = '2026-12-17T00:05:00+02:00'


class FieldChecks(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.path = Path(folder.name) / 'device.db'
        self.d = self.open()

    def open(self, user='worker', business='A', farm='north'):
        d = Device(self.path, user, business, farm)
        self.addCleanup(d.close)
        return d

    def test_restart_and_lost_receipt(self):
        for index in range(20):
            self.d.capture(str(index), 348500, AT)
        self.d.close()
        restarted = self.open()
        self.assertEqual(restarted.counts(), {'pending': 20})
        for index in range(20, 50):
            restarted.capture(str(index), 348500, AT)
        batch = restarted.pending()
        self.assertEqual(len(batch), 50)
        self.assertEqual(batch[0]['local_day'], '2026-12-17')
        restarted.close()  # connection lost after upload, before local acknowledgement
        resumed = self.open()
        self.assertEqual(resumed.pending(), batch)
        for event in batch:
            resumed.acknowledge(event['event_id'], 'receipt-' + event['event_id'])
        self.assertEqual(resumed.counts(), {'acknowledged': 50})
        self.assertEqual(self.open().pending(), [])

    def test_atomic_on_local_failure(self):
        self.d.db.execute("""create trigger disk_error before insert on outbox
                             begin select raise(abort, 'write interrupted'); end""")
        with self.assertRaises(sqlite3.IntegrityError):
            self.d.capture('cow1', 348500, AT)
        self.assertEqual(self.open().counts(), {})

    def test_distinct_matches_and_duplicate_acknowledgement(self):
        first = self.d.capture('cow1', 348500, AT)
        second = self.d.capture('cow1', 348500, AT)
        self.assertNotEqual(first, second)
        self.d.acknowledge(first, 'receipt-1')
        self.d.acknowledge(first, 'receipt-1')
        with self.assertRaises(ValueError):
            self.d.acknowledge(first, 'different')
        self.assertEqual([e['event_id'] for e in self.d.pending()], [second])

    def test_revocation_and_account_switch(self):
        eid = self.d.capture('cow1', 348500, AT)
        for other in (self.open(user='reader'), self.open(business='B'), self.open(farm='south')):
            self.assertEqual(other.counts(), {})
            self.assertEqual(other.pending(), [])
            with self.assertRaises(ValueError):
                other.acknowledge(eid, 'wrong-device')
        self.d.reject(eid)
        self.assertEqual(self.open().counts(), {'rejected': 1})
        self.assertEqual(self.d.pending(), [])
        with self.assertRaises(ValueError):
            self.d.acknowledge(eid, 'late')

    def test_invalid_observations_do_not_enter_queue(self):
        for mass, when in [(0, AT), (-1, AT), (1.5, AT), (200, '2026-12-17T08:00:00')]:
            with self.assertRaises(ValueError):
                self.d.capture('cow1', mass, when)
        self.assertEqual(self.d.counts(), {})
