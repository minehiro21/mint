#!/bin/bash
# 使い方: ./build.sh probe   (RAM上限の確認のみ)
#         ./build.sh         (確認してからビルド。JOBS=2 ./build.sh で並列数変更)
set -euo pipefail
cd "$(dirname "$0")"
JOBS=${JOBS:-4}
LIMITS=(--resource memory=4g --resource memory-swap=5g
        --resource cpu-period=100000 --resource cpu-quota=400000)

echo "== probe"
docker version --format 'docker {{.Server.Version}}'
docker buildx version
docker buildx build "${LIMITS[@]}" --no-cache --progress=plain \
    --output type=cacheonly -f Dockerfile.probe .
[ "${1:-}" = probe ] && exit 0

avail=$(awk '/MemAvailable/{print $2}' /proc/meminfo)
echo "== MemAvailable: $((avail/1024)) MiB"
[ "$avail" -ge $((4608*1024)) ] || { echo "空きRAMが4.5GiB未満。アプリを閉じて再実行"; exit 1; }

log=build-$(date +%Y%m%d-%H%M%S).log
start=$(date +%s)
rc=0
docker buildx build "${LIMITS[@]}" --build-arg JOBS="$JOBS" --progress=plain \
    --load -t openfoam-custom:2612-cpu . 2>&1 | tee "$log" || rc=$?
echo "== exit=$rc elapsed=$(( $(date +%s)-start ))s jobs=$JOBS" | tee -a "$log"
exit "$rc"
