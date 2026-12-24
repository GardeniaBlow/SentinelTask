<p align="center">
  <img src="docs/logo.png" width="96" alt="SentinelTask logo">
</p>

<h1 align="center">SentinelTask 简体中文版</h1>

<p align="center">
  <b>TinyTask 的现代、可靠继任者（非官方汉化分支）。</b><br>
  录制一次鼠标和键盘操作，即可精确回放——想回放多少次都可以。
</p>

<p align="center">
  <img src="docs/screenshots/recorder.png" width="780" alt="SentinelTask 录制页面">
</p>

> **简体中文汉化版说明**：本仓库是 [DestroyersTaken/SentinelTask](https://github.com/DestroyersTaken/SentinelTask) 的**第三方非官方汉化分支**，由 [GardeniaBlow](https://github.com/GardeniaBlow) 维护，与原项目作者无关，也未获其认可或背书。使用前请阅读 **[免责声明（DISCLAIMER.md）](DISCLAIMER.md)** 及下方「[免责声明摘要](#免责声明摘要)」。
>
> 原版英文说明见上游仓库：[DestroyersTaken/SentinelTask](https://github.com/DestroyersTaken/SentinelTask#readme)。

## 汉化版有什么不同

- **界面中英切换**：在 *设置 → 外观 → 语言* 中可选择「跟随系统 / English / 简体中文」，默认跟随 Windows 显示语言（中文系统自动显示中文）。命令行输出与安装器同样支持中文。
- **完整汉化**：界面、提示气泡、弹窗、右键悬停提示、命令行帮助与错误信息、安装器界面与安装包说明均已汉化；英文原文仍保留为切换选项。
- **免责声明**：应用内「关于」页、安装器、README 与本说明文件均附带免责声明（见 [DISCLAIMER.md](DISCLAIMER.md)）。
- **更新源**：自动更新指向本分支的 [Releases](https://github.com/GardeniaBlow/SentinelTask/releases)，不会把汉化版覆盖回英文原版。
- 版本号自 `1.2.0` 起为汉化分支版本；上游原有功能、文件格式（`.stmacro` / TinyTask `.rec`）与快捷键默认值完全保留，兼容原版宏文件。

## 免责声明摘要

- 本软件是**非官方汉化分支**，与原作者无关；原项目版权归 `SentinelTask contributors` 所有，本项目与原项目均以 **MIT 许可证**发布。
- 本软件按「**现状**」提供，**不附带任何担保**；作者与贡献者对数据丢失、账号封禁、设备或软件故障、利润损失等概不负责。
- 请仅用于**你自己设备上的合法重复操作自动化**；**禁止**用于网络游戏作弊、绕过反作弊或安全机制、违反服务条款或法律法规、侵害他人权益的用途。使用自动化工具可能违反部分游戏或服务的条款，后果由使用者自负。
- 本软件会录制键鼠输入，可能被杀毒软件误报；请只运行来自[本仓库 Releases](https://github.com/GardeniaBlow/SentinelTask/releases) 的副本或自行构建。
- 完整条款（中英双语）见 **[DISCLAIMER.md](DISCLAIMER.md)**。

## 为什么比 TinyTask 更好

SentinelTask 保留了 TinyTask 受人喜欢的地方——一键录制、一键播放、单个便携 `.exe`——同时修复了让它在长时间运行和游戏中不可靠的问题。每个设计决策都来自对 TinyTask 已知问题及背后 Windows API 的研究，完整说明见 [`docs/RESEARCH.md`](docs/RESEARCH.md)。

| TinyTask 的问题 | SentinelTask 的做法 |
|---|---|
| 在 125% / 150% 缩放或副屏上点击位置错位 | 逐显示器 DPI 感知；坐标按物理像素保存并记录屏幕布局；多显示器和负坐标都能精确处理 |
| 在很多游戏里不生效 | 按键以**硬件扫描码**发送（DirectInput / Raw Input 游戏读取的形式）；**相对鼠标模式**回放原始位移以转动 3D 视角——录制时检测到光标锁定会自动切换 |
| 按键或鼠标键卡住不放 | 所有被按住的输入都会被跟踪，并在**停止、暂停、出错、崩溃和退出**时松开；录制内容会规范化，确保每次按下都有抬起 |
| 长时间循环漂移、变慢 | 每个事件都有绝对截止时间（不累积误差）和高精度可等待计时器；电脑卡顿时会重新对齐时间，而不是瞬间补发一堆点击 |
| 快捷键或点「停止」的点击被录进宏里 | 停止组合键会被精确剔除；对 SentinelTask 自身的点击永远不会被录制；回放的输入也不会被再次录制 |
| 目标程序以管理员身份运行就没反应 | 检测到提权的目标窗口时，会提示**以管理员身份重启** |
| 通宵运行时电脑睡眠或熄屏 | 播放期间保持电脑和屏幕唤醒 |
| Alt+Tab 后宏点到了别的窗口 | 可选的**焦点守护**：目标程序不在前台时自动暂停，回到前台后继续播放，并重新按下之前按住的键 |
| 快捷键固定，容易和其他软件冲突 | 所有快捷键都可以改键（F8 这类单键也行），并检测冲突 |
| 不能编辑录制内容 | 完整的**编辑器**：时间轴、逐个事件的延迟与坐标、裁剪空闲时间、限制长暂停、删除移动、按新屏幕重新缩放、撤销/重做 |
| 纯键盘宏执行时鼠标跳到角落 | 只有宏中包含鼠标事件时才会移动鼠标 |
| 电脑繁忙时录制悄悄中断 | 钩子回调瞬时返回（Windows 会无提示地移除慢钩子），并且每次会话都会重新安装钩子 |

## 功能特性

- **录制与播放**：全局快捷键（默认同 TinyTask：`Ctrl+Alt+Shift+R` / `Ctrl+Alt+Shift+P`）
- **暂停/继续**（`F9`）以及随时可用的**紧急停止**（`Pause` 键）
- **速度** 0.1×–100×；**重复**：单次、N 次、无限循环或*按时长*；循环间等待；「本轮结束后停止」
- **宏库**：录制内容自动保存，不会丢失
- **编辑器**：时间轴、事件表格、多选、撤销/重做以及清理工具
- **连点器**：任意鼠标按键或键盘按键、单击/双击、固定在某个位置或跟随光标、按次数或按时长（`F6`）
- **点击穿透的状态悬浮窗**，不会抢走焦点和点击
- **紧凑模式**：TinyTask 风格的迷你置顶工具栏

  <img src="docs/screenshots/compact.png" width="460" alt="紧凑模式">
- **导入 TinyTask `.rec` 文件**
- **导出独立 `.exe` 播放器**（相当于 TinyTask 的「Compile EXE」）
- **命令行**：适合脚本和 Windows 任务计划程序
- **自动更新**：安装版在关闭时后台自动更新；便携版会在替换 `SentinelTask.exe` 前询问（更新来自本分支 Releases）
- **便携模式**、深色/浅色主题、界面缩放
- 可选的安全停止：碰到鼠标或按下按键时自动停止播放
- 可读的、带版本号的 JSON 宏文件（`.stmacro`）

<p>
  <img src="docs/screenshots/editor.png" width="49%" alt="编辑器">
  <img src="docs/screenshots/library.png" width="49%" alt="宏库">
  <img src="docs/screenshots/autoclicker.png" width="49%" alt="连点器">
  <img src="docs/screenshots/settings.png" width="49%" alt="设置">
</p>

## 快速开始

1. 到 [Releases](https://github.com/GardeniaBlow/SentinelTask/releases) 下载最新版（或最新的成功 **CI** 运行中的构建产物）：
   - **`SentinelTask-<版本>-setup.exe`** —— 安装版。按当前用户安装，无需管理员权限；会创建开始菜单/桌面快捷方式，并支持双击打开 `.stmacro` 文件。可在 *设置 → 应用* 中卸载；你的宏会保留。
   - **`SentinelTask-<版本>-portable.zip`** —— 便携版。解压到任意位置运行 `SentinelTask.exe` 即可，设置和宏都保存在同一文件夹（删除 `portable.txt` 则改为保存在用户目录）。
2. 点击**录制**（或按 `Ctrl+Alt+Shift+R`），做你想自动化的操作，再按一次停止。录制会自动保存到宏库。
3. 点击**播放**（或按 `Ctrl+Alt+Shift+P`）。在「录制」页面选择速度和重复方式。任何时候按 `Pause` 都能停止一切。

**小贴士**

- **3D 游戏**：如果回放时视角不转，请选择 *鼠标 → 相对位移（3D 游戏）*。录制中检测到光标锁定时，SentinelTask 会自动切换。
- 只有当你要自动化的目标程序以管理员身份运行时，才需要**以管理员身份运行** SentinelTask——出现这种情况时程序会提示你。
- **换了屏幕？** 打开 *适配当前屏幕*，或使用编辑器的 *重新缩放* 工具。
- **便携模式**：在 `SentinelTask.exe` 旁放一个名为 `portable` 或 `portable.txt` 的空文件，设置和宏就会保存在旁边（例如放在 U 盘里）。
- **切换语言**：*设置 → 外观 → 语言*，可选「跟随系统 / English / 简体中文」；也可用环境变量 `SENTINEL_LANG=zh` 或 `SENTINEL_LANG=en` 临时强制指定。

## 更新

SentinelTask 会在启动时以及每隔几小时检查[本仓库的最新发布版](https://github.com/GardeniaBlow/SentinelTask/releases/latest)（可在 *设置 → 更新* 中关闭）。

- **安装版**：新安装包会在后台下载，关闭 SentinelTask 时静默安装；也可以点 *立即重启* 立刻更新。正在运行的宏不会被打断，快捷方式、文件关联、设置和宏都会保留。
- **便携版**：会先询问你：*替换并重启*、*暂不* 或 *跳过此版本*。新的 `SentinelTask.exe` 会替换同一文件夹里的旧版本，旁边的设置和宏不受影响。

每次下载在替换任何文件之前，都会与 GitHub 发布文件公布的 SHA-256 校验值进行比对。发布包需要包含 `…-portable.zip` 和 `…-setup.exe`（或 `…-installer.zip`），命名与 `packaging/make-dist.sh` 构建的一致，并且标签版本号要高于当前版本（例如 `1.2.0` 或 `v1.2.0`）。

## 命令行

```text
SentinelTask.exe                      打开程序
SentinelTask.exe <文件>               打开 .stmacro 或 TinyTask .rec 文件
SentinelTask.exe play <文件> [选项]   不显示窗口直接播放宏
SentinelTask.exe record <out.stmacro> [--seconds <n>]
                                      不显示窗口直接录制；可用录制快捷键、
                                      紧急停止或 Ctrl+C 停止
SentinelTask.exe info <文件>          显示宏的详细信息
SentinelTask.exe convert <in.rec> <out.stmacro>
                                      转换 TinyTask 录制文件
SentinelTask.exe update [--check | --download-only]
                                      更新到最新发布版
```

运行 `SentinelTask.exe --help` 可查看完整的中文/英文帮助（跟随设置的语言）。无界面播放同样响应紧急停止快捷键和 `Ctrl+C`，退出前总会松开按住的键。

## 从源码构建

需要 [Rust](https://rustup.rs) 1.85 或更高版本。

```bash
cargo build --release
```

可执行文件位于 `target/release/SentinelTask.exe`。要同时构建便携 zip 和安装包到 `dist/`（需要 `zip` 和 `nsis`）：

```bash
packaging/make-dist.sh                      # 使用 MinGW 交叉编译
packaging/make-dist.sh path/to/SentinelTask.exe
```

运行测试：

```bash
cargo test --workspace
```

在 Linux 上用 MinGW 交叉编译也可以（`rustup target add x86_64-pc-windows-gnu`、`apt install mingw-w64`，再执行 `cargo build --release --target x86_64-pc-windows-gnu`）。在非 Windows 系统上，程序会以桩后端构建，界面可以显示，但不会录制或播放任何内容——便于开发调试。

### 汉化维护说明

- 所有中文文案集中在 [`locales/zh-CN.json`](locales/zh-CN.json)，键为源码中的英文原文，值为对应中文。
- 修改文案后运行 `python tools/gen_i18n.py`，会重新生成 `crates/sentinel-core/src/i18n_tr.rs`（`tr!` 宏的翻译表）并校验格式化占位符是否一致。
- 代码中的 `tr!("English")` / `tr!("带 {}", 参数)` 在英文界面下原样返回英文，中文界面下返回译文；未翻译的字符串自动回退英文。

### 测试

每次推送都会在 GitHub 的真实 Windows 机器上运行：

- **单元测试**（调度器、坐标、文件格式、录制清理、编辑）以及**压力/模糊测试**：数百个随机录制、编辑与播放设置，数千个损坏文件，以及一小时的 1000 Hz 录制（360 万个事件）。
- **真实输入端到端测试**：发送真实的键盘和鼠标输入，验证快捷键只触发一次、改键、Esc 取消、扫描码录制、不录制自身输入、像素级定位，以及回放结束后不残留按住的键。
- **GUI 自测**：驱动真实应用执行 15 个场景（最小化时响应快捷键、紧急停止、暂停/继续、循环精度、改键、连点器、紧凑模式、文件存取/重命名/导入/导出、设置等），任一失败即判定构建失败。你也可以自己运行：`SENTINEL_SELFTEST=result.txt SentinelTask.exe`。

### 项目结构

| 路径 | 内容 |
|---|---|
| `crates/sentinel-core` | 平台无关的核心引擎：宏模型、`.stmacro` 格式、TinyTask `.rec` 导入、无漂移调度器、录制清理、编辑、设置、以及 i18n（`i18n.rs` / 生成的 `i18n_tr.rs`）。均有单元测试。 |
| `crates/sentineltask/src/platform/windows.rs` | 底层钩子、Raw Input、`SendInput`、高精度计时器、热键、提权检测、保持唤醒 |
| `crates/sentineltask/src/engine` | 播放、录制与连点器线程 |
| `crates/sentineltask/src/ui` | egui 界面（含中文字体回退加载与语言切换） |
| `locales/zh-CN.json` | 简体中文文案表（键为英文原文） |
| `tools/gen_i18n.py` | 由文案表生成 `tr!` 宏翻译表并校验占位符 |
| `docs/RESEARCH.md` | 每个设计决策背后的研究（英文，保留原版） |

## 杀毒软件误报

任何能够录制并回放按键的程序都可能被启发式杀毒引擎当成键盘记录器，而未签名的可执行文件更容易被怀疑——TinyTask 也有同样的问题。SentinelTask 是开源的，发布版本由 GitHub Actions 从本仓库构建，你可以核对源码或自行构建。导出的独立播放器就是附带 JSON 宏数据的 `SentinelTask.exe`。

## 负责任地使用

SentinelTask 自动化的是**你自己的**鼠标和键盘。许多网络游戏的服务条款禁止使用自动化工具——使用前请先确认相关规定。SentinelTask 有意不包含任何反作弊规避功能。

## 致谢与许可证

- 原项目：[DestroyersTaken/SentinelTask](https://github.com/DestroyersTaken/SentinelTask)，版权归 `SentinelTask contributors` 所有。
- 本分支：简体中文汉化与免责声明，由 [GardeniaBlow](https://github.com/GardeniaBlow) 维护。
- 许可证：[MIT](LICENSE)（保留原始版权声明）。
- 使用前请阅读：[DISCLAIMER.md](DISCLAIMER.md)（完整中英文免责声明）。
