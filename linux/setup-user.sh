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

sh "$repo/linux/install-user-tools.sh"
zsh -f "$repo/linux/zellij/install.zsh"

sh "$repo/scripts/configure-chezmoi-source.sh" "$repo"
printf 'Preview with chezmoi --source "%s" diff, then apply.\n' "$repo"
