#!/bin/zsh -f
emulate -R zsh
set -eu
setopt pipefail
[[ $OSTYPE == darwin* && $EUID != 0 ]] || { print -u2 'Run this as your regular macOS user.'; exit 1; }
usage() { print -u2 'Usage: scripts/install-macos.sh [--check] [--zed-only]'; exit 2; }
check=0
zed_only=0
for opt do
  case $opt in
    --check) check=1 ;;
    --zed-only) zed_only=1 ;;
    *) usage ;;
  esac
done
repo=${0:A:h:h}
config=${XDG_CONFIG_HOME:-$HOME/.config}
data=${XDG_DATA_HOME:-$HOME/.local/share}
state=${XDG_STATE_HOME:-$HOME/.local/state}
cache=${XDG_CACHE_HOME:-$HOME/Library/Caches}/terminal-dotfiles/zed
typeset -U path
path=("$HOME/.local/bin" "${path[@]}" /opt/homebrew/bin /usr/local/bin)
(( $+commands[brew] )) || { print -u2 'Install Homebrew first (https://brew.sh).'; exit 1; }
prefix=$(brew --prefix)
die() { print -u2 -r -- "$*"; exit 1; }

# Use the system Zsh and Vim. Install only the missing commands and Zsh plugins.
missing=()
if (( ! zed_only )); then
  for tool in chezmoi eza vivid zoxide fzf rg bat fd starship lazygit; do
    (( $+commands[$tool] )) || missing+=(${tool/rg/ripgrep})
  done
  for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
    [[ -r $prefix/share/$plugin/$plugin.zsh ]] || missing+=("$plugin")
  done
fi
(( $+commands[npm] && $+commands[node] )) || missing+=(node)
compatible_zellij() {
  [[ -x $1 ]] && "$1" --version | awk '{ split($2, v, "."); ok=(v[1]+0 > 0 || v[2]+0 >= 46) } END { exit !ok }'
}
if (( ! zed_only )) && ! compatible_zellij "${commands[zellij]:-}" && ! compatible_zellij "$prefix/bin/zellij"; then
  missing+=(zellij)
fi
if (( ${#missing} )); then
  (( ! check )) || die "Missing Homebrew packages: ${missing[*]}"
  brew install "${missing[@]}"
  rehash
fi

backup=''
save_previous() {
  local target=$1
  [[ -e $target || -L $target ]] || return 0
  [[ -f $target || -L $target ]] || die "Expected a file at $target"
  if [[ -z $backup ]]; then
    mkdir -p -- "$state/terminal-backups"
    backup=$(mktemp -d "$state/terminal-backups/macos-$(date +%Y%m%d-%H%M%S).XXXXXXXX")
    print -r -- "Backup: $backup"
  fi
  # Preserve symlinks themselves, including links into older dotfile checkouts.
  local saved=$backup/${target#/}
  mkdir -p -- "${saved:h}"
  cp -pP -- "$target" "$saved"
}
install_file() {
  local src=$1 dest=$2 mode=${3:-644} tmp
  if cmp -s -- "$src" "$dest"; then return 0; fi
  (( ! check )) || die "Missing or outdated: $dest"
  save_previous "$dest"
  mkdir -p -- "${dest:h}"
  tmp=$(mktemp "${dest:h}/.dotfile.XXXXXXXX")
  cat "$src" > "$tmp" && chmod "$mode" "$tmp" && mv -f -- "$tmp" "$dest" || { rm -f -- "$tmp"; return 1; }
}

# Keep the parser outside the checkout. npm ci verifies its locked integrity.
if ! cmp -s "$repo/macos/zed/package-lock.json" "$cache/package-lock.json" ||
   [[ ! -f $cache/node_modules/jsonc-parser/lib/umd/main.js ]]; then
  (( ! check )) || die 'Missing Zed settings parser. Run the installer.'
  mkdir -p -- "$cache"
  cp "$repo/macos/zed/"package{,-lock}.json "$cache/"
  npm ci --prefix "$cache" --ignore-scripts --no-audit --no-fund
fi
stage=$(mktemp -d "${TMPDIR:-/tmp}/terminal-dotfiles.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
zed_dir=$config/zed
[[ ! -e $zed_dir/settings.json ]] || cp "$zed_dir/settings.json" "$stage/previous.json"
NODE_PATH="$cache/node_modules" node "$repo/macos/zed/merge.cjs" "$repo/windows/zed/settings.json" "$stage/previous.json" > "$stage/settings.json"
for font in "$repo"/font/*.ttf; do
  install_file "$font" "$HOME/Library/Fonts/${font:t}"
done
if [[ -e $stage/previous.json || -e $zed_dir/settings.json ]]; then
  cmp -s "$stage/previous.json" "$zed_dir/settings.json" || die 'Zed settings changed during installation. Run the installer again.'
fi
install_file "$stage/settings.json" "$zed_dir/settings.json" 600
install_file "$repo/windows/zed/keymap.json" "$zed_dir/keymap.json" 600
if (( zed_only )); then print 'Zed settings, keymap and fonts ready.'; exit 0; fi

if ! compatible_zellij "${commands[zellij]:-}"; then
  compatible_zellij "$prefix/bin/zellij" || die 'Zellij 0.46 or later is required.'
  (( ! check )) || die "An older Zellij shadows $prefix/bin/zellij"
  # This directory comes first in the managed Zsh PATH.
  target=$HOME/.local/bin/zellij
  save_previous "$target"
  mkdir -p -- "${target:h}"
  ln -shf "$prefix/bin/zellij" "$target"
  rehash
fi
(( check )) && layout_args=(--check) || layout_args=()
zsh -f "$repo/linux/zellij/install.zsh" "${layout_args[@]}"
# Zellij loads layouts/default.kdl for a bare invocation using its default settings.
zellij_config=${ZELLIJ_CONFIG_DIR:-$config/zellij}
install_file "$data/terminal-dotfiles/zellij/layout.kdl" "$zellij_config/layouts/default.kdl"

# Always select this checkout explicitly, even on machines with another chezmoi source.
if (( ! check )); then sh "$repo/scripts/configure-chezmoi-source.sh" "$repo"; fi
cm=(chezmoi --no-tty --source "$repo" --destination "$HOME")
if ! "${cm[@]}" verify; then
  (( ! check )) || die 'Managed shell or Vim configuration differs.'
  managed=$("${cm[@]}" managed --include=files,symlinks)
  for rel in "${(@f)managed}"; do save_previous "$HOME/$rel"; done
  "${cm[@]}" --force apply
  "${cm[@]}" verify
fi
install_file "$repo/macos/kitty/kitty.conf" "${KITTY_CONFIG_DIRECTORY:-$config/kitty}/kitty.conf"
print 'macOS terminal configuration ready.'
