#!/usr/bin/env bash
#
# Author: Akshay Mestry <xa@mes3.dev>
# Created on: 13 December, 2020
# Last updated on: 25 October, 2026
#
# This file contains my bash-related configurations. What bash and zsh share
# lives in `shell/common`.

# =============================================================================
# Source what is shared with zsh
# =============================================================================
_rc="${BASH_SOURCE[0]}"
if [[ -L $_rc ]]; then
    _rc="$(readlink "$_rc")"
    [[ $_rc == /* ]] || _rc="$(dirname "${BASH_SOURCE[0]}")/$_rc"
fi
[[ -r "${_rc%/*}/shell/common" ]] && . "${_rc%/*}/shell/common"
unset _rc

# =============================================================================
# Check if the session is running interactively
# =============================================================================
case $- in
    *i*) ;;
    *) return ;;
esac

# =============================================================================
# Source bash completions
# =============================================================================
[[ -r "/opt/homebrew/etc/profile.d/bash_completion.sh" ]] \
    && . "/opt/homebrew/etc/profile.d/bash_completion.sh"

# =============================================================================
# Set environment variables
# =============================================================================
export PS1='\[\e[38;5;81m\]\W\[\e[0m\] \[\e[38;5;41m\]\$\[\e[0m\] '
[[ "$PROMPT_COMMAND" != *autovenv* ]] && \
    export PROMPT_COMMAND="autovenv${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
declare -f update_terminal_cwd > /dev/null 2>&1 || update_terminal_cwd() { :; }

shopt -s histappend
export HISTSIZE=10000
export HISTFILESIZE=10000
export HISTCONTROL=ignoreboth:erasedups

# =============================================================================
# Set the bash-only aliases
# =============================================================================
alias ebashrc="$EDITOR ~/.bashrc"
alias sbashrc="source ~/.bashrc"
