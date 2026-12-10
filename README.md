# Zsh 终端配置

在 Linux 上试用时，先用普通用户克隆这个分支，再进入工作目录。登录账户的默认 shell 可以继续用 Bash。

```sh
git clone --branch terminal-progress https://github.com/HATTER-LONG/dotfile.git dotfile-work
cd dotfile-work
```

## Linux 试用范围

Zsh 使用双行 Pure 风格。SSH 会话以 `⇄` 开头，本机直接从目录开始。进入 Git 仓库后显示分支和旧配置的状态图标，例如 📝 已修改、💼 已暂存（带数量）、🤔 未跟踪。🚀 表示分支与上游同步。第二行的 `❯` 平时是浅绿，上一条命令失败时变红。按 Esc 或连按 `jk` 进入 Vi 普通模式，箭头变成红色 `❮`，按 `i` 回到输入模式。右侧按北京时间（UTC+8）显示时钟，上一条命令运行满两秒时加上 🛵 和耗时。路径取末三级，过长时从左侧缩短，保留当前目录的末尾。常规窗口给路径最多 48 列，窄窗口给分支和状态额外留位，长分支名末尾显示 `…`。

用 `ze` 启动 Zellij，新会话的 shell 为 Zsh，布局和按键采用默认值。开发语言、构建工具和镜像按具体项目单独安装。当前终端安装入口只处理 Linux，Homebrew 留待 macOS 实机阶段。

## 安装

1. 在工作副本中运行 `sh scripts/install-zsh.sh --check`。管理员审阅后运行 `sh scripts/install-zsh.sh --install`。有 sudo 的账号可以用 sudo；PVE 上由 root 装系统包。脚本安装 Git、Zsh 和 Vim，其他工具按已启用的软件源安装。支持 APT、DNF、pacman、zypper、apk 的分支，已在 Ubuntu 26.04 LXC 验证 APT 安装计划，在 Alpine 3.25 x86-64 隔离环境完成 apk 安装。DNF、pacman、zypper 尚待实机验证。
2. 切回普通用户，在同一个工作副本中运行 `sh scripts/setup-user.sh`。已有 chezmoi、Starship 或 Zellij 时直接复用对应命令。脚本在 Linux x86-64 或 ARM64 上下载缺少的工具，校验 SHA-256 后装进 `~/.local/bin`。Zellij 使用默认设置。
3. 用 `chezmoi diff` 检查将要写入的文件，再运行 `chezmoi apply`。若当前 shell 还找不到命令，先运行 `export PATH="$HOME/.local/bin:$PATH"`。已有其他 chezmoi 源目录时使用 `chezmoi --source "$PWD" diff` 和 `chezmoi --source "$PWD" apply`。
4. 运行 `zsh -l`，试 `l`、`preview`、`v README.md`。同一套脚本可以重跑。软件安装和下载只发生在安装步骤。

## 改动怎样生效

| 改什么 | 工作副本里的文件 | 生效步骤 |
|---|---|---|
| 登录时的用户 PATH | `home/dot_zprofile` | `chezmoi diff` → `chezmoi apply` → 新开 `zsh -l` |
| 交互按键、别名、目录和补全颜色 | `home/dot_zshrc` | 预览并应用，再开 Zsh |
| Vim 键位、缩进、持久撤销 | `home/dot_vimrc` | 预览并应用，再开 Vim |
| 提示符 | `home/dot_config/starship.toml` | 预览并应用 |
| 工具包 | `scripts/install-zsh.sh` | 管理员重跑安装；普通用户部署对应配置，再执行 `--check` |

`chezmoi source-path ~/.zshrc` 可定位源文件。确认效果后在工作副本里提交。软件包本身用发行版包管理器升级；用户目录里由脚本下载的二进制只在缺失时安装。

## 当前保留的操作

- **列文件。** `ls`、`l`、`la` 调用 eza。vivid 提供 One Dark 目录色，Tab 补全沿用同一套颜色；可用 `ZSH_LS_THEME` 切换。交给管道时自动关闭图标和颜色。没有 eza 时回到系统 ls。
- **找文件和内容。** `fd` 找文件名，`rg` 找内容，`bat` 阅读文件，`preview` 用 fzf 选文件并在右侧预览。`Ctrl+R` 搜历史，`Ctrl+T` 选文件。Debian 系的 `fdfind`、`batcat` 可以直接用 `fd`、`bat` 调用。
- **移动和编辑。** `z`、`zi` 跳到去过的目录，`mkd` 建目录并进入。Zsh 用原生 Vi 模式，`jk` 回到普通模式，`Ctrl+E` 接受行尾建议或跳到行尾。语法高亮插件最后加载。
- **编辑器与会话。** `v` 优先打开已有的 nvim，否则打开 Vim。本版 Vim 配置由 `vim` 读取，保留 `jk`、`H/L`、`Ctrl+J/K`、保存、分屏导航、相对行号和持久撤销。`ze` 运行 Zellij。

## 字体

客户端文件位于 `font/`。其中 ZedMono Nerd Font Mono 和 Symbols Nerd Font 来自 [Nerd Fonts 3.5.1](https://github.com/ryanoasis/nerd-fonts/releases/tag/v3.5.1)，霞鹜文楷等宽来自 [1.530](https://github.com/lxgw/LxgwWenKai/releases/tag/v1.530)，Fantasque Sans Mono 沿用原来的大行高版本，来自 [1.8.0](https://github.com/belluzj/fantasque-sans/releases/tag/v1.8.0)。授权文本在 `font/licenses/`。

SSH 图标由客户端绘制。在本机安装工作副本中的 `font/ZedMonoNerdFontMono-Regular.ttf`，然后在 SSH 客户端的字体设置中选择 ZedMono Nerd Font Mono。

旧版六个配置文件的其余选项见[旧配置待选](docs/旧配置待选.md)。
