#!/usr/bin/env zsh

#--- Completion functions: all fpath changes must come before compinit
typeset -U fpath
fpath=(
	${HOME}/.zsh/zsh-completions                        # personal completions (first match wins)
	${HOMEBREW_PREFIX}/share/zsh/site-functions(N-/)    # installed by Homebrew formulae
	${HOMEBREW_PREFIX}/share/zsh-completions(N-/)       # the zsh-completions formula
	$fpath                                              # existing entries, incl. zsh's own functions
	${HOME}/.orbstack/shell/completions/zsh(N-/)        # OrbStack
)

#----- fzf completion - -----------------------#
[ -f "${HOMEBREW_PREFIX}/opt/fzf/shell/completion.zsh" ] && source "${HOMEBREW_PREFIX}/opt/fzf/shell/completion.zsh"

#----- completion ----- -----------------------#
zstyle ':completion:*' completer _expand _complete _ignored _correct _approximate
zstyle ':completion:*' matcher-list '' 'm:{[:lower:]}={[:upper:]}' 'r:|[._-]=* r:|=*'
zstyle :compinstall filename '$HOME/.zshrc'

zstyle ':completion:*:default' list-prompt '%S%M matches%s'  # Don't prompt for a huge list, page it!
zstyle ':completion:*:default' menu 'select=0'               # Don't prompt for a huge list, menu it!

zstyle ':completion:*:approximate:*' max-errors 'reply=(  $((  ($#PREFIX+$#SUFFIX)/3  ))  )' # more errors allowed for large words and fewer for small words

zstyle ':completion:*:corrections' format '%B%d (errors %e)%b' # Errors format

expand-or-complete-with-dots() {  # Fix for slow prompts
  echo -n "\e[31m......\e[0m"
  zle expand-or-complete
  zle redisplay
}
zle -N expand-or-complete-with-dots
bindkey "^I" expand-or-complete-with-dots

#----- zsh modules ---- -----------------------#
# Full check once a day; otherwise trust the dump (-C). After installing new
# completions, run `rm ~/.zcompdump` to pick them up immediately.
autoload -Uz compinit
() {
	local dump="${ZDOTDIR:-${HOME}}/.zcompdump"
	local -a fresh=( ${dump}(Nmh-24) )
	if (( $#fresh )); then
		compinit -C -d $dump
	else
		compinit -d $dump && touch $dump
	fi
}
