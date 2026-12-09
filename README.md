# dotfiles-desktop

Debian Wayland 桌面配置（niri + DMS + Clavis dock）

## 安装 / 重建软链

在仓库根目录执行（路径无关，仓库放哪都行）：

```bash
./install.sh
```

会创建这些软链：

- `~/.config/niri` → `niri/`
- `~/.config/systemd/user/wayvnc.service.d/output.conf` → `systemd/user/wayvnc.service.d/output.conf`
  （wayvnc 固定镜像 eDP-1；改完执行 `systemctl --user daemon-reload && systemctl --user restart wayvnc`）

`aerospace` 是存档配置（AeroSpace 未安装），不参与链接。

## DMS 设置覆盖

`~/.config/dms/settings.json` 是 DMS 运行态文件，不做软链。仓库只保存需要覆盖的键：

```bash
./dms/apply-settings.sh      # 备份原文件后 jq 合并 dms/settings.overrides.json
systemctl --user restart dms # 让 DMS 重新读取
```

当前覆盖：

| 键 | 值 | 作用 |
| --- | --- | --- |
| `osdMediaPlaybackEnabled` | `false` | 关闭播放/暂停/切歌时的媒体 OSD 弹层 |
| `displayProfileAutoSelect` | `false` | 不让 DMS 自动套用显示器 profile（避免把分辨率弹回 2560x1440） |

## 显示器约定

- DP-1（KTC H24T7）：原生 `2560x1440@184.998`，主屏
- eDP-1（内置）：`1920x1200@165.003`，供 `wayvnc -o eDP-1` 远程镜像
- 两者的 output 段写在 `niri/config.kdl`，**不 include** `dms/outputs.kdl`，避免 DMS 用 profile 覆盖

## 撤销

```bash
rm ~/.config/niri
rm ~/.config/systemd/user/wayvnc.service.d/output.conf
```
