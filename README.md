# Zsh 终端配置

PVE 上以 `layton` 登录，进入 `~/dotfile-work` 后运行 `zsh`。输入 `l` 看彩色长列表和 Git 状态，`la` 也会列出隐藏项。按 Tab 时，补全菜单沿用目录配色。图标使用 SSH 客户端的字体，支持 Nerd Font 的字体能显示全部图标。

## 首次安装

1. **准备工作副本。** PVE 上使用 `~/dotfile-work` 的 `terminal-progress` 分支，`~/dotfile` 留作旧版对照。其他机器需要先取得包含该分支的工作副本。
2. **安装系统包。** 在工作副本里先以普通账号运行 `sh scripts/install-zsh.sh --check`。有 sudo 权限时，经审阅后运行 `sudo sh scripts/install-zsh.sh --install`。这台 PVE 上的 layton 没有 sudo，由 root 安装软件。脚本要求 Zsh，把当前软件源里能找到的配套包一起安装，并逐项列出缺包。登录和启动 Zsh 时都不会触发安装。
3. **部署个人配置。** 以普通用户按 [chezmoi 安装说明](https://www.chezmoi.io/install/) 安装 chezmoi。在仓库根目录先运行 `chezmoi --source "$PWD" diff`，检查差异后执行 `chezmoi --source "$PWD" apply`。PVE 已把 `sourceDir` 设成 `/home/layton/dotfile-work`，日常可省略 `--source`。仓库里的 `.chezmoiroot` 指向 `home/`。
4. **试用。** 新开一个 `zsh`。这台 PVE 的登录 shell 是 Bash，输入 `exit` 可返回。Linux 安装脚本适配 APT、DNF、pacman、zypper 和 apk，目前在 Ubuntu 26.04 LXC 上实测。

## 更新配置和工具

| 想改什么 | 改哪个文件 | 怎么生效 |
|---|---|---|
| 别名、按键、目录颜色、工具初始化 | `home/dot_zshrc` | 普通用户执行 `chezmoi diff`、`chezmoi apply`，再开一个 Zsh |
| 提示符的路径、Git 分支和状态 | `home/dot_config/starship.toml` | 同样用 chezmoi 应用 |
| 新增一个要安装的软件 | `scripts/install-zsh.sh` 的安装清单和 `--check` 检查项 | 管理员重跑 `--install`，普通用户应用对应配置，再跑 `--check` |

在 PVE 上跑 `chezmoi source-path ~/.zshrc` 能找到配置源文件。改源文件、预览、应用，确认效果后在 `~/dotfile-work` 提交修改。已有终端要立即加载新配置，可在 Zsh 提示符下运行 `exec zsh`。发行版软件包的版本升级由系统包管理器处理。

## 常用操作

| 操作 | 工具和效果 |
|---|---|
| `ls`、`l`、`la` | eza 排目录优先，按文件类型着色。长列表显示表头和 Git 状态。通过管道输出时自动关闭颜色和图标。缺少 eza 时使用系统 ls。 |
| 目录和补全着色 | vivid 生成 One Dark 的 `LS_COLORS`，列表和 Zsh 补全共用。缺少 vivid 时使用已有环境或系统配色。 |
| `cd ~/dotfile-work`，去过之后输入 `z dotfile-work` | zoxide 记录访问过的目录，`zi` 可交互选择 |
| `bat README.md`、`preview` | bat 给文件内容着色；preview 用 fzf 选文件，右侧由 bat 预览。普通 `cat` 可用于原样输出。 |
| `fd zsh`、`rg -n chezmoi README.md` | fd 按文件名找，ripgrep 按内容找。在 Debian 系辨认 `fdfind` 和 `batcat`。 |
| `Ctrl+R`、`Ctrl+T` | fzf 搜历史、选文件。可用时由 fd 提供文件列表；没有 fzf 的按键脚本时，历史搜索回到 Zsh 内置功能。 |
| `jk`、`Ctrl+E` | Zsh 原生 Vi 模式和 zsh-autosuggestions。插入模式下用 `jk` 回到普通模式；`Ctrl+E` 接受行尾建议，在行中跳到行尾。 |
| 输入命令时着色 | zsh-syntax-highlighting 区分有效命令、未知命令等，最后加载。 |
| 提示符、`g` | Starship 显示目录和 Git 状态，`g` 是 Git 的别名 |

Oh My Zsh、独立 Vi 模式插件、后台 git-auto-fetch 和 Poetry 插件均未启用。
