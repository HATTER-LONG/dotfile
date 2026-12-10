# KDL v1 raw strings preserve quotes, backslashes and Unicode in project names.
_dotfiles_kdl_string() {
  local fence='#'
  while [[ $1 == *\"${fence}* ]]; do fence+='#'; done
  REPLY="r${fence}\"$1\"${fence}"
}

function ze {
  emulate -L zsh
  local -x SHELL=$commands[zsh]
  if (( $# )) && ! [[ $# == 1 && $1 == dev ]]; then
    command zellij "$@"
    return
  fi
  local dir=${XDG_DATA_HOME:-$HOME/.local/share}/terminal-dotfiles/zellij
  local name=${PWD:t} layout tab REPLY
  [[ -n $name ]] || name=/
  layout=$(<"$dir/layout.kdl") || return 1
  if [[ ${1:-} == dev ]]; then
    tab=$(<"$dir/dev-tab.kdl") || return 1
    name+=' · dev'
  else
    tab='tab name=__TAB_NAME__ { pane; }'
  fi
  _dotfiles_kdl_string "$name"
  tab=${tab/__TAB_NAME__/$REPLY}
  local marker='// INITIAL_TAB'
  layout=${layout/$marker/$tab}
  if [[ -n ${ZELLIJ:-} ]]; then
    command zellij action new-tab --cwd "$PWD" --layout-string "$layout"
  else
    command zellij --layout-string "$layout"
  fi
}

# Upgrade the old lz=lazygit alias when this file is reloaded in an existing shell.
if [[ ${aliases[lz]:-} == lazygit ]]; then unalias lz; fi
function lz {
  if [[ -n ${ZELLIJ:-} && $# == 0 ]] && (( $+commands[lazygit] )); then
    command zellij run --floating --name lazygit --close-on-exit --width '90%' --height '85%' --cwd "$PWD" -- lazygit
  else
    command lazygit "$@"
  fi
}
