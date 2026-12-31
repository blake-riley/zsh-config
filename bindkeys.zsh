#!/usr/bin/env zsh

#------ fzf ----------- -----------------------#
if [[ -d ${HOMEBREW_PREFIX}/opt/fzf/shell ]]; then
	source ${HOMEBREW_PREFIX}/opt/fzf/shell/completion.zsh
	source ${HOMEBREW_PREFIX}/opt/fzf/shell/key-bindings.zsh
fi

#------ magic-enter --- -----------------------#
# Empty Enter shows `git status` (function in functions.zsh)
zle -N magic-enter
bindkey "^M" magic-enter
