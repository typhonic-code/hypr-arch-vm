# Show the last two directory components. A failed command turns the prompt mark red.
if [[ -z $PROMPT || $PROMPT == '%m%# ' ]]; then
    PROMPT='%F{green}%2~%f %(?.%F{green}.%F{red})%#%f '
fi

if (( SAVEHIST == 0 )); then
    HISTFILE=${HISTFILE:-${ZDOTDIR:-$HOME}/.zsh_history}
    SAVEHIST=10000
    (( HISTSIZE >= SAVEHIST )) || HISTSIZE=$SAVEHIST
    setopt APPEND_HISTORY HIST_IGNORE_DUPS
fi

# Yazi writes the final directory when quitting with q, and skips it with Q.
function y {
    emulate -L zsh
    local tmp cwd
    tmp=$(mktemp -t yazi-cwd.XXXXXXXX) || return
    {
        command yazi "$@" --cwd-file="$tmp" || return $?
        IFS= read -r -d '' cwd < "$tmp" || true
        if [[ -d $cwd && $cwd != $PWD ]]; then
            builtin cd -- "$cwd"
        fi
    } always {
        command rm -f -- "$tmp"
    }
}

if (( ! $+functions[compdef] )); then
    autoload -Uz compinit
    compinit -i
fi
