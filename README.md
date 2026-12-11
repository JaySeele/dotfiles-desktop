# dotfiles-desktop

两台机器的桌面配置：macOS 用 AeroSpace（仅存档，未安装），Debian 用 niri + DMS + Clavis Shell。

## 目录结构

```
MacConfig/            macOS 专属
└── aerospace/        AeroSpace 配置（仅存档；未安装，AeroSpace 固定读 ~/.aerospace.toml）
DebianConfig/         Debian 专属：这台机的全部桌面配置与源码
├── niri/             niri 配置（含 dms/ 片段）
├── dms/              DankMaterialShell 配置（整目录软链，含 clavisDock 插件）
├── systemd/          用户单元 drop-in（wayvnc 输出 eDP-1）
├── greetd/           tuigreet 登录配置 + 直启 niri 的回滚版
├── wayland-sessions/ 会话列表里的 "Text console (CLI)"
├── clavis/           Clavis Shell 源码（Quickshell/QML/Qt6）
├── key-cli/          key 命令源码（clavis 的系统后端）
├── m3shapes/         M3Shapes QML 插件源码（clavis 的图形依赖）
└── bin/clavis-shell  启动器（install.sh 链到 ~/.local/bin）
clash/                两台共用（mihomo 配置）
install.sh            按 uname 分派（路径无关，仓库放哪都行）
```

## 安装 / 重建软链

在仓库根目录执行：

```bash
./install.sh
```

脚本用 `uname -s` 分派：

- **macOS（Darwin）**：只打印提示，**不建任何链接**。AeroSpace 未安装；以后要装，把 `MacConfig/aerospace/aerospace.toml` 复制到 `~/.aerospace.toml`。
- **Linux（Debian）**：建下面这些链。

| 目标 | 源 |
| --- | --- |
| `~/.config/niri` | `DebianConfig/niri/` |
| `~/.config/dms` | `DebianConfig/dms/`（整目录，DMS 直接读写仓库里的配置） |
| `~/.config/systemd/user/wayvnc.service.d/output.conf` | `DebianConfig/systemd/user/wayvnc.service.d/output.conf` |
| `~/.config/quickshell/clavis` | `DebianConfig/clavis/`（Quickshell 开发入口） |
| `~/.local/bin/clavis-shell` | `DebianConfig/bin/clavis-shell` |
| `~/.local/bin/key` | `DebianConfig/key-cli/.venv/bin/key` |
| `~/.local/bin/key-sysmon` | `DebianConfig/key-cli/native/build/bin/key-sysmon` |

> `dms/` 整目录软链后，DMS 的运行态文件（`settings.json`、`monitors.json`、`plugin_settings.json`、`plugins/`）都会落在仓库里。
> 备份类文件（`settings.json.bak-*`、`*.pre-*`、`.changelog-*`、`.firstlaunch`）和 niri 的 `config.kdl.backup*` 已在 `.gitignore` 里忽略。

## macOS（AeroSpace）

- `MacConfig/aerospace/aerospace.toml` 是存档配置；AeroSpace 未安装，不建链。
- 安装 AeroSpace 后：`cp MacConfig/aerospace/aerospace.toml ~/.aerospace.toml`（AeroSpace 固定读这个路径）。
- macOS 上不要创建 `~/.config/{niri,dms}` 等 Debian 链接；`install.sh` 的 Darwin 分支不会创建。
- 从旧版仓库升级过来时，`~/.config/niri` 可能还指向已搬走的 `desktop/niri`，直接 `rm ~/.config/niri` 删掉这条悬空链。


## Clavis 三件套

三个目录是上游源码快照（`clavis` 版本 `2026.9.12`），只入库源码：`build/`、`.venv/` 由各自目录里的 `.gitignore` 排除。

### 1. m3shapes —— 先装到系统

clavis 有 20 多个 QML 文件 `import M3Shapes`，用的是系统安装的模块（不 vendored 进 clavis）：

```bash
cmake -S DebianConfig/m3shapes -B DebianConfig/m3shapes/build -G Ninja
cmake --build DebianConfig/m3shapes/build
sudo cmake --install DebianConfig/m3shapes/build   # → /usr/local/lib/qt6/qml/M3Shapes
```

### 2. key-cli —— `key` 命令

```bash
cd DebianConfig/key-cli
python3 -m venv .venv
.venv/bin/python -m pip install -e '.[dev]'
cmake -S native -B native/build -G Ninja && cmake --build native/build
```

普通 Python 改动无需重装；改了依赖/入口元数据才要重新 `pip install -e`。原生采样器改动要重跑 `cmake --build native/build`。

### 3. clavis —— 桌面外壳

```bash
cmake -S DebianConfig/clavis -B DebianConfig/clavis/build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build DebianConfig/clavis/build
```

之后由 `clavis-shell` 启动（它自己解析仓库位置，仓库整体搬家不用改脚本）：`QML_IMPORT_PATH` 指向 `build/qml`、`~/.local/share/clavis-stubs`、`/usr/local/lib/qt6/qml`。niri 的 `spawn-at-startup` 调的就是这个启动器。

Debian 移植要点（与上游的差异都在工作树里）：

- `AppShell.qml` 是精简入口（Bar + Dock + Keystone + 侧栏/设置宿主），完整版保留为 `AppShell.full.qml`
- 原生模块不编 Cava / WeatherMap（Debian 缺 libcava 等），`Clavis.Cava` 用 `~/.local/share/clavis-stubs` 里的纯 QML stub 顶替
- 天气点击跳 dashboard、`~/.config/niri` 允许是 dotfiles 软链

> `clavis` 原来带一份自己的 git 历史（7 个 commit，`debian-niri` 分支）。纳入本仓后源码由本仓跟踪，原历史备份在
> `~/.local/share/backups/clavis-git-history-20261211.git`，需要时用 `git --git-dir=<该路径> log` 查看。

## 显示器约定

- DP-1（KTC H24T7）：原生 `2560x1440@184.998`，主屏
- eDP-1（内置）：`1920x1200@165.003`，供 `wayvnc -o eDP-1` 远程镜像
- output 段写在 `DebianConfig/niri/config.kdl`，**不 include** `dms/outputs.kdl`，避免 DMS 用显示器 profile 覆盖分辨率
- wayvnc 固定输出 eDP-1：`DebianConfig/systemd/user/wayvnc.service.d/output.conf` 里的 `WAYVNC_OUTPUT=eDP-1`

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
| `DebianConfig/greetd/config.toml` | `/etc/greetd/config.toml` |
| `DebianConfig/greetd/config.direct-niri.toml` | `/etc/greetd/config.direct-niri.toml`（回滚用） |
| `DebianConfig/wayland-sessions/z-cli.desktop` | `/usr/local/share/wayland-sessions/z-cli.desktop` |

安装（需要 root）：

```bash
sudo cp DebianConfig/greetd/config.toml /etc/greetd/config.toml
sudo cp DebianConfig/greetd/config.direct-niri.toml /etc/greetd/config.direct-niri.toml
sudo cp DebianConfig/wayland-sessions/z-cli.desktop /usr/local/share/wayland-sessions/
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
rm ~/.config/quickshell/clavis ~/.local/bin/clavis-shell
rm ~/.local/bin/key ~/.local/bin/key-sysmon
```
