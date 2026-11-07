#!/usr/bin/env zsh
#
# Author: Akshay Mestry <xa@mes3.dev>
# Created on: 13 December, 2020
# Last updated on: 25 October, 2026
#
# This file contains my zsh-related configurations. What bash and zsh have in
# common (variables, aliases, functions) lives in `shell/common.sh`.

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
export PS1="%F{81}%1~%f %F{41}%#%f "
(( ${+functions[update_terminal_cwd]} )) || update_terminal_cwd() { :; }

# History is shared between sessions, and neither duplicates nor commands
# starting with a space are kept
export HISTFILE="${HISTFILE:-$HOME/.zsh_history}"
export HISTSIZE=10000
export SAVEHIST=10000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE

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
    local this="${${funcfiletrace[1]%:*}##*/}"
    local func="${funcstack[2]}"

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
# Source what is shared with bash, and set the zsh-only aliases and hooks
# =============================================================================
# NOTE. `%x` is the file being sourced, `:A` resolves the symlink to this repo.
[[ -r "${${(%):-%x}:A:h}/shell/common.sh" ]] \
    && . "${${(%):-%x}:A:h}/shell/common.sh"

autoload -Uz add-zsh-hook
add-zsh-hook precmd autovenv

alias ezshrc="$EDITOR ~/.zshrc"
alias szshrc="source ~/.zshrc"
