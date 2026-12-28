#!/usr/bin/env zsh

[[ -d ${HOMEBREW_PREFIX}/opt/fzf ]] && source "${HOMEBREW_PREFIX}/opt/fzf/shell/key-bindings.zsh"

#------ magic-enter --- -----------------------#
# Empty Enter shows `git status` (function in functions.zsh)
zle -N magic-enter
bindkey "^M" magic-enter
