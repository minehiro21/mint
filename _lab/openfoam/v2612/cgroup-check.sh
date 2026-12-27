#!/bin/sh
# RAM上限が実際に効いていなければ失敗する。読めない場合も失敗にする。
cg=$(awk -F: '$1=="0"{print $3}' /proc/self/cgroup)
for d in "/sys/fs/cgroup$cg" /sys/fs/cgroup; do
    [ -r "$d/memory.max" ] && { CGDIR=$d; break; }
done
[ -n "${CGDIR:-}" ] || { echo "ERROR: cgroup v2 の memory.max が読めない" >&2; exit 1; }
max=$(cat "$CGDIR/memory.max")
echo "memory.max=$max memory.swap.max=$(cat "$CGDIR/memory.swap.max" 2>/dev/null)"
case $max in
    max) echo "ERROR: RAM上限が適用されていない" >&2; exit 1 ;;
esac
[ "$max" -le 4294967296 ] || { echo "ERROR: RAM上限が4GiBを超えている" >&2; exit 1; }
