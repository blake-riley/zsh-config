#!/usr/bin/env zsh
# System summary above the first prompt (terminal only, macOS only).
# banner_start draws the logo, then runs archey in the background while the rest
# of .zshrc loads; banner_show fills in the values at the end.

[[ ${OSTYPE} == darwin* && ${TERM_PROGRAM} != vscode ]] || {
	function banner_start banner_show { : }
	return 0
}

source ${ZSH_HOME}/archey-osx/banner_ip.zsh

function banner_start {
	# Show the logo straight away, so that instant prompt is drawn below it and
	# the prompt doesn't move when banner_show fills in the values
	# Only with instant prompt: without it, a startup message would be printed
	# straight under the logo, and the banner would then be drawn out of place.
	typeset -g _banner_rows=0
	local instant=${XDG_CACHE_HOME:-${HOME}/.cache}/p10k-instant-prompt-${(%):-%n}.zsh
	if [[ -r ${instant} ]] && (( LINES >= 24 && COLUMNS >= 80 )); then
		local logo="$(${ZSH_HOME}/archey-osx/archey.sh --orange --logo; print .)"
		logo=${logo%.}  # $(...) would otherwise drop the trailing blank lines
		_banner_rows=$(( ${#logo} - ${#logo//$'\n'} ))
		print -rn -- ${logo}
	fi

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
	# Draw over the logo. Messages printed since are held back by instant prompt
	# and appear below the logo, so go up past them too, then return below them.
	# (Only new lines count: iTerm2's shell integration prints escape codes.)
	local held= below=0
	[[ -r ${__p9k_instant_prompt_output-} ]] &&
		IFS= read -r -d '' held < ${__p9k_instant_prompt_output}
	() {
		setopt localoptions extendedglob
		local line
		local -a lines
		held=${held//$'\e'(\[[0-9;?]#[a-zA-Z]|\][^$'\a']#$'\a')/}
		lines=( "${(@ps:\n:)held}" )
		lines[-1]=()  # the cursor's line: not a whole one
		for line in "${lines[@]}"; do
			(( below += 1 + (${#line} ? ${#line} - 1 : 0) / COLUMNS ))  # wrapped
		done
	}
	if (( _banner_rows && _banner_rows + below < LINES )); then
		print -rn -- $'\e['$(( _banner_rows + below ))A
	else
		below=0
	fi
	unset _banner_rows
	print -rn -- "${out%%$'\0'*}"
	(( below )) && print -rn -- $'\e['${below}B
	ipfill_start "${out#*$'\0'}" ${below}
}
