#!/usr/bin/env zsh

_resolve_abs() {
  emulate -L zsh
  local p=${1/#\~/$HOME}
  print -r -- ${p:A}
}

# Interactive Yes/No prompt, arrow keys + Enter. Result in $REPLY (1=Yes, 2=No).
_yn_prompt() {
  emulate -L zsh
  local question=$1
  local -i choice=2
  local key key2 key3

  tput civis
  {
    while true; do
      print -n -- $'\033[2K\r'
      print -n -- "${COLOR_HEADER}  ◆  ${question}${COLOR_RESET}"$'\n'

      if (( choice == 1 )); then
        print -n -- "     ${COLOR_CURSOR}› Yes${COLOR_RESET}  ${COLOR_NORMAL}No${COLOR_RESET}"
      else
        print -n -- "     ${COLOR_NORMAL}Yes${COLOR_RESET}  ${COLOR_CURSOR}› No${COLOR_RESET}"
      fi
      print -n -- $'\033[1A'

      read -k 1 key
      if [[ $key == $'\x1b' ]]; then
        read -k 1 -t 0.01 key2
        read -k 1 -t 0.01 key3
        key="$key$key2$key3"
      fi

      case $key in
        $'\x1b[C'|$'\x1b[D') (( choice = choice == 1 ? 2 : 1 )) ;;
        $'\n'|$'\r'|'')      break ;;
      esac
    done
  } always {
    tput cnorm
  }

  print -n -- $'\033[2K\r\033[1B'
  REPLY=$choice
}

# Registered with the sudo wrapper in utils.zsh; they run real commands via _exec_bin.
_SUDO_AWARE+=(rm rm!)

# mkgit <dir>  — make a folder and optionally start a git repository in it
mkgit() {
  emulate -L zsh

  if (( $# != 1 )) || [[ $1 == -* ]]; then
    _warn "Usage: mkgit <dir>"
    return 1
  fi

  # "git add ." in an existing folder would commit whatever is already there.
  local dir=$1
  if [[ -e $dir ]]; then
    _err "'$dir' already exists"
    return 1
  fi
  command mkdir -p -- "$dir" || return 1

  _yn_prompt "Initialize git repository in '$dir'?"

  if (( REPLY == 1 )); then
    (
      cd -- "$dir" || exit 1
      git init -q || exit 1
      print -- "# ${dir:t}" > README.md
      git add . && git commit -q -m 'chore: initialize repository with README' || exit 1
      _ok "Initialized git repo in ${COLOR_NORMAL}${PWD}/.git/${COLOR_RESET}"
    )
  else
    print -- "${COLOR_NORMAL}  ○ Created folder without git${COLOR_RESET}"
  fi
}

rm() {
  emulate -L zsh

  if (( $# == 0 )); then
    print -- 'Usage: rm <file or folder>'
    return 1
  fi

  local -a flags targets
  local arg
  for arg in "$@"; do
    if [[ $arg == -* ]]; then
      flags+=("$arg")
    else
      targets+=("$arg")
    fi
  done

  if (( $#targets == 0 )); then
    _exec_bin rm "${flags[@]}"
    return
  fi

  local -a protected_paths=(
    '/'
    '/bin' '/sbin' '/usr' '/usr/bin' '/usr/sbin' '/usr/local'
    '/etc' '/var' '/tmp' '/opt' '/lib' '/lib64'
    '/System' '/Library' '/Applications' '/Volumes'
    '/boot' '/dev' '/proc' '/sys' '/run'
    "$HOME"
    "$HOME/Desktop" "$HOME/Documents" "$HOME/Downloads"
    "$HOME/Library" "$HOME/Movies" "$HOME/Music" "$HOME/Pictures"
  )

  local -a protected_resolved
  local pp
  for pp in "${protected_paths[@]}"; do
    protected_resolved+=("$(_resolve_abs "$pp")")
  done

  _is_protected() {
    emulate -L zsh
    local resolved=$(_resolve_abs "$1")
    (( ${protected_resolved[(Ie)$resolved]} ))
  }

  local item
  local -i missing=0
  for item in "${targets[@]}"; do
    if [[ ! -e $item && ! -L $item ]]; then
      _err "'$item' does not exist"
      missing=1
    fi
  done
  (( missing )) && return 1

  local -i blocked=0
  for item in "${targets[@]}"; do
    if _is_protected "$item"; then
      _err "'$item' is protected"
      blocked=1
    fi
  done
  (( blocked )) && return 1

  # Cache trash-utility detection across calls in $_RM_TRASH_CMD.
  if [[ ! -v _RM_TRASH_CMD ]]; then
    typeset -g _RM_TRASH_CMD=''
    case $OSTYPE in
      darwin*) (( ${+commands[trash]} ))  && _RM_TRASH_CMD='trash'      ;;
      linux*)  (( ${+commands[gtrash]} )) && _RM_TRASH_CMD='gtrash put' ;;
    esac
  fi

  # Under sudo, root's trash is unreachable for the user: delete permanently.
  local trash_cmd=$_RM_TRASH_CMD trash_note='no trash available'
  (( _sudo_active )) && trash_cmd='' trash_note='trash is not used with sudo'

  print
  print -- "${COLOR_WARNING}    About to delete:${COLOR_RESET}"
  print

  for item in "${targets[@]}"; do
    if   [[ -d $item ]]; then print -- "    ${COLOR_TEXT} $item${COLOR_RESET}"
    elif [[ -f $item ]]; then print -- "    ${COLOR_TEXT} $item${COLOR_RESET}"
    else                      print -- "    ${COLOR_TEXT} $item${COLOR_RESET}"
    fi
  done

  if [[ -n $trash_cmd ]]; then
    print -- "\n    ${COLOR_NORMAL}  ↳ Will move to trash${COLOR_RESET}\n"
  else
    print -- "\n    ${COLOR_WARNING}  ↳ Will be permanently deleted ($trash_note)${COLOR_RESET}\n"
  fi

  _yn_prompt 'Confirm deletion?'

  local -i ret=0
  if (( REPLY == 1 )); then
    if [[ -n $trash_cmd ]]; then
      if ${=trash_cmd} "${targets[@]}"; then
        _ok "Moved to trash"
      else
        ret=$?
        _err "Could not move everything to trash"
      fi
    else
      if _exec_bin rm "${flags[@]}" "${targets[@]}"; then
        _ok "Deleted permanently"
      else
        ret=$?
        _err "Deletion failed"
      fi
    fi
  else
    print -- "${COLOR_NORMAL}  ○ Cancelled${COLOR_RESET}"
  fi
  print
  return $ret
}

# NOTE: zsh's bang-history expansion can misfire on a bare `rm!` at the
# interactive prompt. If so, use `alias rm!='rm'` instead.
rm!() {
  rm "$@"
}