#!/usr/bin/env bash
#
# Author: Akshay Mestry <xa@mes3.dev>
# Created on: 13 December, 2020
# Last updated on: 25 October, 2026
#
# This file contains my bash-related configurations. What bash and zsh have in
# common (variables, aliases, functions) lives in `shell/common.sh`.

# =============================================================================
# Check if the session is running interactively
# =============================================================================
case $- in
    *i*) ;;
    *) return ;;
esac

# =============================================================================
# Warn if the registered login shell has drifted from the current Homebrew
# bash (happens after `brew upgrade bash` removes the old Cellar version,
# since macOS's login shell record keeps pointing at the now-deleted path)
# =============================================================================
# NOTE. Only login shells check this (every new Terminal window is one), as
# `dscl` is slow and subshells or Vim terminals don't need the warning.
if shopt -q login_shell; then
    _bash="/opt/homebrew/bin/bash"
    _shell="$(dscl . -read "/Users/$USER" UserShell 2>/dev/null \
        | awk '{print $2}')"
    if [[ -x $_bash && -n $_shell && $_shell != "$_bash" ]]; then
        echo "warning: login shell ($_shell) is stale; run:" >&2
        echo "  chsh -s $_bash" >&2
    fi
    unset _bash _shell
fi

# =============================================================================
# Source bash completions
# =============================================================================
[[ -r "/opt/homebrew/etc/profile.d/bash_completion.sh" ]] \
    && . "/opt/homebrew/etc/profile.d/bash_completion.sh"

# =============================================================================
# Set environment variables
# =============================================================================
export PS1="\[\e[38;5;81m\]\W\[\e[0m\] \[\e[38;5;41m\]\$\[\e[0m\] "
[[ "$PROMPT_COMMAND" != *autovenv* ]] && \
    export PROMPT_COMMAND="autovenv${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
declare -f update_terminal_cwd > /dev/null 2>&1 || update_terminal_cwd() { :; }

# History is shared between sessions (appended, not overwritten on exit), and
# neither duplicates nor commands starting with a space are kept
shopt -s histappend
export HISTSIZE=10000
export HISTFILESIZE=10000
export HISTCONTROL=ignoreboth:erasedups

# =============================================================================
# Utility functions
# =============================================================================

# error: error [arg ...]
#
# Print error message to stderr.
#
# This function displays the ARGs (error message), separated by a single space
# and followed by a newline, on the stderr with script name and the calling
# function name or command.
#
# Options:
#     -e    show only the error message
#
# Exit Status:
# The return code is always non-zero (1), indicating an error in execution.
error() {
    local options
    local OPTIND=1
    local only=false
    local this="${BASH_SOURCE[1]##*/}"
    local func="${FUNCNAME[1]}"

    while getopts ":e" options; do
        case "$options" in
            e) only=true ;;
            *) printf "error: invalid option -- %s\n" "$OPTARG" >&2 \
                && return 1 ;;
        esac
    done

    shift $((OPTIND - 1))
    local emsg="$*"

    if $only; then
        printf "%s\n" "$emsg" >&2
    else
        printf "%s: %s: %s\n" "$this" "$func" "$emsg" >&2
    fi

    return 1
}

# =============================================================================
# Source what is shared with zsh, and set the bash-only aliases
# =============================================================================
_rc="${BASH_SOURCE[0]}"
if [[ -L $_rc ]]; then
    _rc="$(readlink "$_rc")"
    [[ $_rc == /* ]] || _rc="$(dirname "${BASH_SOURCE[0]}")/$_rc"
fi
[[ -r "${_rc%/*}/shell/common.sh" ]] && . "${_rc%/*}/shell/common.sh"
unset _rc

alias ebashrc="$EDITOR ~/.bashrc"
alias sbashrc="source ~/.bashrc"
