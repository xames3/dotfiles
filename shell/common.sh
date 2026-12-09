# shellcheck shell=bash
#
# Author: Akshay Mestry <xa@mes3.dev>
# Created on: 25 October 2026
# Last updated on: 08 December 2026
#
# This file contains the configurations that are shared between bash and zsh,
# so that they live in one place: environment variables, aliases and the
# utility functions. It is sourced by `.bashrc` and `.zshrc`, and it only uses
# syntax that both of them understand.

# =============================================================================
# Set environment variables
# =============================================================================
export HOMEBREW_NO_ENV_HINTS=TRUE
export PYENV_ROOT="$HOME/.pyenv"
export EDITOR="vim"
export VISUAL="vim"

# Directory variables
export DOWNLOADS=$HOME/Downloads
export DEVELOPER=$HOME/Developer
export SANDBOX=$DEVELOPER/sandbox

# Check if `$PYENV_ROOT/bin` exists, if yes, prepend it to `$PATH` (once)
if [[ -d $PYENV_ROOT/bin ]]; then
    case ":$PATH:" in
        *":$PYENV_ROOT/bin:"*) ;;
        *) export PATH="$PYENV_ROOT/bin:$PATH" ;;
    esac
fi
if command -v pyenv > /dev/null 2>&1; then
    eval "$(pyenv init - "${ZSH_VERSION:+zsh}${BASH_VERSION:+bash}")"
fi

# =============================================================================
# Aliases
# =============================================================================
alias cp="cp -v"
alias dotfiles="cd $SANDBOX/dotfiles"
alias downloads="cd $DOWNLOADS"
alias evimrc="$EDITOR ~/.vim/vimrc"
alias evopts="$EDITOR ~/.vim/options.vim"
alias hl="rg --passthru"
alias mv="mv -v"
alias myip="ipconfig getifaddr en0 || ipconfig getifaddr en1"
alias pip="python3 -m pip"
alias py="python3"
alias refresh="osascript -e 'tell application \"Safari\" to tell front document to set URL to (get URL)'"
alias tmp="cd $DEVELOPER/tmp"
alias today='python3 -m calendar $(date +"%Y %m")'
alias update="brew update && brew upgrade"
alias website="cd $SANDBOX/website"

# macOS's (BSD) `ls` has no `--color`, use `-G` there
if ls --color=auto / > /dev/null 2>&1; then
    alias ls="ls -gothAF --color=auto"    # Haha...
else
    alias ls="ls -gothAFG"
fi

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
    local this func

    if [[ -n $ZSH_VERSION ]]; then
        this="${funcfiletrace[1]%:*}"
        func="${funcstack[2]}"
    else
        this="${BASH_SOURCE[1]}"
        func="${FUNCNAME[1]}"
    fi
    this="${this##*/}"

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

# venvpath: venvpath [-h]
#
# Find the path to the nearest Python virtual environment.
venvpath() {
    local dir="$PWD"
    local name
    local names=("venv2" "env2" ".venv" "venv" "env")

    if [[ "$1" == "-h" || "$1" == "--help" ]]; then
        cat << 'EOF'
venvpath: venvpath [-h]
    Find the path to the nearest Python virtual environment.

    Walks up from the current directory, looking for a virtual environment
    directory (venv2, env2, .venv, venv, env) at each level. Prints the
    absolute path of the first one found, or nothing if none is found.

    Options:
      -h        Show this help and exit

    Exit Status:
    Returns 0 if a virtual environment is found, 1 otherwise.
EOF
        return 0
    fi

    while [[ -n "$dir" && "$dir" != "/" ]]; do
        for name in "${names[@]}"; do
            if [[ -f "$dir/$name/bin/activate" \
                && -x "$dir/$name/bin/python3" ]]; then
                echo "$dir/$name"
                return 0
            fi
        done
        dir="${dir%/*}"
    done
    return 1
}

