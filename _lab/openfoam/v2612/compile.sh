#!/bin/bash
# /opt/OpenFOAM/OpenFOAM-v2612 (BuildKit cache mount) でコンパイルする。
set -eo pipefail
sh /scripts/cgroup-check.sh
report() {
    cg=$(awk -F: '$1=="0"{print $3}' /proc/self/cgroup)
    for d in "/sys/fs/cgroup$cg" /sys/fs/cgroup; do
        [ -r "$d/memory.max" ] || continue
        echo "== memory.peak(bytes): $(cat "$d/memory.peak" 2>/dev/null)"
        echo "== memory.events:"; cat "$d/memory.events"
        break
    done
}
trap report EXIT

P=/opt/OpenFOAM/OpenFOAM-v2612
if [ ! -f "$P/.extracted" ]; then
    tar -xzf /src/OpenFOAM-v2612.tgz -C "$P" --strip-components=1
    touch "$P/.extracted"
fi
cd "$P"

# ThirdPartyを使わず、Ubuntuのライブラリを使う
bin/tools/foamConfigurePaths \
    -boost boost-system -cgal cgal-system -fftw fftw-system \
    -kahip kahip-none -scotch scotch-system

set +e
source etc/bashrc
set -e
export WM_NCOMPPROCS="$JOBS"
./Allwmake -j "$JOBS" -s 2>&1 | tee log.Allwmake

# Allwmakeは一部が失敗しても先へ進むことがあるので成果物を確認する
missing=0
for c in blockMesh snappyHexMesh surfaceFeatureExtract checkMesh \
         decomposePar reconstructPar simpleFoam potentialFoam icoFoam; do
    command -v "$c" >/dev/null || { echo "MISSING: $c"; missing=1; }
done
for l in libscotchDecomp.so libptscotchDecomp.so; do
    [ -n "$(find platforms -name "$l" -print -quit)" ] || { echo "MISSING: $l"; missing=1; }
done
[ "$missing" = 0 ]
