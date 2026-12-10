#!/bin/sh
set -eu
repo=$1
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
