#!/usr/bin/env bash
# Builds the action's Dockerfile and runs it end-to-end against a fake GitHub API.
# Usage: tests/integration/run_docker_integration.sh   (needs docker and python3)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WORK="$(mktemp -d)"
PORT="${MOCK_GITHUB_PORT:-18080}"
IMAGE="pr-size-labeler:integration"
SERVER_PID=""

cleanup() {
  [ -n "$SERVER_PID" ] && kill "$SERVER_PID" 2>/dev/null || true
  rm -rf "$WORK"
}
trap cleanup EXIT

fail() { echo "FAIL: $*" >&2; echo "--- requests seen:" >&2; cat "$WORK/requests.log" >&2 || true; exit 1; }

echo '{"pull_request":{"number":42}}' > "$WORK/event.json"
: > "$WORK/requests.log"

python3 "$ROOT/tests/integration/mock_github.py" "$PORT" "$WORK/requests.log" &
SERVER_PID=$!
for _ in $(seq 50); do
  curl -s "http://127.0.0.1:$PORT/" >/dev/null 2>&1 && break
  sleep 0.1
done

docker build -t "$IMAGE" "$ROOT"

# Same arguments action.yml passes, with defaults for everything but the API URL.
# docker cp rather than a bind mount, so this also works when the daemon doesn't share our filesystem.
CONTAINER="$(docker create \
  --add-host=host.docker.internal:host-gateway \
  -e GITHUB_REPOSITORY=acme/widgets \
  -e GITHUB_EVENT_PATH=/tmp/event.json \
  "$IMAGE" \
  --github_token=test-token \
  --github_api_url="http://host.docker.internal:$PORT" \
  --xs_label=size/xs --xs_max_size=10 \
  --s_label=size/s --s_max_size=100 \
  --m_label=size/m --m_max_size=500 \
  --l_label=size/l --l_max_size=1000 \
  --xl_label=size/xl \
  --fail_if_xl=false \
  --message_if_xl="too big" \
  --files_to_ignore= \
  --ignore_line_deletions=false \
  --ignore_file_deletions=false)"
docker cp "$WORK/event.json" "$CONTAINER:/tmp/event.json"
docker start -a "$CONTAINER" || { docker rm -f "$CONTAINER" >/dev/null; fail "container exited non-zero"; }
docker rm -f "$CONTAINER" >/dev/null

grep -qF 'POST /repos/acme/widgets/issues/42/labels {"labels":["size/s"]}' "$WORK/requests.log" \
  || fail "expected size/s to be added"
grep -qF 'DELETE /repos/acme/widgets/issues/42/labels/size%2Fxs' "$WORK/requests.log" \
  || fail "expected stale size/xs to be removed"
if grep -q 'labels/bug' "$WORK/requests.log"; then fail "unrelated label was touched"; fi

echo "PASS: docker integration test"
