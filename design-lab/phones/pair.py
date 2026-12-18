"""Two fresh emulators on the disposable workflow. Never target attached devices."""
import json
import os
import subprocess as sp
import time
import uuid
from pathlib import Path

assert os.environ["RUNNER_ENVIRONMENT"] == "github-hosted"
root = Path(os.environ["LAB_DIR"])
sdk = Path(os.environ["ANDROID_HOME"])
bridge = str(sdk / "platform-tools/adb")
apk = Path(os.environ["RUNNER_TEMP"]) / "weighlab/build/app/outputs/flutter-apk/app-debug.apk"
package = "dev.stockman.weighlab"
clients = json.loads((root / "clients.json").read_text())
animal = "00000000-0000-4000-8000-000000000004"
herd = [{"id": animal, "farm_id": "west", "tag": "0017"}]
devices = []


def wait_for(label, probe, seconds=100):
    start = time.monotonic()
    while time.monotonic() - start < seconds:
        value = probe()
        if value:
            return value
        time.sleep(0.5)
    raise RuntimeError("Timeout: " + label)


def server(expected):
    sql = """select coalesce(json_agg(to_jsonb(w)-'received_at' order by id),'[]')
             from lab_weights w where farm_id='west'"""
    result = sp.check_output(["docker", "exec", os.environ["LAB_DB"], "psql",
                              "-U", "postgres", "-XAt", "-c", sql], text=True)
    assert json.loads(result) == expected, "Server events differ"


class Device:
    def __init__(self, avd, port, name):
        self.name = name
        self.serial = f"emulator-{port}"
        self.log = root / (name + ".log")
        with self.log.open("w") as log:
            self.proc = sp.Popen([str(sdk / "emulator/emulator"), "-avd", avd,
                                  "-port", str(port), "-no-window", "-no-audio",
                                  "-no-boot-anim", "-no-snapshot", "-no-metrics",
                                  "-gpu", "swiftshader_indirect", "-cores", "2",
                                  "-memory", "2048"], stdout=log, stderr=sp.STDOUT)
        devices.append(self)

    def adb(self, *args, data=None, check=True):
        result = sp.run([bridge, "-s", self.serial, *args], text=True, timeout=90,
                        input=data, capture_output=True)
        if check and result.returncode:
            raise RuntimeError(f"{self.name}: adb {args[0]} failed: {result.stderr[:180]}")
        return result.stdout.strip()

    def private(self, command, **kwargs):
        return self.adb("shell", "-T", f"run-as {package} sh -c '{command}'", **kwargs)

    def install(self):
        def boot():
            if self.proc.poll() is not None:
                lines = self.log.read_text().splitlines()
                print([s[:140] for s in lines if "ERROR" in s or "PANIC" in s][-5:])
                raise RuntimeError("Emulator stopped")
            return self.adb("shell", "getprop", "sys.boot_completed", check=False) == "1"
        wait_for(self.name + " boot", boot, 210)
        self.adb("shell", "input", "keyevent", "82")
        outcome = self.adb("install", "-t", str(apk))
        assert "Success" in outcome, outcome[:200]
        config = dict(clients[self.name], key=clients["key"])
        self.private("mkdir -p files && cat > files/lab.json", data=json.dumps(config))
        self.start()
        print(self.name, "booted with its own private app data", flush=True)

    def start(self):
        self.adb("shell", "am", "start", "-W", "-n", package + "/.MainActivity")

    def radios(self, on):
        flag = "enable" if on else "disable"
        self.adb("shell", "cmd", "connectivity", "airplane-mode", "disable" if on else "enable")
        for radio in ("wifi", "data"):
            self.adb("shell", "svc", radio, flag)
        actual = self.adb("shell", "settings", "get", "global", "airplane_mode_on")
        assert actual == ("0" if on else "1")

    def command(self, cmd="state"):
        self.private("cat > files/next && mv files/next files/request", data=cmd)
        def reply():
            return self.private("if test -f files/reply; then cat files/reply; rm files/reply; fi")
        try:
            result = json.loads(wait_for(self.name + " app " + cmd, reply, 65))
        except RuntimeError:
            log = self.adb("logcat", "-d", "-s", "flutter:I", check=False)
            for line in log.splitlines():
                if "WeighLab startup failed:" in line:
                    print(line.split("WeighLab startup failed:")[-1][:64])
            raise
        assert "error" not in result, result.get("error")
        assert result["review"] == 0
        return result

    def sync(self, expected):
        if self.adb("shell", "settings", "get", "global", "airplane_mode_on") == "1":
            self.radios(True)
        self.command("connect")
        def matches():
            s = self.command()
            self.progress = (s["connected"], len(s["herd"]), len(s["rows"]), len(s["pending"]))
            return (s["connected"] and s["herd"] == herd and not s["pending"]
                    and s["rows"] == expected)
        try:
            wait_for(self.name + " sync " + str(len(expected)), matches)
        except RuntimeError:
            print(self.name, "connected, herd, weights, pending:", getattr(self, "progress", None))
            raise

    def capture(self, cmd, n):
        state = self.command(cmd)
        assert not state["connected"] and state["herd"] == herd
        events = state["rows"]
        assert len(events) == len(state["pending"]) == n
        assert sorted(state["pending"]) == [row["id"] for row in events]
        assert sorted(row["grams"] for row in events) == [348500 + 10*i for i in range(n)]
        for row in events:
            assert uuid.UUID(row["id"]).version == 4
            assert row["actor_id"] == clients[self.name]["id"]
            assert row["animal_id"] == animal and row["farm_id"] == "west"
        return events


def ordered(events):
    return sorted(events, key=lambda row: row["id"])


def exercise():
    sp.run([bridge, "start-server"], check=True)
    a = Device("westA", 5554, "alice")
    b = Device("westB", 5556, "bob")
    assert clients[a.name]["id"] != clients[b.name]["id"]
    for device in devices:
        device.install()
        device.sync([])
        device.command("disconnect")
        device.radios(False)
    for device in devices:
        first = device.capture("twenty", 20)
        device.adb("shell", "am", "force-stop", package)
        assert not device.adb("shell", "pidof", package, check=False)
        device.start()
        assert device.capture("state", 20) == first
        print(device.name, "airplane restart: 20 exact records + queue IDs", flush=True)
    left, right = a.capture("thirty", 50), b.capture("thirty", 50)
    both = ordered(left + right)
    assert len({row["id"] for row in both}) == 100
    server([])
    print("Offline: 50 per phone, zero server records", flush=True)
    a.sync(left)
    server(left)
    assert b.capture("state", 50) == right
    print("A online: 50 on server, B still sees only its own 50", flush=True)
    b.sync(both)
    a.sync(both)
    server(both)
    print("Android pair: 100 matching events on A, B and Postgres, 0 pending", flush=True)
    for device in devices:
        device.command("disconnect")
        device.radios(False)
    extra = []
    for device in devices:
        state = device.command("one")
        assert len(state["pending"]) == 1
        row, = [r for r in state["rows"] if r["id"] in state["pending"]]
        assert row["actor_id"] == clients[device.name]["id"] and row["grams"] == 348500
        extra.append(row)
    server(both)
    end = ordered(both + extra)
    b.sync(ordered(both + [extra[1]]))
    server(ordered(both + [extra[1]]))
    a.sync(end)
    b.sync(end)
    server(end)
    print("Reverse order: 102 matching events, 0 pending, equal readings retained", flush=True)


try:
    exercise()
finally:
    for device in devices:
        if device.proc.poll() is None:
            device.proc.terminate()
