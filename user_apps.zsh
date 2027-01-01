#!/usr/bin/env zsh
# Interactive tool integration (terminal only).

export GPG_TTY=${TTY}

#------ DIRENV -------- -----------------------#
# The hook is cached under direnv's versioned Cellar path, so upgrades refresh it
if (( $+commands[direnv] )); then
	() {
		local bin=${commands[direnv]:A}
		local cache="${XDG_CACHE_HOME:-${HOME}/.cache}/zsh/hook${bin//\//-}.zsh"
		if [[ ! -s ${cache} ]]; then
			mkdir -p ${cache:h}
			${bin} hook zsh >| ${cache}.$$ && mv -f ${cache}.$$ ${cache}
		fi
		source ${cache}
	}
fi
