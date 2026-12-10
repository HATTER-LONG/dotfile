#!/usr/bin/env zsh
emulate -R zsh
set -eu
case ${1:-}:$# in :0|--check:1) ;; *) print -u2 'Usage: install.zsh [--check]'; exit 2 ;; esac
(( EUID != 0 )) || { print -u2 'Run this as the target user.'; exit 1; }
here=${0:A:h}
shared=$here/../../zellij
dest=${XDG_DATA_HOME:-$HOME/.local/share}/terminal-dotfiles/zellij
source "$here/shell.zsh"
check=${1:-}
if [[ -z $check ]]; then
  mkdir -p -- "$dest"
  stage=$(mktemp -d "$dest/.install.XXXXXXXX")
  trap 'rm -rf -- "$stage"' EXIT
  trap 'exit 1' HUP INT TERM
fi

verify() {
  [[ -f $1 ]] || return 1
  local digest
  if (( $+commands[sha256sum] )); then
    digest=$(sha256sum < "$1") || return 1
  else
    digest=$(shasum -a 256 < "$1") || return 1
  fi
  [[ ${digest%% *} == "$2" ]]
}
install_file() {
  if cmp -s -- "$1" "$dest/$2"; then return 0; fi
  [[ -z $check ]] || { print -u2 -r -- "Missing or outdated: $dest/$2"; return 1; }
  cp -- "$1" "$stage/$2"
  mv -f -- "$stage/$2" "$dest/$2"
}
layout=$(<"$shared/layout.kdl")
while IFS=$'\t' read -r key file checksum url; do
  [[ $key != Key ]] || continue
  _dotfiles_kdl_string "file:$dest/$file"
  layout=${layout//__${key}__/$REPLY}
  if verify "$dest/$file" "$checksum"; then continue; fi
  [[ -z $check ]] || { print -u2 -r -- "Missing or damaged: $file"; exit 1; }
  if (( $+commands[curl] )); then
    curl -fLsS --retry 2 --connect-timeout 10 --max-time 180 -o "$stage/plugin" "$url"
  else
    wget -q -T 40 -O "$stage/plugin" "$url"
  fi
  verify "$stage/plugin" "$checksum" || { print -u2 -r -- "SHA256 mismatch for $file"; exit 1; }
  mv -f -- "$stage/plugin" "$dest/$file"
done < "$shared/plugins.tsv"
if [[ $layout =~ '__[a-z]+__' ]]; then print -u2 "Unknown Zellij plugin placeholder: $MATCH"; exit 1; fi
install_layout() {
  if [[ -n $check ]]; then
    cmp -s -- "$dest/$2" - <<< "$1" || { print -u2 -r -- "Missing or outdated: $dest/$2"; return 1; }
  else
    print -r -- "$1" > "$stage/rendered"
    install_file "$stage/rendered" "$2"
  fi
}
install_file "$shared/files.vim" files.vim
dev=$(<"$here/dev-tab.kdl")
_dotfiles_kdl_string "$dest/files.vim"
install_layout "${dev/__PICKER__/$REPLY}" dev-tab.kdl
install_layout "$layout" layout.kdl
install_file "$here/shell.zsh" shell.zsh
print -r -- "Zellij layout and plugins ready: $dest"
