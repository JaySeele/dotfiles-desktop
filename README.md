# dotfiles-desktop

Debian Wayland 桌面配置（niri + DMS + Clavis dock）

## 安装 / 重建软链

在仓库根目录执行（路径无关，仓库放哪都行）：

```bash
./install.sh
```

会创建这些软链：

| 目标 | 源 |
| --- | --- |
| `~/.config/niri` | `niri/` |
| `~/.config/dms` | `dms/`（整目录，DMS 直接读写仓库里的配置） |
| `~/.config/systemd/user/wayvnc.service.d/output.conf` | `systemd/user/wayvnc.service.d/output.conf` |

`aerospace` 是存档配置（AeroSpace 未安装），不参与链接。

> `dms/` 整目录软链后，DMS 的运行态文件（`settings.json`、`monitors.json`、`plugin_settings.json`、`plugins/`）都会落在仓库里。
> 备份类文件（`settings.json.bak-*`、`*.pre-*`、`.changelog-*`、`.firstlaunch`）已在 `.gitignore` 里忽略，不会产生提交噪音。

## 显示器约定

- DP-1（KTC H24T7）：原生 `2560x1440@184.998`，主屏
- eDP-1（内置）：`1920x1200@165.003`，供 `wayvnc -o eDP-1` 远程镜像
- output 段写在 `niri/config.kdl`，**不 include** `dms/outputs.kdl`，避免 DMS 用显示器 profile 覆盖分辨率
- wayvnc 固定输出 eDP-1：`systemd/user/wayvnc.service.d/output.conf` 里的 `WAYVNC_OUTPUT=eDP-1`

## 常用开关（DMS 设置文件）

| 键 | 值 | 作用 |
| --- | --- | --- |
| `osdMediaPlaybackEnabled` | `false` | 关闭播放/暂停/切歌时的媒体 OSD 弹层 |
| `displayProfileAutoSelect` | `false` | 不让 DMS 自动套用显示器 profile（避免分辨率被弹回 2560x1440） |

改完 `systemctl --user restart dms` 生效。

## 登录管理器：greetd + tuigreet

开机进 tuigreet，会话列表里选 **Niri**（默认高亮）或 **Text console (CLI)**。停在登录界面时不会启动 niri / DMS / wayvnc，是最省电的状态。

| 仓库文件 | 目标路径 |
| --- | --- |
| `greetd/config.toml` | `/etc/greetd/config.toml` |
| `greetd/config.direct-niri.toml` | `/etc/greetd/config.direct-niri.toml`（回滚用） |
| `wayland-sessions/z-cli.desktop` | `/usr/local/share/wayland-sessions/z-cli.desktop` |

安装（需要 root）：

```bash
sudo cp greetd/config.toml /etc/greetd/config.toml
sudo cp greetd/config.direct-niri.toml /etc/greetd/config.direct-niri.toml
sudo cp wayland-sessions/z-cli.desktop /usr/local/share/wayland-sessions/
sudo systemctl enable --now getty@tty2.service   # 兜底：Ctrl+Alt+F2 文字登录
```

要点：

- `--sessions /usr/local/share/wayland-sessions` 必须显式指定：niri 装在 `/usr/local`，而 tuigreet 默认只读 `/usr/share/wayland-sessions`。
- `z-cli.desktop` 用 `z-` 前缀，保证会话列表里 Niri 排第一、默认高亮（`--remember-session` 会记住上次选择）。
- greeter 跑在系统账号 `_greetd` 下：`/var/cache/tuigreet` 正好归它，`--remember*` 才能写入。
- 回滚到「无 greeter 直启 niri」：`sudo cp /etc/greetd/config.direct-niri.toml /etc/greetd/config.toml && sudo reboot`。

可选：在 `~/.config/zsh/.zshrc` 的 `# --- system ---` 区加恢复别名：

```bash
alias gdr='sudo cp /etc/greetd/config.direct-niri.toml /etc/greetd/config.toml && echo "✅ 已恢复直启 niri，10 秒后重启（Ctrl+C 取消）" && sleep 10 && sudo reboot'
```

## 撤销

```bash
rm ~/.config/niri ~/.config/dms
rm ~/.config/systemd/user/wayvnc.service.d/output.conf
```
