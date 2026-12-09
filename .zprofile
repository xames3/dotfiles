#!/usr/bin/env zsh
#
# Author: Akshay Mestry <xa@mes3.dev>
# Created on: 21 January, 2021
# Last updated on: 25 October, 2026
#
# This file contains the zsh login shell setup. It loads `shell/common` before
# `.zshrc` runs.

[[ -r "${${(%):-%x}:A:h}/shell/common" ]] \
    && . "${${(%):-%x}:A:h}/shell/common"
