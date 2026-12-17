#!/usr/bin/env bash
# Start a ZEO container from IMAGE, write data with a ZODB client, restart
# the server and check the data is still there.
#
#   test/smoke-test.sh IMAGE [PLATFORM]
set -euo pipefail

IMAGE=$1
PLATFORM=${2:-}
NAME=zeo-smoke-$$
NET=zeo-smoke-$$
HERE=$(cd "$(dirname "$0")" && pwd)
PLATFORM_ARGS=()
if [[ -n "$PLATFORM" ]]; then
    PLATFORM_ARGS=(--platform "$PLATFORM")
fi

cleanup() {
    docker rm -f "$NAME" >/dev/null 2>&1 || true
    docker network rm "$NET" >/dev/null 2>&1 || true
}
trap cleanup EXIT

wait_for_zeo() {
    for _ in $(seq 1 30); do
        if docker exec "$NAME" grep -q "listening on" /data/log/zeo.log 2>/dev/null; then
            return 0
        fi
        sleep 1
    done
    echo "ZEO did not start:" >&2
    docker logs "$NAME" >&2
    return 1
}

run_client() {
    docker run --rm "${PLATFORM_ARGS[@]}" --network "$NET" \
        -v "$HERE:/test:ro" "$IMAGE" /app/bin/python /test/client.py zeo 8100 "$1"
}

echo "== $IMAGE ${PLATFORM}"
docker network create "$NET" >/dev/null
docker run -d "${PLATFORM_ARGS[@]}" --name "$NAME" --network "$NET" --network-alias zeo "$IMAGE" >/dev/null
docker exec "$NAME" /app/bin/python -c \
    "import sys, platform, importlib.metadata as m; print('python', sys.version.split()[0], platform.machine(), 'ZEO', m.version('ZEO'), 'ZODB', m.version('ZODB'))"
wait_for_zeo
run_client write

# Truncate the log so wait_for_zeo sees the restarted server.
docker exec "$NAME" sh -c ': > /data/log/zeo.log'
docker restart "$NAME" >/dev/null
wait_for_zeo
run_client verify

if docker exec "$NAME" grep -iE "traceback|error" /data/log/zeo.log; then
    echo "Errors in ZEO log" >&2
    exit 1
fi
echo "== $IMAGE: passed"
