#!/usr/bin/env zsh
# System summary above the first prompt (terminal only, macOS only).
# banner_start runs archey in the background while the rest of .zshrc loads;
# banner_show prints the result at the end, so it adds almost no time.

[[ ${OSTYPE} == darwin* && ${TERM_PROGRAM} != vscode ]] || {
	function banner_start banner_show { : }
	return 0
}

source ${ZSH_HOME}/archey-osx/banner_ip.zsh

function banner_start {
	# Sends the banner, a NUL, then the addresses to look up (archey's fd 3)
	exec {_banner_fd}< <(
		{ rows=$(ARCHEY_BACKFILL=1 ${ZSH_HOME}/archey-osx/archey.sh --orange --packager --localip 3>&1 >&4) } 4>&1 </dev/null
		print -rn -- $'\0'"${rows}"
	)
}

function banner_show {
	local out="$(<&${_banner_fd})"
	exec {_banner_fd}<&-
	unset _banner_fd
	print -rn -- "${out%%$'\0'*}"
	ipfill_start "${out#*$'\0'}"
}
