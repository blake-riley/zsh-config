#!/usr/bin/env zsh
# Interactive tool integration (terminal only).

export GPG_TTY=${TTY}

#------ HELPERS ------- -----------------------#
# _lazy_init <name> <command...>: define <name> as a stub that loads its real
# shell integration the first time it is called.
# The stub runs `eval` itself instead of using _evalcache, because it must not
# depend on any helper: agent shells (Claude Code) copy functions from a
# snapshot that leaves out names starting with `_`. The price is running the
# init command on the first call in each shell.
function _lazy_init {
	local name=$1; shift
	functions[$name]="
		unfunction $name
		local saved_path=\$PATH
		eval \"\$(${(j: :)${(q)@}})\"
		PATH=\$saved_path  # exports.zsh owns PATH order
		$name \"\$@\""
}

# _rehash_stale <name>: refresh a version manager's shims in the background,
# at most every 6 hours
function _rehash_stale {
	local stamp="${XDG_CACHE_HOME:-${HOME}/.cache}/last-$1-rehash"
	local -a fresh=( ${stamp}(Nmh-6) )
	(( $#fresh )) && return
	{ command $1 rehash && touch $stamp } </dev/null &>/dev/null &!
}

#------ SECRETS ------- -----------------------#
# Decrypted per call, so they aren't in the environment of every process
if (( $+commands[ejson] && $+commands[jq] )); then
	function brew {
		HOMEBREW_GITHUB_API_TOKEN="$(get_secret ${ZSH_SECRETS_FILE} HOMEBREW_GITHUB_API_TOKEN)" command brew "$@"
	}
	function ,update-paperpile-library {
		PAPERPILE_LIBRARY_ADDRESS="$(get_secret ${ZSH_SECRETS_FILE} PAPERPILE_LIBRARY_ADDRESS)" command ,update-paperpile-library "$@"
	}
fi

#------ DIRENV -------- -----------------------#
# ${commands[x]:A} is the versioned Cellar path, so upgrades refresh the cache
(( $+commands[direnv] )) && _evalcache ${commands[direnv]:A} hook zsh

#------ LANGUAGES ----- -----------------------#
##--- Ruby
if (( $+commands[rbenv] )); then
	_lazy_init rbenv ${commands[rbenv]} init --no-rehash - zsh
	_rehash_stale rbenv
fi
##--- Python: pyenv (legacy: delete this block once moved to uv)
if (( $+commands[pyenv] )); then
	_lazy_init pyenv ${commands[pyenv]} init --path --no-rehash - zsh
	_rehash_stale pyenv
fi
##--- Python: micromamba
if [[ -n ${MAMBA_EXE} ]]; then
	_lazy_init micromamba ${MAMBA_EXE} shell hook --shell zsh --root-prefix ${MAMBA_ROOT_PREFIX}
fi
