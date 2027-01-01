#!/usr/bin/env zsh

# Compile the large startup files. zsh uses foo.zwc only while it is newer than
# foo, so an edit is never hidden. Runs in the background from .zshrc.
function zsh_recompile {
  local f
  for f in ${ZSH_HOME}/powerlevel10k.custom.zsh \
           ${ZSH_HOME}/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
           ${ZSH_HOME}/plugins/zsh-syntax-highlighting/highlighters/main/main-highlighter.zsh \
           ${ZDOTDIR:-${HOME}}/.zcompdump; do
    [[ ! -f $f || $f.zwc -nt $f ]] && continue
    # -U: don't expand aliases. Rename into place, so no shell reads half a file.
    zcompile -U $f.$$.zwc $f && mv -f $f.$$.zwc $f.zwc
  done
}

function gitignoreio() {
  # From https://docs.gitignore.io/install/command-line
  curl -sLw "\n" https://www.toptal.com/developers/gitignore/api/$@ ;
}

function extract {
  echo Extracting $1 ...
  if [ -f $1 ] ; then
      case $1 in
          *.tar.bz2)   tar xjf $1  ;;
          *.tar.gz)    tar xzf $1  ;;
          *.bz2)       bunzip2 $1  ;;
          *.rar)       unrar x $1    ;;
          *.gz)        gunzip $1   ;;
          *.tar)       tar xf $1   ;;
          *.tbz2)      tar xjf $1  ;;
          *.tgz)       tar xzf $1  ;;
          *.zip)       unzip $1   ;;
          *.Z)         uncompress $1  ;;
          *.7z)        7z x $1  ;;
          *.ab)        ( printf "\x1f\x8b\x08\x00\x00\x00\x00\x00" ; tail -c +25 $1 ) |  tar xvzf - ;;
          *)        echo "'$1' cannot be extracted via extract()" ;;
      esac
  else
      echo "'$1' is not a valid file"
  fi
}

function pg_start {
  /usr/local/bin/pg_ctl -D /usr/local/var/postgres -l /usr/local/var/postgres/server.log start
}

function pg_stop {
  /usr/local/bin/pg_ctl -D /usr/local/var/postgres stop -s -m fast
}

function mysql_start {
  mysql.server start
}

function mysql_stop {
  mysql.server stop
}

function ss {
  if [ -e script/server ]; then
    script/server $@
  else
    script/rails server $@
  fi
}

# function sc {
#   if [ -e script/console ]; then
#     script/console $@
#   else
#     script/rails console $@
#   fi
# }

function fix_airplay {
  sudo kill `ps -ax | grep 'coreaudiod' | grep 'sbin' |awk '{print $1}'`
}

function exist () {
  command -v $1 1>/dev/null 2>&1
}  # POSIX standard
function exists () {
  which $1 &> /dev/null
}  # works for zsh, csh

# For managing jq and ejson for storing secrets
function add_secret() {
    print_usage() {
        echo "Usage: add_secret <secret_file> <key> <value>";
    }
    if ! (( $# == 3 )); then
        print_usage;
        return 1;
    fi
    if ! [ -w $1 ]; then
        print_usage;
        echo "secret_file $1 does not exist, or is not writeable"
        return 1;
    fi
    if ( ! exists sponge ); then echo "Please install the 'sponge' executable."; return 1; fi
    if ( ! exists jq ); then echo "Please install the 'jq' command-line JSON processor."; return 1; fi

    # Attempt first --- will print the stderr if jq fails, then bail
    cat $1 | jq '. += {"'"${2:q}"'": "'"${3:q}"'"}' > /dev/null
    errval=$?
    if [ $errval -ne 0 ]; then return $errval; fi

    # Commit to it.
    cat $1 | jq '. += {"'"${2:q}"'": "'"${3:q}"'"}' | sponge $1
    echo "Wrote secret to $1. Remember to encrypt before commit!"
    echo "> ejson encrypt $1"
}

function get_secret() {
    print_usage() {
        echo "Usage: get_secret <secret_file> <key>";
    }
    if ! (( $# == 2 )); then
        print_usage;
        return 1;
    fi
    if ! [ -r $1 ]; then
        print_usage;
        echo "secret_file $1 does not exist, or is not readable"
        return 1;
    fi
    if ( ! exists jq ); then echo "Please install the 'jq' command-line JSON processor."; return 1; fi
    if ( ! exists ejson ); then echo "Please install the 'ejson' executable for secret-management."; return 1; fi

    ejson decrypt $1 | jq -r '.'"${2}"    
}
