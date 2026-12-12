#!/usr/bin/env bash
# 校验 ops/records 下的变更/故障记录是否完整。
# 用法：bash ops/scripts/check-records.sh
set -uo pipefail

REPO_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
cd "$REPO_ROOT"

fail=0
emit() {
  if [[ ${GITHUB_ACTIONS:-} == "true" ]]; then
    echo "::error::$1"
  else
    echo "ERROR: $1"
  fi
  fail=1
}

CHANGE_SECTIONS=(
  "## 背景与目标"
  "## 改动内容"
  "## 影响范围"
  "## 验证方式"
  "## 风险与回滚"
  "## 关联"
)
HANDOVER_SECTIONS=(
  "## 当前状态"
  "## 关键入口"
  "## 决策与坑"
  "## 待办与遗留"
  "## 接手先看什么"
)

for t in ops/templates/change.md ops/templates/handover.md ops/README.md; do
  [[ -f $t ]] || emit "缺少 $t"
done

shopt -s nullglob
records=(ops/records/*/)
if [[ ${#records[@]} -eq 0 ]]; then
  echo "没有记录目录，跳过（ops/records/ 为空）"
  exit "$fail"
fi

for dir in "${records[@]}"; do
  name=$(basename "$dir")
  if [[ ! $name =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}-[a-z0-9][a-z0-9-]*$ ]]; then
    emit "$name: 目录名不符合 YYYY-MM-DD-<kebab-slug>"
  fi

  change="$dir/change.md"
  handover="$dir/handover.md"

  if [[ ! -f $change ]]; then
    emit "$name: 缺少 change.md（变更文档）"
  else
    for s in "${CHANGE_SECTIONS[@]}"; do
      grep -qF -- "$s" "$change" || emit "$name/change.md: 缺少小节「$s」"
    done
  fi

  if [[ ! -f $handover ]]; then
    emit "$name: 缺少 handover.md（交接文档）"
  else
    for s in "${HANDOVER_SECTIONS[@]}"; do
      grep -qF -- "$s" "$handover" || emit "$name/handover.md: 缺少小节「$s」"
    done
    grep -qF -- "$name" "$handover" || emit "$name/handover.md: 未写回对应记录目录名"
  fi

  grep -qF -- "$name" ops/README.md || emit "$name: 未在 ops/README.md 的索引表里登记"
done

if [[ $fail -eq 0 ]]; then
  echo "OK: ${#records[@]} 条记录全部通过校验"
fi
exit "$fail"
