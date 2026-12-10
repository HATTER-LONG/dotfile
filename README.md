# Linux 终端配置

Zsh 用来输入命令，Starship 显示目录、Git 状态和时间，chezmoi 管理配置文件。

## 安装

用平时登录的账号下载配置：

```sh
git clone --branch terminal-progress https://github.com/HATTER-LONG/dotfile.git dotfile-work
cd dotfile-work
```

有 sudo 权限时，运行 `sudo sh scripts/install-zsh.sh --install` 安装系统包。没有 sudo 权限，就请管理员在仓库目录运行 `sh scripts/install-zsh.sh --install`。

接下来用自己的账号预览并应用配置，再进入 Zsh：

```sh
sh scripts/setup-user.sh
export PATH="$HOME/.local/bin:$PATH"
chezmoi --source "$PWD" diff
chezmoi --source "$PWD" apply
zsh -l
```

## 平时怎么用

- **看提示符**　SSH 登录时，路径前有 `⇄`。进入 Git 仓库会显示分支，📝 表示有修改，💼 表示已暂存，🤔 表示有新文件未跟踪。右侧是系统本地时间，命令运行满两秒还会显示耗时。
- **编辑命令**　绿色 `❯` 表示可以输入。按 `Esc` 或连按 `jk` 进入 Vi 普通模式，箭头变成红色 `❮`。按 `i` 继续输入。红色 `❯` 表示上一条命令失败。
- **找文件和命令**　`l` 看文件详情，`la` 也显示隐藏文件。`preview` 搜索并预览文件，`Ctrl+R` 搜命令历史，`z 目录名` 跳到去过的目录。
- **开会话**　`ze` 启动 Zellij。用 `vim 文件名` 编辑文件，`Ctrl+S` 保存。

## 改配置

在仓库里改 [Zsh 按键和别名](home/dot_zshrc)、[Starship 提示符](home/dot_config/starship.toml) 或 [Vim 配置](home/dot_vimrc)。改完在仓库根目录运行 `chezmoi --source "$PWD" diff` 预览，再把 `diff` 换成 `apply` 应用。改了 Zsh 按键或别名，运行 `exec zsh` 就能试。

如果文件图标显示成方框，在运行终端的电脑上安装 [ZedMono Nerd Font Mono](font/ZedMonoNerdFontMono-Regular.ttf)，并在终端设置里选用这个字体。
