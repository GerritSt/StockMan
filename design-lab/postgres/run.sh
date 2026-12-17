#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
# New throwaway container only. No ports, mounts, host credentials or remote database.
id=$(docker run -d --network none -e POSTGRES_DB=stockman_lab \
  -e POSTGRES_HOST_AUTH_METHOD=trust postgres:16)
trap 'docker rm -fv "$id" >/dev/null' EXIT
for attempt in {1..60}; do
  if docker exec "$id" pg_isready -h 127.0.0.1 -U postgres -d stockman_lab >/dev/null; then break; fi
  sleep 1
done
# Syntax and empty-catalog behaviour only. This is not a deployed schema audit.
docker exec -i "$id" psql -X -v ON_ERROR_STOP=1 -U postgres -d stockman_lab < ../../tools/inspect-legacy.sql
docker cp model.sql "$id:/tmp/model.sql"
docker cp verify.sql "$id:/tmp/verify.sql"
docker exec "$id" psql -X -v ON_ERROR_STOP=1 -U postgres -d stockman_lab -f /tmp/verify.sql
python3 ../offline/reconcile.py "$id"
