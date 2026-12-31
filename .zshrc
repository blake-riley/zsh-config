# Blake Riley
# .zshrc -- interactive shells
#
# (hattip: https://github.com/spicycode/ze-best-zsh-config)
# (hattip: http://zanshin.net/2013/02/02/zsh-configuration-from-the-ground-up/)
#
# What goes where:
#   .zshenv    every shell, including scripts: keep tiny
#   .zprofile  login shells: PATH & environment (via exports.zsh)
#   .zshrc     interactive shells: options, aliases, completion, keys, prompt
#
# Keep startup fast: no `$(brew --prefix)` (use $HOMEBREW_PREFIX), no `uname`
# (use $OSTYPE), and test for commands with `(( $+commands[foo] ))`.

: ${ZSH_HOME:=${HOME}/.zsh}

# Environment normally comes from .zprofile; cover non-login shells without it.
[[ -n ${ZSH_EXPORTS_LOADED} ]] || source ${ZSH_HOME}/exports.zsh

#----- all interactive shells -----------------#
source ${ZSH_HOME}/functions.zsh
source ${ZSH_HOME}/setopt.zsh
source ${ZSH_HOME}/history.zsh
source ${ZSH_HOME}/colors.zsh
source ${ZSH_HOME}/aliases.zsh
source ${ZSH_HOME}/tools.zsh           # pyenv, rbenv, micromamba, brew: agents use these
[[ -f ${ZSH_HOME}/servers.zsh ]] && source ${ZSH_HOME}/servers.zsh
autoload -Uz zcalc

# Everything below is for a person at a terminal. Agents, editors and scripts
# that load this file without one stop here.
[[ -t 1 && ${TERM} != dumb ]] || return 0

#----- terminal only: order matters -----------#
setopt NO_CLOBBER                      # Don't allow > to overwrite file (breaks agents)

# Powerlevel10k instant prompt. Nothing below may print or read from the console.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

source ${ZSH_HOME}/plugins/evalcache/evalcache.plugin.zsh
if [[ ${TERM_PROGRAM} == "iTerm.app" ]]; then
	source ${ZSH_HOME}/iterm2_shell_integration.zsh
fi
source ${ZSH_HOME}/editing.zsh         # selects the vi keymap: before any bindkey
source ${ZSH_HOME}/zsh-completion.zsh  # NB: this does compinit
source ${ZSH_HOME}/bindkeys.zsh        # fzf: wraps the Tab binding, so after completion
source ${ZSH_HOME}/user_apps.zsh
source ${ZSH_HOME}/zsh_hooks.zsh
source ${ZSH_HOME}/prompt.zsh
source ${ZSH_HOME}/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh  # must be last

#--- final commands --- ----------------#
case `uname` in
	Darwin)
		if [[ -v TERM_PROGRAM ]] && [[ ${TERM_PROGRAM} == "vscode" ]]
		then :
		else
			source ${ZSH_HOME}/archey-osx/banner_ip.zsh
			# the banner goes to stdout; fd 3 returns the addresses to look up
			{ rows=$(ARCHEY_BACKFILL=1 ${ZSH_HOME}/archey-osx/archey.sh --orange --packager --localip 3>&1 >&4) } 4>&1
			ipfill_start "${rows}"
			unset rows
		fi
	;;
esac
