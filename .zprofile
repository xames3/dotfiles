#!/usr/bin/env zsh
#
# Author: Akshay Mestry <xa@mes3.dev>
# Created on: 21 January, 2021
# Last updated on: 25 October, 2026
#
# This file contains setup that is executed when starting a "login shell" in
# zsh. It is the counterpart of `.bash_profile` and is sourced before
# `.zshrc`, so everything `.zshrc` depends on (like Homebrew) is on `PATH`.

# Add the Homebrew shell environment, from wherever Homebrew is on this machine
for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew \
    /home/linuxbrew/.linuxbrew/bin/brew; do
    if [[ -x $_brew ]]; then
        eval "$($_brew shellenv)"
        break
    fi
done
unset _brew
