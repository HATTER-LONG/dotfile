#!/bin/sh
# Install system packages only. Run chezmoi separately as the target user.
set -eu

mode=${1:---check}
case "$mode:$#" in
    --check:0|--check:1|--install:1) ;;
    *) echo "Usage: $0 [--check|--install]" >&2; exit 2 ;;
esac

check_command() {
    label=$1
    shift
    for name do
        if path=$(command -v "$name"); then
            printf '%-20s %s\n' "$label" "$path"
            return
        fi
    done
    printf '%-20s missing\n' "$label"
}

if [ "$mode" = --check ]; then
    PATH="$HOME/.local/bin:$PATH"
    export PATH
    for name in git zsh vim lazygit clipcopy chezmoi zellij eza vivid zoxide fzf rg starship; do
        check_command "$name" "$name"
    done
    check_command bat bat batcat
    check_command fd fd fdfind
    if command -v zsh >/dev/null; then
        zsh -ic '
          if (( ${+widgets[autosuggest-accept]} )); then print "autosuggestions      loaded"; else print "autosuggestions      inactive"; fi
          if (( ${+functions[_zsh_highlight]} )); then print "syntax highlighting  loaded"; else print "syntax highlighting  inactive"; fi
        '
    fi
    exit 0
fi

if [ "$(id -u)" != 0 ]; then
    echo "System packages need an administrator. Ask root to run this script with --install, or use sudo if authorized. Apply dotfiles as your normal user." >&2
    exit 1
fi
export LC_ALL=C
if [ ! -r /etc/os-release ]; then
    echo "Cannot identify this Linux distribution. Install zsh with your system package manager." >&2
    exit 1
fi
. /etc/os-release
manager=
for family in "${ID:-}" ${ID_LIKE:-}; do
    case "$family" in
        debian|ubuntu) manager=apt; break ;;
        fedora|rhel|centos|rocky|almalinux) manager=dnf; break ;;
        arch|archlinux|manjaro) manager=pacman; break ;;
        opensuse*|suse|sles) manager=zypper; break ;;
        alpine) manager=apk; break ;;
    esac
done

install_packages() {
    case "$manager" in
        apt) apt-get install -y --no-install-recommends "$@" ;;
        dnf) dnf install -y "$@" ;;
        pacman) pacman -S --needed --noconfirm "$@" ;;
        zypper) zypper --non-interactive install --no-recommends "$@" ;;
        apk) apk add "$@" ;;
    esac
}

available() {
    case "$manager" in
        apt) apt-cache policy "$1" | grep -Eq 'Candidate: [^ (]' ;;
        dnf) dnf -q list "$1" >/dev/null 2>&1 ;;
        pacman) pacman -Si "$1" >/dev/null 2>&1 ;;
        zypper) zypper --non-interactive search --match-exact --type package "$1" >/dev/null 2>&1 ;;
        apk) apk search -x "$1" | grep -q . ;;
    esac
}

if [ -z "$manager" ]; then
    echo "Unsupported distribution: ${ID:-unknown}. Install zsh manually; you can still use the dotfiles." >&2
    exit 1
fi
case "$manager" in
    apt) apt-get update ;;
    apk) apk update ;;
esac
# The distro resolves dependencies and skips packages already installed.
case "$manager" in
    apt) fd_package=fd-find; vim_package=vim ;;
    dnf) fd_package=fd-find; vim_package=vim-enhanced ;;
    *) fd_package=fd; vim_package=vim ;;
esac
set -- git zsh "$vim_package" ca-certificates
if ! command -v curl >/dev/null && ! command -v wget >/dev/null; then set -- "$@" curl; fi
if ! command -v tar >/dev/null; then set -- "$@" tar; fi
if ! command -v gzip >/dev/null; then set -- "$@" gzip; fi
for pkg in chezmoi zellij lazygit wl-clipboard xclip eza vivid zoxide bat "$fd_package" ripgrep fzf starship zsh-autosuggestions zsh-syntax-highlighting; do
    if available "$pkg"; then
        set -- "$@" "$pkg"
    else
        printf 'Optional package not found in configured repositories: %s\n' "$pkg" >&2
    fi
done
install_packages "$@"
