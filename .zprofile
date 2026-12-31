# Blake Riley
# .zprofile -- login shells: environment only (inherited by every child process)
#
# Runs after /etc/zprofile, whose path_helper reorders PATH, so PATH is set here
# and not in .zshenv. Nothing here should print, or need a terminal.

source "${ZSH_HOME:-${HOME}/.zsh}/exports.zsh"
