#!/usr/bin/env zsh
#
# Author: Akshay Mestry <xa@mes3.dev>
# Created on: 13 December, 2020
# Last updated on: 25 October, 2026
#
# This file contains my zsh-related configurations. What bash and zsh share
# lives in `shell/common`.

# =============================================================================
# Source what is shared with bash
# =============================================================================
# NOTE. A login shell sourced it in `.zprofile` at start-up (context `file`).
if [[ ! ( -o login && $ZSH_EVAL_CONTEXT == file ) \
    && -r "${${(%):-%x}:A:h}/shell/common" ]]; then
    . "${${(%):-%x}:A:h}/shell/common"
fi

# =============================================================================
# Check if the session is running interactively
# =============================================================================
[[ -o interactive ]] || return

# =============================================================================
# Source zsh completions
# =============================================================================
[[ -d "/opt/homebrew/share/zsh/site-functions" ]] \
    && fpath=("/opt/homebrew/share/zsh/site-functions" $fpath)
# NOTE. The completion dump is only rebuilt (and checked) once a day, `-C` skips
# that and trusts the one that is there, which makes the start-up quicker.
autoload -Uz compinit
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh+24) ]]; then
    compinit
else
    compinit -C
fi

# =============================================================================
# Set environment variables
# =============================================================================
export PS1="%F{81}%1~%f %F{41}%(!.#.$)%f "
(( ${+functions[update_terminal_cwd]} )) || update_terminal_cwd() { :; }

export HISTFILE="${HISTFILE:-$HOME/.zsh_history}"
export HISTSIZE=10000
export SAVEHIST=10000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE

# =============================================================================
# Set the zsh-only aliases and hooks
# =============================================================================
bindkey -e
autoload -Uz add-zsh-hook
add-zsh-hook precmd autovenv

alias ezshrc="$EDITOR ~/.zshrc"
alias szshrc="source ~/.zshrc"
