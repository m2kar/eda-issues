#!/usr/bin/env bash
set -euo pipefail

if ! command -v gh >/dev/null 2>&1; then
  echo "需要安装 GitHub CLI: https://github.com/cli/cli" >&2
  exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
  echo "需要安装 jq: https://stedolan.github.io/jq/" >&2
  exit 1
fi

REPO="${1:-}"
OUT_FILE="${2:-issues_prs.jsonl}"

if [[ -z "$REPO" ]]; then
  echo "用法: $0 owner/repo [output.json]" >&2
  exit 1
fi

# 避免 gh 输出进度条等干扰 JSON
export GH_NO_UPDATE_NOTIFIER=1
export GH_PROMPT_DISABLED=1

# 直接输出原始 Issue/PR 对象为「number + 制表符 + JSON」，每行一条
{
  gh api \
    "/repos/$REPO/issues?state=all" \
    --paginate \
    --jq '.[] | "\(.number)\t" + (tojson)' \
    > "$OUT_FILE"
}

echo "已导出到: $OUT_FILE"

