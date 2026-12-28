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
##--- fzf Fuzzy finder
() {
	if exist fzf; then
		local fzf_executable="$(readlink -f $(which fzf))"
		local fzf_prefix="${fzf_executable%/bin/fzf}"
		if [[ ! "$PATH" == *${fzf_prefix}/bin* ]]; then
			if [ -d "${fzf_prefix}" ]; then
				# export PATH="${PATH:+${PATH}:}${fzf_prefix}/bin"
				[[ $- == *i* ]] && source "${fzf_prefix}/shell/completion.zsh" 2> /dev/null
				source "${fzf_prefix}/shell/key-bindings.zsh"
			fi
		fi
	fi
}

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
