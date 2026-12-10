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
