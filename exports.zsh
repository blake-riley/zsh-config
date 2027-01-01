#!/usr/bin/env zsh
# Environment variables and PATH. Sourced by .zprofile (or by .zshrc in a
# non-login shell with no inherited environment). Avoid running commands here.

export ZSH_EXPORTS_LOADED=1

#------ EDITING ------- -----------------------#
export EDITOR=vim

#------ PACKAGE MANAGER -----------------------#
if [[ -x /opt/homebrew/bin/brew ]]; then
	export HOMEBREW_PREFIX=/opt/homebrew   # Apple silicon
elif [[ -x /usr/local/bin/brew ]]; then
	export HOMEBREW_PREFIX=/usr/local      # Intel
fi
# export HOMEBREW_BUILD_FROM_SOURCE=1
case ${HOST} in
	*Tangor*)	unset HOMEBREW_CASK_OPTS ;;
	*)		    export HOMEBREW_CASK_OPTS="--appdir=${HOME}/Applications" ;;
esac

#------ PATH ---------- -----------------------#
# First entry wins. (N-/) drops directories that don't exist. -U keeps only the
# first copy of each entry, so nested shells don't add the shim directories (and
# others) a second time.
typeset -U path PATH
path=(
	# Language toolchains: ahead of Homebrew, so their versions win
	${HOMEBREW_PREFIX}/opt/rustup/bin(N-/)      # Rust: rustup proxies
	${HOME}/.cargo/bin(N-/)                     # Rust: cargo-installed tools
	${HOME}/.local/bin(N-/)                     # Python: uv tools & uv-managed pythons, pipx
	${HOME}/.pyenv/shims(N-/)                   # Python: pyenv
	${HOME}/.rbenv/shims(N-/)                   # Ruby
	${HOME}/opt/ambertools22/amber22/bin(N-/)   # Amber
	
	# Personal apps
	${HOME}/bin(N-/)                            # personal apps

	# Homebrew
	${HOMEBREW_PREFIX}/bin(N-/)
	${HOMEBREW_PREFIX}/sbin(N-/)

	# App helpers
	${HOME}/.iterm2/bin(N-/)                    # iterm2_shell_integrations
	${HOME}/.docker/bin(N-/)                    # Docker

	# Inherited: system directories from /etc/paths and /etc/paths.d
	$path

	# Extras: searched last, so they never shadow anything above
	${HOME}/.orbstack/bin(N-/)                  # OrbStack
	${HOME}/.arkade/bin(N-/)                    # Kubernetes (arkade k3s)
	${HOME}/.lmstudio/bin(N-/)                  # LM Studio
	/Applications/APBS.app/Contents/MacOS(N-/)  # APBS
	/opt/xds/bin(N-/)                           # XDS
)
export PATH

#------ SECRETS ------- -----------------------#
# Locations only: values are decrypted on use (see tools.zsh)
export EJSON_KEYDIR="${HOME}/.local/share/ejson"
export ZSH_SECRETS_FILE="${ZSH_HOME:-${HOME}/.zsh}/.secrets.ejson"

#------ LANGUAGES ----- -----------------------#
##--- Python: pyenv
if [[ -d ${HOME}/.pyenv ]]; then
	export PYENV_ROOT="${HOME}/.pyenv"
fi
##--- Python: uv (work machine: MAC + 10 characters)
[[ ${HOST} =~ '^MAC[A-Z0-9]{10}' ]] && export UV_SYSTEM_CERTS=true  # Fixes trusted-host issues with company proxy
##--- Python: micromamba
if [[ -x ${HOMEBREW_PREFIX}/opt/micromamba/bin/micromamba ]]; then
	export MAMBA_EXE="${HOMEBREW_PREFIX}/opt/micromamba/bin/micromamba"
	export MAMBA_ROOT_PREFIX="${HOME}/.micromamba"
fi
##--- Android
[[ -d ${HOME}/Library/Android/sdk ]] && export ANDROID_HOME="${HOME}/Library/Android/sdk"

#------ APPS ---------- -----------------------#
##--- Amber
if [[ -d ${HOME}/opt/ambertools22 ]]; then
	export AMBERHOME="${HOME}/opt/ambertools22/amber22"
	export CPPTRAJHOME="${HOME}/opt/ambertools22/amber22_src/AmberTools/src/cpptraj"
fi
##--- Rosetta
[[ -d ${HOMEBREW_PREFIX}/opt/rosetta/database ]] && export ROSETTA3_DB="${HOMEBREW_PREFIX}/opt/rosetta/database"

return 0  # don't leak a failed [[ ]] test as this file's status
