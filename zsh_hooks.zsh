#!/usr/bin/env zsh

autoload -Uz add-zsh-hook

function _title_precmd {
  # Put the full directory path in the title bar:
  print -rn -- $'\e]2;'"${PWD}"$'\a'

  # Put the parentdir/currentdir in the tab
  print -rn -- $'\e]1;'"${PWD:h:t}/${PWD:t}"$'\a'
}

function _title_preexec {
  # Put the currentdir:command in the tab ($1 is the command line)
  print -rn -- $'\e]1; '"${PWD:t}:${1//[[:cntrl:]]/ }"$' \a'
}

add-zsh-hook precmd _title_precmd
add-zsh-hook preexec _title_preexec
