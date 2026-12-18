#!/usr/bin/env bash
set -euo pipefail
# Fixed CLI ports and local development keys belong on a throwaway runner only.
[[ "${RUNNER_ENVIRONMENT:-}" == github-hosted && "${RUNNER_OS:-}" == Linux ]] || {
  echo "Use the isolated GitHub-hosted Linux workflow"; exit 2;
}
umask 077
src="$PWD"
export LAB_DIR="$(mktemp -d)"
export LAB_ID="stockman${GITHUB_RUN_ID}x${GITHUB_RUN_ATTEMPT}"
export LAB_DB="supabase_db_$LAB_ID"
export LAB_PS="sync-$LAB_ID"
cleanup() {
  docker rm -f "$LAB_PS" >/dev/null 2>&1 || true
  (cd "$LAB_DIR" && supabase stop --no-backup >/dev/null 2>&1) || true
  python3 -c 'import os,shutil; shutil.rmtree(os.environ["LAB_DIR"])'
}
trap cleanup EXIT
supabase --version
flutter --version
flutter pub get
cd "$LAB_DIR"
supabase init
if [[ ! -f supabase/config.toml ]]; then supabase config convert --to toml; fi
sed -i "s/^project_id = .*/project_id = \"$LAB_ID\"/" supabase/config.toml
grep -Fxq "project_id = \"$LAB_ID\"" supabase/config.toml
# Supabase prints credentials at startup. Keep all output inside the temporary directory.
supabase start -x realtime,storage-api,imgproxy,mailpit,postgres-meta,studio,edge-runtime,logflare,vector,supavisor >start.log 2>&1 || {
  echo "Supabase failed to start"; docker ps -a --format '{{.Names}} {{.Status}}'; exit 1;
}
supabase status -o json >status.json 2>status.log
cd "$src"
python3 provision.py
image=journeyapps/powersync-service@sha256:c08305a4f413291589de54b1b0ab08dcf41cac8eeb6bb07c81713271f65db62d
docker pull "$image"
docker run -d --name "$LAB_PS" --network "supabase_network_$LAB_ID" \
  -p 127.0.0.1:18080:8080 -v "$LAB_DIR/config:/config:ro" \
  -e POWERSYNC_CONFIG_PATH=/config/service.yaml \
  "$image" start -r unified >/dev/null
curl -fsS --retry 35 --retry-all-errors --retry-delay 2 \
  http://127.0.0.1:18080/probes/liveness >/dev/null
echo "PowerSync service live"
if [[ "${1:-}" == android ]]; then
  python3 ../phones/pair.py
  exit 0
fi
flutter analyze --no-pub
for step in prime rejoin; do
  LAB_STEP="$step" flutter test --no-pub -r expanded --timeout 3m test/pair_test.dart
done
# The interrupted child cannot return a passing test. Require a marker written
# inside its open transaction and verify the exact rows and queue in a fresh VM.
if LAB_STEP=interrupted flutter test --no-pub -r expanded --timeout 1m \
    test/sync_test.dart >"$LAB_DIR/interrupted.log" 2>&1; then
  echo "Expected an interrupted test process"; exit 1
fi
grep -Fxq "20 committed" "$LAB_DIR/in-transaction"
for step in recovery capture replay; do
  LAB_STEP="$step" flutter test --no-pub -r expanded --timeout 3m test/sync_test.dart
done
docker exec -i "$LAB_DB" psql -U postgres -X -v ON_ERROR_STOP=1 <seed.sql
python3 meter.py &
meter_pid=$!
for i in {1..50}; do [[ -f "$LAB_DIR/downstream" ]] && break; sleep 0.1; done
LAB_STEP=capacity flutter test --no-pub -r expanded --timeout 5m test/sync_test.dart
kill "$meter_pid"
echo "closed_client_bytes=$(stat -c %s "$LAB_DIR/large.sqlite")"
docker exec "$LAB_DB" psql -U postgres -X -At -c "select 'local_bucket_database_bytes=' || pg_database_size('ps_buckets')"
docker exec -i "$LAB_DB" psql -U postgres -X -v ON_ERROR_STOP=1 <scale.sql
