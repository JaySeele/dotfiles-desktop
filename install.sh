#!/bin/sh
# desktop 组：niri 需要软链；aerospace 仅存档（AeroSpace 未安装，配置固定读 ~/.aerospace.toml）
set -eu
repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
link="$HOME/.config/niri"
if [ -L "$link" ]; then
  printf 'ok    %s -> %s\n' "$link" "$(readlink "$link")"
elif [ -e "$link" ]; then
  printf 'skip  %s 已存在且不是软链\n' "$link"
else
  ln -s "$repo_dir/niri" "$link"
  printf 'link  %s -> %s\n' "$link" "$repo_dir/niri"
fi
printf 'note  aerospace 未安装，配置仅作存档：%s/aerospace\n' "$repo_dir"

# DMS 配置目录（整目录软链；*.bak / *.pre-* 已在 .gitignore）
dms_link="$HOME/.config/dms"
if [ -L "$dms_link" ]; then
  printf 'ok    %s -> %s\n' "$dms_link" "$(readlink "$dms_link")"
elif [ -e "$dms_link" ]; then
  printf 'skip  %s 已存在且不是软链（先迁移再重跑）\n' "$dms_link"
else
  ln -s "$repo_dir/dms" "$dms_link"
  printf 'link  %s -> %s\n' "$dms_link" "$repo_dir/dms"
fi

# systemd 用户单元 drop-in（wayvnc 固定输出 eDP-1）
dropin_dir="$HOME/.config/systemd/user/wayvnc.service.d"
dropin_src="$repo_dir/systemd/user/wayvnc.service.d/output.conf"
dropin_dst="$dropin_dir/output.conf"
mkdir -p "$dropin_dir"
if [ -L "$dropin_dst" ]; then
  printf 'ok    %s -> %s\n' "$dropin_dst" "$(readlink "$dropin_dst")"
elif [ -e "$dropin_dst" ]; then
  printf 'skip  %s 已存在且不是软链\n' "$dropin_dst"
else
  ln -s "$dropin_src" "$dropin_dst"
  printf 'link  %s -> %s\n' "$dropin_dst" "$dropin_src"
fi

