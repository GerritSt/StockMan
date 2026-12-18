"""Provision only a disposable local CLI instance. Never pass a hosted URL."""
import base64
import json
import os
import secrets
import subprocess
import time
import uuid
from pathlib import Path
from urllib.error import HTTPError
from urllib.request import Request, urlopen

root = Path(os.environ["LAB_DIR"])
db = os.environ["LAB_DB"]
status = json.loads((root / "status.json").read_text())
api = "http://127.0.0.1:54321"
assert status["API_URL"].rstrip("/") == api
key = status["ANON_KEY"]


def request(path, body=None, login=None, expected=None):
    headers = {"apikey": key, "Content-Type": "application/json"}
    if login:
        headers["Authorization"] = "Bearer " + login["token"]
    data = json.dumps(body).encode() if body is not None else None
    try:
        with urlopen(Request(api + path, data, headers), timeout=10) as response:
            result = json.load(response)
    except HTTPError as exc:
        code = json.load(exc).get("code")
        if expected and code == expected:
            return
        raise RuntimeError(f"Unexpected HTTP {exc.code}, code {code}") from None
    if expected:
        raise AssertionError(f"Expected rejection {expected}")
    return result


def sql(statement, *options):
    subprocess.run(["docker", "exec", "-i", db, "psql", "-U", "postgres",
                    "-X", "-q", "-v", "ON_ERROR_STOP=1", *options],
                   input=statement, text=True, check=True)


users = {}
variables = []
for role in ("operator", "reader", "other", "alice", "bob"):
    session = request("/auth/v1/signup", {"email": role + "@example.com",
                                          "password": secrets.token_urlsafe(30)})
    uid = str(uuid.UUID(session["user"]["id"]))
    users[role] = {"id": uid, "token": session["access_token"]}
    variables += ["-v", role + "=" + uid]
sql(Path("schema.sql").read_text(), *variables)
sql("create database ps_buckets;")
time.sleep(2)
for role, farm in (("operator", "north"), ("reader", "north"), ("other", "east")):
    rows = request("/rest/v1/lab_animals?select=farm_id,tag", login=users[role])
    assert rows == [{"farm_id": farm, "tag": "0017"}]

sample = dict(id=str(uuid.uuid4()), farm_id="north", actor_id=users["operator"]["id"],
              animal_id="00000000-0000-4000-8000-000000000001", grams=348500,
              observed_utc="2026-12-17T22:10:00Z", local_day="2026-12-18")
for role, changes, code in [
    ("reader", dict(actor_id=users["reader"]["id"]), "42501"),
    ("operator", dict(actor_id=users["other"]["id"]), "42501"),
    ("operator", dict(farm_id="south"), "42501"),
    ("operator", dict(animal_id="00000000-0000-4000-8000-000000000002"), "23503"),
    ("operator", dict(grams=0), "23514"),
]:
    request("/rest/v1/rpc/lab_submit", {"event": sample | changes}, users[role], code)
assert request("/rest/v1/lab_weights", login=users["operator"]) == []
print("Supabase Auth + PostgREST verified 3 scoped reads, 5 rejected mutations, zero rows")

(root / "clients.json").write_text(json.dumps({"key": key, **users}))
config = root / "config"
config.mkdir(mode=0o755)
config.chmod(0o755)
(config / "sync-config.yaml").write_bytes(Path("streams.yaml").read_bytes())
# Inline public verification keys for asymmetric tokens and the disposable
# CLI secret for legacy local HS256. Never send service credentials to Flutter.
header = users["operator"]["token"].split(".")[0]
alg = json.loads(base64.urlsafe_b64decode(header + "==="))["alg"]
if alg == "HS256":
    auth = {"supabase": True, "supabase_jwt_secret": status["JWT_SECRET"]}
else:
    jwks = request("/auth/v1/.well-known/jwks.json")
    assert jwks["keys"]
    auth = {"jwks": jwks, "audience": ["authenticated"]}


def pg(name):
    return {"type": "postgresql", "sslmode": "disable",
            "uri": f"postgresql://postgres:postgres@{db}:5432/{name}"}


service = {"replication": {"connections": [pg("postgres")]},
           "storage": pg("ps_buckets"), "port": 8080,
           "sync_config": {"path": "/config/sync-config.yaml"},
           "client_auth": auth, "telemetry": {"disable_telemetry_sharing": True}}
(config / "service.yaml").write_text(json.dumps(service))
for path in config.iterdir():
    path.chmod(0o644)
