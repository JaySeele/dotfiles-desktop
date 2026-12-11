#!/bin/sh
# desktop 组：niri 需要软链；aerospace 仅存档（AeroSpace 未安装，配置固定读 ~/.aerospace.toml）
# Debian 专属的 niri / DMS / systemd / greetd / wayland-sessions / Clavis 三件套都在 DebianConfig/ 下。
set -eu
repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cfg_dir="$repo_dir/DebianConfig"

# 建一个软链：$1 目标路径，$2 源路径
link_to() {
  target=$1
  source=$2
  if [ -L "$target" ]; then
    printf 'ok    %s -> %s\n' "$target" "$(readlink "$target")"
  elif [ -e "$target" ]; then
    printf 'skip  %s 已存在且不是软链\n' "$target"
  else
    mkdir -p "$(dirname -- "$target")"
    ln -s "$source" "$target"
    printf 'link  %s -> %s\n' "$target" "$source"
  fi
}

# niri 配置目录
link_to "$HOME/.config/niri" "$cfg_dir/niri"

# DMS 配置目录（整目录软链；*.bak / *.pre-* 已在 .gitignore）
link_to "$HOME/.config/dms" "$cfg_dir/dms"

# systemd 用户单元 drop-in（wayvnc 固定输出 eDP-1）
link_to "$HOME/.config/systemd/user/wayvnc.service.d/output.conf" \
  "$cfg_dir/systemd/user/wayvnc.service.d/output.conf"

# Clavis 三件套：Quickshell 开发入口、启动器、key / key-sysmon
# （目标不存在时也照样建链，先跑一遍 key-cli 的 venv / native 构建即可）
link_to "$HOME/.config/quickshell/clavis" "$cfg_dir/clavis"
link_to "$HOME/.local/bin/clavis-shell" "$cfg_dir/bin/clavis-shell"
link_to "$HOME/.local/bin/key" "$cfg_dir/key-cli/.venv/bin/key"
link_to "$HOME/.local/bin/key-sysmon" "$cfg_dir/key-cli/native/build/bin/key-sysmon"

printf 'note  aerospace 未安装，配置仅作存档：%s/aerospace\n' "$repo_dir"
printf 'note  M3Shapes 是 clavis 的图形依赖，需先装到系统：%s\n' \
  "cmake -S $cfg_dir/m3shapes -B $cfg_dir/m3shapes/build -G Ninja && sudo cmake --install $cfg_dir/m3shapes/build"
