#!/usr/bin/env zsh

#------ fzf ----------- -----------------------#
if [[ -d ${HOMEBREW_PREFIX}/opt/fzf/shell ]]; then
	source ${HOMEBREW_PREFIX}/opt/fzf/shell/completion.zsh
	source ${HOMEBREW_PREFIX}/opt/fzf/shell/key-bindings.zsh
fi

#------ magic-enter --- -----------------------#
# Empty Enter shows `git status`
# code from: https://github.com/ohmyzsh/ohmyzsh/blob/master/plugins/magic-enter/magic-enter.plugin.zsh
function magic-enter {
	if [[ -z $BUFFER ]]; then
		if git rev-parse --is-inside-work-tree &>/dev/null; then
			echo -ne '\n'
			git status
			echo -ne '\n\n'
		fi
		zle redisplay
	else
		zle accept-line
	fi
}
zle -N magic-enter
bindkey "^M" magic-enter
