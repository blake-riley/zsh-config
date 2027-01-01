#!/usr/bin/env zsh
# Interactive tool integration (terminal only).

export GPG_TTY=${TTY}

#------ HOOKS --------- -----------------------#
# _source_cached <command> <args...>: source the command's shell hook, cached to
# skip running it in every shell. The file name has the resolved path, which for
# Homebrew includes the version; the age check covers upgrades made in place.
function _source_cached {
	local bin=${commands[$1]:A}; shift
	local cache="${XDG_CACHE_HOME:-${HOME}/.cache}/zsh/hook${bin//\//-}.zsh"
	if [[ ! -s ${cache} || ${bin} -nt ${cache} ]]; then
		mkdir -p ${cache:h}
		${bin} "$@" >| ${cache}.$$ && mv -f ${cache}.$$ ${cache}
	fi
	source ${cache}
}

##--- direnv
(( $+commands[direnv] )) && _source_cached direnv hook zsh
##--- zoxide: `z` and `zi` to jump to visited directories. Needs compinit first.
(( $+commands[zoxide] )) && _source_cached zoxide init zsh

return 0  # don't leak a failed test as this file's status
