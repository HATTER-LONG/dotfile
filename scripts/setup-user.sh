#!/bin/sh
# Prepare user tools and the chezmoi source directory. Applying is a separate step.
set -eu
if [ "$(id -u)" -eq 0 ]; then
    echo 'Run this as the account that will use Zsh.' >&2
    exit 1
fi
repo=$(CDPATH='' cd -P -- "$(dirname -- "$0")/.." && pwd -P)
bin="$HOME/.local/bin"
export PATH="$bin:$PATH"
mkdir -p "$bin"
# Debian and Ubuntu can ship bat as batcat. Make it available to scripts, too.
if ! command -v bat >/dev/null 2>&1 && batcat=$(command -v batcat) &&
    [ ! -e "$bin/bat" ] && [ ! -L "$bin/bat" ]; then
    ln -s -- "$batcat" "$bin/bat"
fi

# Prefer installed packages. These official release archives cover minimal Linux hosts.
install_tool() (
    name=$1
    if command -v "$name" >/dev/null 2>&1 && "$name" --version >/dev/null 2>&1; then exit 0; fi
    case "$(uname -s):$(uname -m)" in
        Linux:x86_64|Linux:amd64) arch=amd64; target=x86_64 ;;
        Linux:aarch64|Linux:arm64) arch=arm64; target=aarch64 ;;
        *) echo "Install $name using the system package manager on this architecture." >&2; exit 1 ;;
    esac
    platform=linux
    if [ "$name:$arch" = chezmoi:amd64 ] && [ -e /lib/ld-musl-x86_64.so.1 ]; then
        platform=linux-musl
    fi
    case "$name:$arch:$platform" in
        chezmoi:amd64:linux-musl) hash=5117ee4996fd161b4c0cf581f082f1c5c9277a5cfedc858c280a11a00ce71649 ;;
        chezmoi:amd64:linux) hash=b98d9f3b398399417924a8f999b36a3bad6f970d0758897f7299abf437e18f84 ;;
        chezmoi:arm64:linux) hash=e591b245c90a553ca7c5cdf124db4f91fecce93a7e1d8ebdb7bc9cca07143133 ;;
        starship:amd64:linux) hash=fbb1a6b10f148b0cc7a174601430d0f29b80df2a115f2ab2cfc3b1c744df0e04 ;;
        starship:arm64:linux) hash=d29296faadd11db877086492dca0a3e8bb042ddaf9c3501323102a35ea20a499 ;;
        zellij:amd64:linux) hash=a8ee599eb357b6142443c91506a4ece3aa8811cb75dcf2b28d194bd66853c79d ;;
        zellij:arm64:linux) hash=c416b3d29ec9c71baf8754fe66663afe4f615395895e3f9b8b6e3bd0f7042427 ;;
    esac
    case "$name" in
        chezmoi) url="https://github.com/twpayne/chezmoi/releases/download/v2.75.0/chezmoi_2.75.0_${platform}_$arch.tar.gz" ;;
        starship) url="https://github.com/starship/starship/releases/download/v1.28.0/starship-$target-unknown-linux-musl.tar.gz" ;;
        zellij) url="https://github.com/zellij-org/zellij/releases/download/v0.46.0/zellij-$target-unknown-linux-musl.tar.gz" ;;
    esac
    tmp=$(mktemp -d "$bin/.install-$name.XXXXXX")
    trap 'rm -f -- "$tmp/archive" "$tmp/tool"; rmdir -- "$tmp"' EXIT
    trap 'exit 1' HUP INT TERM
    if command -v curl >/dev/null; then
        curl -fLsS --connect-timeout 10 --max-time 180 --retry 2 -o "$tmp/archive" "$url"
    else
        wget -q -T 40 -O "$tmp/archive" "$url"
    fi
    (cd "$tmp" && printf '%s  archive\n' "$hash" | sha256sum -c -)
    member=$(tar -tzf "$tmp/archive" | awk -F/ -v n="$name" '$NF == n && !found++ { print }')
    [ -n "$member" ] || { echo "$name missing from archive" >&2; exit 1; }
    tar -xOzf "$tmp/archive" "$member" > "$tmp/tool"
    chmod 755 "$tmp/tool"
    "$tmp/tool" --version >/dev/null
    mv -- "$tmp/tool" "$bin/$name"
)

install_tool chezmoi
install_tool starship
install_tool zellij

# Keep other checkouts and existing chezmoi configuration under the user's control.
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/chezmoi"
source=$(chezmoi source-path)
if [ "$source" != "$repo/home" ]; then
    for existing in "$config_dir"/chezmoi.*; do
        if [ -f "$existing" ]; then
            printf 'Existing chezmoi setup. Use: chezmoi --source "%s" diff / apply\n' "$repo"
            exit 0
        fi
    done
    if [ -e "$source" ]; then
        printf 'Existing source at %s. Use --source "%s" for this repository.\n' "$source" "$repo"
        exit 0
    fi
    mkdir -p "$config_dir"
    config=$(chezmoi --source "$repo" execute-template 'sourceDir = {{ .chezmoi.workingTree | quote }}')
    (umask 077; set -C; printf '%s\n' "$config" > "$config_dir/chezmoi.toml")
fi
printf 'Source: %s\nPreview with chezmoi diff, then run chezmoi apply.\n' "$(chezmoi source-path)"
