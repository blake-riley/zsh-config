#!/usr/bin/env zsh

# Keep only the first copy of each PATH entry: a nested shell inherits PATH and
# would otherwise add the shim directories (and others) a second time
typeset -U path PATH

#------ SECURITY ------ -----------------------#
export GPG_TTY="$(tty)"

#------ COMPILING ----- -----------------------#
# export ARCHFLAGS='-arch x86_64'

#------ EDITING ------- -----------------------#
export EDITOR=vim

#------ VIRTUAL MACHINES ----------------------#
##--- Docker ---
export PATH="${HOME}/.docker/bin:${PATH}"
##--- OrbStack ---
export PATH="${PATH}:${HOME}/.orbstack/bin"

#------ PACKAGE MANAGER -----------------------#
export PATH="${HOME}/bin:${PATH}"  # personal apps
export PATH="${HOME}/.iterm2/bin:${PATH}"  # iterm2_shell_integrations

# Homebrew path
export PATH="${HOMEBREW_PREFIX}/bin:${HOMEBREW_PREFIX}/sbin:$PATH"

# export HOMEBREW_BUILD_FROM_SOURCE=1
case ${HOST} in
	*Tangor*)	unset HOMEBREW_CASK_OPTS ;;
	*)		export HOMEBREW_CASK_OPTS="--appdir=${HOME}/Applications" ;;
esac

#------ DIRENV -----------------------#
if exist direnv; then
	_evalcache direnv hook zsh
fi

#------ LANGUAGES ----- -----------------------#
##--- Android ---
[[ -d ${HOME}/Library/Android/sdk ]] && export ANDROID_HOME="${HOME}/Library/Android/sdk"

##--- Ruby ---
# ruby<2.4 is not compatible with openssl@1.1 (https://github.com/rbenv/ruby-build/issues/1353#issuecomment-573414540)
#   We're well past that now, so I'm leaving this here as a historical artefact.
#   export RUBY_CONFIGURE_OPTS="--with-openssl-dir=$(brew --prefix)/opt/openssl@1.0"
[[ -d ${HOME}/.rbenv/shims ]] && export PATH="${HOME}/.rbenv/shims:${PATH}"

##--- Rust ---
export PATH="${HOME}/.cargo/bin:${PATH}"

##--- Haskell ---
#export PATH="${HOME}/.cabal/bin:${PATH}"  # Haskell

##--- Perl ---
#export PERL5LIB="${HOME}/perl5/lib/perl5${PERL5LIB+:}${PERL5LIB}"
#export PERL_LOCAL_LIB_ROOT="${HOME}/perl5${PERL_LOCAL_LIB_ROOT+:}${PERL_LOCAL_LIB_ROOT}"
#export PERL_MB_OPT="--install_base \"${HOME}/perl5\""
#export PERL_MM_OPT="INSTALL_BASE=${HOME}/perl5"
#export PATH="${HOME}/perl5/bin${PATH+:}${PATH}"

##--- Python ---
###-- pyenv
export PYENV_ROOT="${HOME}/.pyenv"
[[ -d ${PYENV_ROOT}/shims ]] && export PATH="${PYENV_ROOT}/shims:${PATH}"

###-- mamba
# >>> mamba initialize >>>
if [[ -n ${HOMEBREW_PREFIX} ]]; then
	export MAMBA_EXE="${HOMEBREW_PREFIX}/opt/micromamba/bin/micromamba";
	export MAMBA_ROOT_PREFIX="${HOME}/.micromamba";
fi

###-- pipenv
export PIPENV_PYTHON="${PYENV_ROOT}/shims/python"

###-- pipx
export PATH="${HOME}/.local/bin:${PATH}"  # pipx

#----- LMSTUDIO ----- -----------------------#
export PATH="${PATH}:${HOME}/.lmstudio/bin"
