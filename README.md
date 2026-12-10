# 终端配置

PVE 试用版。以普通用户的 Zsh 为入口，用 chezmoi 管理 `~/.zshrc` 和 `~/.config/starship.toml`。`.chezmoiroot` 指向 `home/`，安装脚本和本说明留在仓库中。

## PVE 上试用

以 `layton` 登录后运行：

```sh
cd ~/dotfile-work
chezmoi source-path ~/.zshrc
chezmoi diff
chezmoi apply
zsh
```

这台机器的 chezmoi 源目录是 `~/dotfile-work`。配置已经相同时，`chezmoi diff` 没有输出。要看看它如何管理改动，可以编辑仓库中的 `home/dot_zshrc`，用 `chezmoi diff` 检查差异，再运行 `chezmoi apply`。新开一个 Zsh 会话可试用新配置。输入 `exit` 会回到原登录 shell。

## 在另一台 Linux 上部署

1. 将本分支检出到自己的目录，以普通用户运行 `sh scripts/install-zsh.sh --check` 查看当前工具。
2. 由管理员审阅并运行 `sh scripts/install-zsh.sh --install`。脚本通过系统包管理器安装 Zsh，在已配置的软件源中查找 fzf、zsh-autosuggestions 和 Starship。缺少可选包时会列出包名。只有普通账号权限时，可以请管理员安装缺少的包，已有 Zsh 的机器可直接试用配置。
3. 按 [chezmoi 安装说明](https://www.chezmoi.io/install/) 将程序装入自己的 `~/.local/bin`，确认该目录在 `PATH` 中。在仓库根目录用 `chezmoi --source "$PWD" diff` 查看差异，再用 `chezmoi --source "$PWD" apply`。已有配置的机器先检查差异。想省略 `--source` 时，在自己的 chezmoi 配置中将 `sourceDir` 设为工作副本的绝对路径。

安装入口支持 APT、DNF、pacman、zypper 和 apk。当前在 Ubuntu 26.04 LXC 上实测，其他发行版待验证。

## 按键和插件

| 操作 | 实现 |
|---|---|
| 插入模式连按 `jk`，按 `i` 继续输入 | Zsh 自带的 Vi 键位 |
| `Ctrl+E` 接受行尾建议，在行中跳到行尾 | zsh-autosuggestions。插件缺省时只跳到行尾 |
| `Ctrl+R` 搜历史 | fzf。没有 fzf 的按键脚本时使用 Zsh 内置反向搜索 |
| 显示当前目录、Git 分支与状态 | Starship。没有 Starship 时显示 Zsh 的目录提示符 |
| `g`、`l`、`la` | Git、长列表、包含隐藏项的长列表 |

原来的 Oh My Zsh 配置还启用了 git、git-auto-fetch、poetry、zsh-vi-mode 和 zsh-syntax-highlighting。这一版用 Zsh 自带的补全和 Vi 模式，保留实用别名。语法高亮可在试用时另行评估。