# autovenv: autovenv [-h]
#
# Automatically activate or deactivate Python virtual environments.
autovenv() {
    if [[ "$1" == "-h" || "$1" == "--help" ]]; then
        cat << 'EOF'
autovenv: autovenv [-h]
    Automatically activate or deactivate Python virtual environments.

    Searches for a virtual environment in the current directory tree using
    venvpath. Activates the environment if one is found and not already
    active. Deactivates the current environment when navigating away from its
    directory tree. Respects manual deactivation: running deactivate
    suppresses re-activation until you leave and re-enter the directory.

    An environment you activated by hand is left alone. Only one that was
    inherited from a parent process (it is in $VIRTUAL_ENV, but there is no
    deactivate function, e.g. in a Vim terminal) is forgotten.

    This function is normally invoked automatically before every prompt and
    does not need to be called directly.

    Options:
      -h        Show this help and exit

    Exit Status:
    Returns 0 always.
EOF
        return 0
    fi

    # NOTE. Do not name this `path`, zsh ties it to `$PATH`.
    local venv
    venv="$(venvpath)"

    if [[ -z "$ACTIVE_VENV" && -n "$VIRTUAL_ENV" ]] \
        && ! type deactivate > /dev/null 2>&1; then
        unset VIRTUAL_ENV
    fi

    if [[ -n "$ACTIVE_VENV" ]]; then
        if [[ -z "$venv" || "$venv" != "$ACTIVE_VENV" ]]; then
            deactivate 2> /dev/null
            unset ACTIVE_VENV
            unset AUTOVENV_SKIP
        elif [[ -z "$VIRTUAL_ENV" ]]; then
            AUTOVENV_SKIP="$ACTIVE_VENV"
            unset ACTIVE_VENV
            return 0
        fi
    fi

    [[ -n "$AUTOVENV_SKIP" && "$venv" != "$AUTOVENV_SKIP" ]] \
        && unset AUTOVENV_SKIP

    if [[ -z "$VIRTUAL_ENV" && -n "$venv" \
        && "$venv" != "${AUTOVENV_SKIP-}" ]]; then
        source "$venv/bin/activate"
        ACTIVE_VENV="$venv"
    fi
}

# github: github [-hv] [-a application]
#
# Open the current git repository on GitHub.
github() {
    local browser="Safari"
    local verbose=0
    local url repo

    while [[ "$#" -gt 0 ]]; do
        case "$1" in
            -a|--application)
                case "$2" in
                    Safari|Microsoft\ Edge|Chrome) browser="$2" ;;
                    *) error "unsupported browser -- $2" \
                        "(choose: Safari, Microsoft Edge, Chrome)"
                        return 1 ;;
                esac
                shift 2
                ;;
            -h|--help)
                cat << 'EOF'
github: github [-hv] [-a application]
    Open the current git repository on GitHub.

    Check if the current directory is a valid git repository. If it is, open
    the repository page in the default browser.

    Only GitHub-hosted repositories are supported.

    Options:
      -a        Application to launch to open GitHub repository
      -h        Show this help and exit
      -v        Use verbose output

    The default behaviour is to open the GitHub repository in the default
    browser. Available browsers are Safari (default), Microsoft Edge and
    Chrome.

    Exit Status:
    Returns 0 on success, 1 if the directory is not a git repository, has no
    origin remote or the remote is not hosted on GitHub.
EOF
                return 0
                ;;
            -v|--verbose)
                verbose=1
                shift
                ;;
            *)
                error "invalid option -- $1"
                return 1
                ;;
        esac
    done

    git rev-parse --is-inside-work-tree > /dev/null 2>&1 \
        || { error "not a git repository" ; return 1 ; }
    url=$(git config --get remote.origin.url) \
        || { error "no origin remote found" ; return 1 ; }
    case "$url" in
        git@github.com:*)     repo=${url#git@github.com:} ;;
        https://github.com/*) repo=${url#https://github.com/} ;;
        *)  error "repository is not hosted on GitHub" ; return 1 ;;
    esac

    url="https://github.com/${repo%.git}"
    if [[ $verbose == 1 ]]; then
        echo "opening $url on $browser"
    fi
    open -a "$browser" "$url"
}
