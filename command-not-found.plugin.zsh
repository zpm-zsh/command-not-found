# Standarized $0 handling, following:
# https://zdharma-continuum.github.io/Zsh-100-Commits-Club/Zsh-Plugin-Standard.html
0="${${ZERO:-${0:#$ZSH_ARGZERO}}:-${(%):-%N}}"
0="${${(M)0:#/*}:-$PWD/$0}"

() {
  local dir=${ZSH_TMP_DIR:-${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/zsh-$UID}
  [[ -d $dir ]] || command mkdir -m 700 -p -- "$dir"
  [[ -O $dir && ! -L $dir ]] || return

  local cache="$dir/command-not-found.zsh"
  [[ -s $cache ]] || source "$1/gen.zsh" "$cache"
  [[ -s $cache ]] && source "$cache"
} "${0:h}"
