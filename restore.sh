#!/usr/bin/env bash
# 回退 dsh-nginx 到改动前的状态(思路1 之前)。
#
#   bash /root/dsh-nginx/restore.sh
#
# 做的事:
#   1) 用备份还原 nginx.conf.template 和 docker-compose.yml
#   2) 重建容器
#   3) 打印恢复后的监听状态
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR"

TS="$(cat .backup-ts 2>/dev/null | cut -d= -f2)"
if [[ -z "$TS" ]]; then
  echo "找不到 .backup-ts,无法定位备份" >&2
  exit 1
fi

for f in nginx.conf.template docker-compose.yml; do
  if [[ -f "$f.bak-$TS" ]]; then
    cp -p "$f.bak-$TS" "$f"
    echo "已还原 $f  <- $f.bak-$TS"
  else
    echo "备份 $f.bak-$TS 不存在,跳过" >&2
  fi
done

docker-compose up -d --force-recreate

echo
echo "恢复后的监听状态:"
ss -ltn 2>/dev/null | grep -E ":308[01]" || echo "(没有 3080/3081 相关监听)"
