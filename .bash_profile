#!/usr/bin/env bash
#
# Author: Akshay Mestry <xa@mes3.dev>
# Created on: 13 December, 2020
# Last updated on: 25 October, 2026
#
# This file contains the bash login shell setup. A login shell (each new
# window or tab in macOS's `Terminal`) doesn't read `.bashrc` on its own, so
# this file sources it.

if [ -f ~/.bashrc ]; then
    source ~/.bashrc
fi
