#!/usr/bin/env bash
set -euo pipefail

if ! command -v jq >/dev/null 2>&1; then
  echo "需要安装 jq: https://stedolan.github.io/jq/" >&2
  exit 1
fi

REPO="${1:-}"
INPUT="${2:-}"

if [[ -z "$REPO" || -z "$INPUT" ]]; then
  echo "用法: $0 owner/repo path/to/issues.jsonl" >&2
  exit 1
fi

if [[ ! -f "$INPUT" ]]; then
  echo "找不到输入文件: $INPUT" >&2
  exit 1
fi

# 以仓库名作为目录名，例如 owner/repo -> repo
PROJECT_NAME="${REPO##*/}"
OUT_DIR="$PROJECT_NAME"

mkdir -p "$OUT_DIR"

# 逐行读取：每行格式为 "<number>\t<json>"
while IFS=$'\t' read -r number json; do
  # 跳过空行
  [[ -z "${number:-}" || -z "${json:-}" ]] && continue

  title=$(jq -r '.title // ""' <<<"$json")
  author=$(jq -r '.user.login // ""' <<<"$json")
  state=$(jq -r '.state // ""' <<<"$json")
  created_at=$(jq -r '.created_at // ""' <<<"$json")
  updated_at=$(jq -r '.updated_at // ""' <<<"$json")
  url=$(jq -r '.html_url // ""' <<<"$json")
  body=$(jq -r '.body // ""' <<<"$json")

  # 简单转义标题中的双引号，避免打乱 YAML
  safe_title=${title//\"/\\\"}

  out_file="$OUT_DIR/$number.md"

  cat >"$out_file" <<EOF
---
title: "$safe_title"
number: $number
author: "$author"
state: "$state"
created_at: "$created_at"
updated_at: "$updated_at"
url: "$url"
---

# $title

$body
EOF

done < "$INPUT"

echo "Markdown 已生成到目录: $OUT_DIR"

