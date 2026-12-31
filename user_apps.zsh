#!/usr/bin/env zsh
# Interactive tool integration (terminal only).

export GPG_TTY=${TTY}

#------ DIRENV -------- -----------------------#
# ${commands[x]:A} is the versioned Cellar path, so upgrades refresh the cache
(( $+commands[direnv] )) && _evalcache ${commands[direnv]:A} hook zsh
