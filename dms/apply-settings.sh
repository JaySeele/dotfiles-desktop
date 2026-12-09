#!/bin/sh
# 把 dms/settings.overrides.json 合并进 ~/.config/dms/settings.json
# （DMS 的设置文件是运行态，不做软链，避免 DMS 写回仓库产生噪音）
set -eu
repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
target="$HOME/.config/dms/settings.json"
src="$repo_dir/dms/settings.overrides.json"

[ -f "$target" ] || { printf 'skip  %s 不存在（先启动一次 DMS）\n' "$target"; exit 1; }
backup="$target.bak-$(date +%Y%m%d-%H%M%S)"
cp "$target" "$backup"

tmp=$(mktemp)
jq -s '.[0] * .[1]' "$target" "$src" > "$tmp"
mv "$tmp" "$target"
printf 'ok    merged %s into %s\n' "$src" "$target"
printf 'note  备份: %s\n' "$backup"
