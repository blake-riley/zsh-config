#!/usr/bin/env zsh

#---- prompt style ---- -----------------------#
setopt PROMPT_SUBST               # Do prompt command processing

#---- prompt style - powerlevel10k ---#
source ${ZSH_HOME}/powerlevel10k/powerlevel10k.zsh-theme
[[ ! -f ${ZSH_HOME}/powerlevel10k.custom.zsh ]] || source ${ZSH_HOME}/powerlevel10k.custom.zsh
