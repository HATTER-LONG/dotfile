#!/bin/sh
set -eu
bin="$HOME/.local/bin"
# Prefer installed packages. These official release archives cover minimal Linux hosts.
install_tool() (
    name=$1
    if command -v "$name" >/dev/null 2>&1 && "$name" --version >/dev/null 2>&1; then
        # Older distro packages lack the layout-string CLI used by ze and the current plugins.
        if [ "$name" != zellij ] || zellij --version | awk '{ split($2,v,"."); exit !(v[1]+0 > 0 || v[2]+0 >= 46) }'; then exit 0; fi
    fi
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
        lazygit:amd64:linux) hash=0347b058ceccd067f412e6db1a40217a4161fca53663183ffe34d0ac429a3f87 ;;
        lazygit:arm64:linux) hash=9d526b51c288110f5bf5d799075ba877705d350ca19537d2b8d8a7c8e5c2b1db ;;
        zellij:amd64:linux) hash=1633211357c236053b51d1ae6415c23f7ff71aaae8e087315e499ceca1b17fa4 ;;
        zellij:arm64:linux) hash=5371af1eae34a22da0fdc0a2d4c4bff648e3e75345adb341f14d93d678487c5c ;;
    esac
    case "$name" in
        chezmoi) url="https://github.com/twpayne/chezmoi/releases/download/v2.75.0/chezmoi_2.75.0_${platform}_$arch.tar.gz" ;;
        starship) url="https://github.com/starship/starship/releases/download/v1.28.0/starship-$target-unknown-linux-musl.tar.gz" ;;
        lazygit) archive_arch=$target; [ "$arch" != arm64 ] || archive_arch=arm64
            url="https://github.com/jesseduffield/lazygit/releases/download/v0.67.0/lazygit_0.67.0_linux_$archive_arch.tar.gz" ;;
        zellij) url="https://github.com/zellij-org/zellij/releases/download/v0.46.1/zellij-$target-unknown-linux-musl.tar.gz" ;;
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
install_tool lazygit
