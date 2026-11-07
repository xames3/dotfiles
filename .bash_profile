#!/usr/bin/env bash
#
# Author: Akshay Mestry <xa@mes3.dev>
# Created on: 13 December, 2020
# Last updated on: 25 October, 2026
#
# This file contains setup that is executed when starting a "login shell". It's
# used to make sure the environment, such as the `PATH` variable, which
# determines where the system searches for executable binaries, is ready before
# the interactive configuration is loaded.
#
# A few things to understand about `bash_profile`:
# - It runs once per login shell, such as starting a console session, logging
#   in via SSH, or opening a new window/tab in macOS's `Terminal` application.
# - A key difference between `.bashrc` and `.bash_profile` is, `.bashrc` is
#   read by interactive non-login shells (like a subshell or a `tmux` pane),
#   whereas `.bash_profile` is only read by login shells.
# - Since login shells don't read `.bashrc` on their own, this file sources it.
#   Thus, all the configurations, aliases, environment variables, and functions
#   live in `.bashrc`, and this file only prepares what `.bashrc` depends on.
#
# NOTE.
# On macOS, the default `Terminal` application treats every new terminal window
# or tab as a login shell, simply put, it reads `.bash_profile` instead of the
# `.bashrc` for new sessions.

# Add the Homebrew shell environment (before `.bashrc`, as it needs `brew`,
# `pyenv`, etc. on `PATH`), from wherever Homebrew is on this machine
for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew \
    /home/linuxbrew/.linuxbrew/bin/brew; do
    if [ -x "$_brew" ]; then
        eval "$("$_brew" shellenv)"
        break
    fi
done
unset _brew

# Always load interactive config
if [ -f ~/.bashrc ]; then
    source ~/.bashrc
fi
