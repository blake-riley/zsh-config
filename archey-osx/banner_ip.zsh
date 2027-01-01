# Back-fill public IP addresses into the archey banner once the prompt is up.
# Terminal only. archey.sh reports which lines are out of date; the lookups run
# in the background and each line is rewritten in place when its reply arrives.

typeset -gA _ipfill_type _ipfill_row
typeset -g _ipfill_screen=1 _ipfill_prompts=0 _ipfill_size=
typeset -g _ipfill_below=0 _ipfill_direnv=

# The banner can only be rewritten while it is still where it was drawn
function _ipfill_moved { _ipfill_screen=0 }
function _ipfill_precmd { (( ++_ipfill_prompts > 1 )) && _ipfill_screen=0 }
function _ipfill_clear { _ipfill_screen=0; zle .clear-screen }

# Rows are counted up from the prompt, so lines printed in between must be known.
# direnv and gitstatus print at the first prompt, where they can't be counted:
# then the lines on screen are left alone, and only the cache is updated.

# ipfill_start <rows> <below>: one "<4|6> <A|AAAA> <lines above the end of the
# banner>" per line of <rows>; <below> lines separate the banner from the prompt
function ipfill_start {
	local v type row fd
	[[ -n $1 ]] || return 0
	autoload -Uz add-zsh-hook
	add-zsh-hook preexec _ipfill_moved
	add-zsh-hook precmd _ipfill_precmd
	zle -N clear-screen _ipfill_clear
	zle -N _ipfill_read
	_ipfill_size="${LINES}x${COLUMNS}"
	_ipfill_below=${2:-0}
	_ipfill_direnv="${DIRENV_DIFF-}:${DIRENV_WATCHES-}"
	# p10k announces that it is downloading gitstatusd, if it isn't there yet
	local -a gitstatusd=(
		${GITSTATUS_CACHE_DIR:-${XDG_CACHE_HOME:-${HOME}/.cache}/gitstatus}/gitstatusd-*(N)
		${ZSH_HOME}/powerlevel10k/gitstatus/usrbin/gitstatusd*(N)
	)
	(( $#gitstatusd )) || _ipfill_screen=0

	for v type row in ${=1}; do
		# Port 443: some networks intercept DNS on port 53
		fd=  # NO_CLOBBER refuses to reuse a variable that names an open descriptor
		exec {fd}< <(dig -$v -p 443 +time=3 +tries=1 +short myip.opendns.com $type @resolver1.opendns.com 2>/dev/null; print "status $?")
		_ipfill_type[$fd]=$v _ipfill_row[$fd]=$row
		zle -F -w $fd _ipfill_read  # -w: a widget, so it can see the cursor
	done
}

function _ipfill_read {
	setopt localoptions extendedglob
	local fd=$1 line
	local -a reply_lines
	while IFS= read -r -u $fd line; do reply_lines+=( $line ); done
	zle -F $fd
	exec {fd}<&-

	local v=${_ipfill_type[$fd]} row=${_ipfill_row[$fd]} address= text
	local cache="${XDG_CACHE_HOME:-${HOME}/.cache}/archey-ipv$v"
	[[ ${reply_lines[-1]} == 'status 0' && ${#reply_lines} == 2 && ${reply_lines[1]} == [0-9a-fA-F.:]## ]] &&
		address=${reply_lines[1]}

	if [[ -n $address ]]; then
		print -r -- $address >| $cache
		text=$address
	elif [[ ! -s $cache ]]; then
		print >| $cache  # no address: don't ask again for 5 minutes
		text=unavailable
	else
		return  # keep showing the old address and its age
	fi

	# Rows from the cursor up to the banner line. BUFFERLINES covers what is being
	# typed, not the prompt's earlier lines (one per "newline" in Powerlevel10k).
	local -a breaks=( ${(M)POWERLEVEL9K_LEFT_PROMPT_ELEMENTS:#newline} )
	local up=$(( row + _ipfill_below + BUFFERLINES - 1 + $#breaks ))
	[[ "${DIRENV_DIFF-}:${DIRENV_WATCHES-}" == "${_ipfill_direnv}" ]] || return  # it printed
	(( _ipfill_screen && up < LINES && COLUMNS >= 80 && 45 + $#text < COLUMNS )) || return
	[[ ${_ipfill_size} == "${LINES}x${COLUMNS}" && $CURSOR == $#BUFFER ]] || return
	# save cursor, move up, go to column 36, rewrite the field, restore cursor
	print -rn -- $'\e7\e['${up}$'A\r\e[35C\e[36mIPv'${v}$':    \e(B\e[m '${text}$'\e[K\e8' >$TTY
}
