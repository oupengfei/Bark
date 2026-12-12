#!/usr/bin/env bash
# 新建一条变更/故障记录（change.md + handover.md）。
# 用法：bash ops/scripts/new-record.sh 2026-12-12 "rename-opfbark" "改名 opfbark 并移除捐赠入口"
set -euo pipefail

REPO_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
cd "$REPO_ROOT"

DATE=${1:-}
SLUG=${2:-}
TITLE=${3:-$SLUG}

if [[ -z $DATE || -z $SLUG ]]; then
  echo "用法: bash ops/scripts/new-record.sh <YYYY-MM-DD> <kebab-slug> [标题]" >&2
  exit 1
fi
if [[ ! $DATE =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
  echo "日期格式应为 YYYY-MM-DD，收到：$DATE" >&2
  exit 1
fi
if [[ ! $SLUG =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
  echo "slug 只能是小写字母/数字/连字符，收到：$SLUG" >&2
  exit 1
fi

NAME="$DATE-$SLUG"
DIR="ops/records/$NAME"
if [[ -e $DIR ]]; then
  echo "已存在：$DIR" >&2
  exit 1
fi

mkdir -p "$DIR"
sed -e "s|YYYY-MM-DD|$DATE|g" -e "s|<一句话标题>|$TITLE|g" \
  ops/templates/change.md | awk '/^# 变更：/{f=1} f' > "$DIR/change.md"
sed -e "s|<与 change.md 同一个标题>|$TITLE|g" \
    -e "s|<同一目录>|$NAME|g" \
    -e "s|<目录>|$NAME|g" \
    ops/templates/handover.md | awk '/^# 交接：/{f=1} f' > "$DIR/handover.md"

echo "已创建：$DIR"
echo "接下来：1) 填写 change.md 与 handover.md  2) 在 ops/README.md 索引表加一行  3) bash ops/scripts/check-records.sh"
