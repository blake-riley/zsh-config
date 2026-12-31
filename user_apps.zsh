#!/usr/bin/env zsh

#------ SECURITY ------ -----------------------#
#--- ejson secrets
export EJSON_KEYDIR="${HOME}/.local/share/ejson"
export ZSH_SECRETS_FILE="${HOME}/.zsh/.secrets.ejson"

# Decrypted per call, so they aren't in the environment of every process
if (( $+commands[ejson] && $+commands[jq] )); then
	function brew {
		HOMEBREW_GITHUB_API_TOKEN="$(get_secret ${ZSH_SECRETS_FILE} HOMEBREW_GITHUB_API_TOKEN)" command brew "$@"
	}
	function ,update-paperpile-library {
		PAPERPILE_LIBRARY_ADDRESS="$(get_secret ${ZSH_SECRETS_FILE} PAPERPILE_LIBRARY_ADDRESS)" command ,update-paperpile-library "$@"
	}
fi

#------ APPS ---------- -----------------------#
##--- APBS
[[ -d /Applications/APBS.app ]] && export PATH="${PATH}:/Applications/APBS.app/Contents/MacOS"
##--- Amber
if [[ -d ${HOME}/opt/ambertools22 ]]; then
	export AMBERHOME="${HOME}/opt/ambertools22/amber22"
	export CPPTRAJHOME="${HOME}/opt/ambertools22/amber22_src/AmberTools/src/cpptraj"
	export PATH="${AMBERHOME}/bin:${PATH}"
fi
##--- Gromacs
# source /usr/local/share/gromacs/GMXRC.bash
##--- Rosetta
[[ -d ${HOMEBREW_PREFIX}/opt/rosetta/database ]] && export ROSETTA3_DB="${HOMEBREW_PREFIX}/opt/rosetta/database"
##--- CCP4
# source /Applications/ccp4-7.1/bin/ccp4.setup-sh
##--- Phenix
# source /Applications/phenix-1.19.2-4158/phenix_env.sh
##--- XDS
[[ -d /opt/xds ]] && export PATH="${PATH}:/opt/xds/bin"

##--- Kubernetes (arkade k3s)
export PATH="${PATH}:${HOME}/.arkade/bin"

##--- TeX fix
#eval `/usr/libexec/path_helper -s`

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
if [[ -x ${MAMBA_EXE} ]]; then
	_lazy_init micromamba ${MAMBA_EXE} shell hook --shell zsh --root-prefix ${MAMBA_ROOT_PREFIX}
fi
