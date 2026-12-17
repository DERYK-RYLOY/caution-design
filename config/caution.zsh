# caution design :: shell engine
# Managed block in ~/.zshrc:
#   # >>> caution >>>
#   source "$HOME/.config/caution/config/caution.zsh"
#   # <<< caution <<<

typeset -g _caution_self="${(%):-%x}"
export CAUTION_HOME="${CAUTION_HOME:-$(cd "$(dirname "$_caution_self")/.." && pwd)}"
unset _caution_self
export STARSHIP_CONFIG="$CAUTION_HOME/active/starship.toml"
export PATH="$CAUTION_HOME/bin:$PATH"

# Termux leaves USER empty and sets LOGNAME; starship reads only USER on Android.
if [[ -z "${USER:-}" ]]; then
  export USER="${LOGNAME:-$(id -un)}"
fi

HISTSIZE=100000
SAVEHIST=100000
HISTFILE="$HOME/.zsh_history"
setopt APPEND_HISTORY INC_APPEND_HISTORY SHARE_HISTORY EXTENDED_HISTORY
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS

# Init scripts are generated once by `caution apply` and re-sourced from cache,
# so a new shell spawns no starship/zoxide/fzf process at startup.
zmodload zsh/stat 2>/dev/null || true

_caution_bin_fp() {
  emulate -L zsh
  local bin
  bin="$(command -v "$1" 2>/dev/null)" || return 1
  if zmodload -e zsh/stat; then
    local -A st
    if zstat -H st "$bin" 2>/dev/null; then
      REPLY="$bin|${st[mtime]}|${st[size]}"
      return 0
    fi
  fi
  REPLY="$bin"
  return 0
}

_caution_cached_eval() {
  emulate -L zsh
  local name="$1" tool="$2"; shift 2
  _caution_bin_fp "$tool" || return 1
  local fp="$REPLY" dir="$CAUTION_HOME/cache" file="$CAUTION_HOME/cache/$name.zsh"
  local want="# caution-cache v1 $fp" hdr=""
  [[ -r "$file" ]] && IFS= read -r hdr < "$file"
  if [[ "$hdr" != "$want" ]]; then
    mkdir -p "$dir" || return 1
    local tmp="$dir/.$name.tmp.$$" raw="$dir/.$name.raw.$$" line
    if ! "$tool" "$@" > "$raw" 2>/dev/null || [[ ! -s "$raw" ]]; then
      rm -f "$raw" "$tmp"
      return 1
    fi
    {
      print -r -- "$want"
      while IFS= read -r line || [[ -n "$line" ]]; do
        case "$line" in
          RPROMPT=*) continue ;;
          PROMPT2=*) print -r -- "PROMPT2=\$'%{\\e[90m%}↳%{\\e[0m%} '" ;;
          *) print -r -- "$line" ;;
        esac
      done < "$raw"
    } > "$tmp"
    mv -f "$tmp" "$file"
    rm -f "$raw"
  fi
  source "$file"
}

[[ -f "$STARSHIP_CONFIG" ]] || "$CAUTION_HOME/bin/caution" apply >/dev/null 2>&1

if command -v starship >/dev/null 2>&1; then
  _caution_cached_eval starship starship init zsh || eval "$(starship init zsh)"
fi
if command -v zoxide >/dev/null 2>&1; then
  _caution_cached_eval zoxide zoxide init zsh || true
fi
if command -v fzf >/dev/null 2>&1; then
  _caution_cached_eval fzf fzf --zsh || true
fi

if [[ -r "$CAUTION_HOME/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#3c3836'
  ZSH_AUTOSUGGEST_STRATEGY=(history completion)
  ZSH_AUTOSUGGEST_USE_ASYNC=0
  source "$CAUTION_HOME/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi
if [[ -r "$CAUTION_HOME/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
  source "$CAUTION_HOME/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi
