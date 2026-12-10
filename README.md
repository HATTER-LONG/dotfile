# Linux 终端配置

Zsh 用来输入命令，Starship 显示目录、Git 状态和命令耗时，chezmoi 管理配置文件。

## 安装

用平时登录的账号下载配置：

```sh
git clone --branch terminal-progress https://github.com/HATTER-LONG/dotfile.git dotfile-work
cd dotfile-work
```

有 sudo 权限时，运行 `sudo sh scripts/install-zsh.sh --install` 安装系统包。没有 sudo 权限，就请管理员在仓库目录运行 `sh scripts/install-zsh.sh --install`。

回到自己的账号。`setup-user.sh` 准备用户工具和 chezmoi，`diff` 预览，`apply` 将配置写进家目录。

```sh
sh scripts/setup-user.sh
export PATH="$HOME/.local/bin:$PATH"
chezmoi --source "$PWD" diff
chezmoi --source "$PWD" apply
zsh -l
```

## 平时怎么用

- **看提示符**　SSH 登录时，路径前有 `⇄`。进入 Git 仓库会显示分支，📝 表示有修改，💼 表示已暂存，🤔 表示有新文件未跟踪。命令运行满两秒后，输入箭头前显示这条命令的耗时。
- **编辑命令**　输入时是绿色 `❯` 和竖线光标。按 `Esc` 或连按 `jk` 进入 Vi 普通模式，箭头变成红色 `❮`，光标变成方块。按 `i` 继续输入，退出 Vim 回到命令行也会恢复竖线。红色 `❯` 表示上一条命令失败。
- **补全路径**　在家目录输入 `cd work`，按 Tab 可补成 `cd dotfile-work/`。优先匹配开头，再匹配名称中连续的文字。多个候选用方向键选。
- **找文件和命令**　`l` 看文件详情，`la` 也显示隐藏文件。`bat 文件` 查看内容，脚本里也能用。`preview` 搜索并预览文件，`Ctrl+R` 搜命令历史，`z 目录名` 跳到去过的目录。
- **复制**　在 Vim 里用 `yy` 复制整行，选中文字按 `y` 或 `Y`。通过 SSH 时，文字会复制到当前电脑，客户端终端需支持并允许 OSC 52 写入。贴回远端用终端的粘贴快捷键。命令输出也可以用 `命令 | clipcopy` 复制。
- **看 Git**　`gst` 看状态，`ga 文件` 暂存，`fshow` 浏览提交，`lz` 打开 lazygit。
- **开会话**　`ze` 启动 Zellij。用 `vim 文件名` 编辑文件，`Ctrl+S` 保存。

## 改配置

[环境变量](home/dot_exports)、[别名](home/dot_aliases)和[函数](home/dot_functions)分别对应 `~/.exports`、`~/.aliases` 和 `~/.functions`，由 [.zshrc](home/dot_zshrc) 加载。按键在 `.zshrc`，外观见 [Starship 配置](home/dot_config/starship.toml)，编辑器见 [Vim 配置](home/dot_vimrc)。改完在仓库根目录运行 `chezmoi --source "$PWD" diff` 预览，再把 `diff` 换成 `apply` 应用。改了 Zsh 按键或别名，运行 `exec zsh` 就能试。

如果文件图标显示成方框，在运行终端的电脑上安装 [ZedMono Nerd Font Mono](font/ZedMonoNerdFontMono-Regular.ttf)，并在终端设置里选用这个字体。

更多快捷命令见[旧配置对照](docs/旧配置待选.md)。
