#!/bin/zsh -f

# archey-osx 1.6.1-orange (https://github.com/obihann/archey-osx/)
#
# Rewritten in zsh: this runs on every new terminal, so it uses builtins where
# it can instead of starting a process for each value.

setopt extended_glob  # for the ## patterns below

# Get the command line options
opt_nocolor=f
opt_force_color=f
opt_orange_color=f
opt_offline=f
opt_localip=f
opt_packager=f
opt_logo=f
for arg in "$@"; do
  case ${arg} in
    -p|--packager) opt_packager=t ;;
    -b|--nocolor)  opt_nocolor=t ;;
    -c|--color)    opt_nocolor=f opt_force_color=t ;;
    --orange)      opt_nocolor=f opt_force_color=t opt_orange_color=t ;;
    -o|--offline)  opt_offline=t ;;
    -l|--localip)  opt_localip=t ;;
    --logo)        opt_logo=t ;;
    -h|--help)
      print "Archey OS X 1.6.1

Usage: $0 [options]

  -p --packager  Show the number of installed Homebrew formulae.
  -b --nocolor   Turn color off.
  -c --color     Force the color on (overrides --nocolor).
     --orange    Make the apple logo appear orange (overrides --nocolor).
  -o --offline   Disable the IP address check.
  -l --localip   Show local IP address
     --logo      Show only the logo, without any values."
      exit 0
      ;;
    *)
      print -u2 "Unknown argument: ${arg}\nFor help, use: $0 --help"
      exit 1
      ;;
  esac
done

cache=${XDG_CACHE_HOME:-${HOME}/.cache}

# Set up colors if:
# * stdout is a tty
# * the user hasn't turned it off
# * or if we're forcing color
if [[ ( -t 1 && ${opt_nocolor} = f ) || ${opt_force_color} = t ]]; then
  if [[ ${opt_orange_color} = t ]]; then
    RED=$'\e[38;5;166m' GREEN=$RED YELLOW=$RED BLUE=$RED PURPLE=$RED
  else
    RED=$'\e[31m' GREEN=$'\e[32m' YELLOW=$'\e[33m' BLUE=$'\e[34m' PURPLE=$'\e[35m'
  fi
  textColor=$'\e[36m'
  normal=$'\e(B\e[m'
fi

# Print the logo, with whatever is in fieldlist beside it
draw() {
logofile=${ARCHEY_LOGO_FILE:-"${HOME}/.config/archey-logo"}
if [[ -e ${logofile} ]]; then
  setopt KSH_ARRAYS  # logo files count fields from 0, as in bash
  source "${logofile}"
else
  # The ${foo#  } is a cheat: it strips nothing, but pads every name to the same
  # width, so the logo lines up here as it does on screen
  print -r -- "
${GREEN#  }                 ###               ${fieldlist[1]}
${GREEN#  }               ####                ${fieldlist[2]}
${GREEN#  }               ###                 ${fieldlist[3]}
${GREEN#  }       #######    #######          ${fieldlist[4]}
${YELLOW# }     ######################        ${fieldlist[5]}
${YELLOW# }    #####################          ${fieldlist[6]}
${RED#    }    ####################           ${fieldlist[7]}
${RED#    }    ####################           ${fieldlist[8]}
${RED#    }    #####################          ${fieldlist[9]}
${PURPLE# }     ######################        ${fieldlist[10]}
${PURPLE# }      ####################         ${fieldlist[11]}
${BLUE#   }        ################           ${fieldlist[12]}
${BLUE#   }         ####     #####            ${fieldlist[13]}
${normal}
"
  fi
}

# Just the logo, to hold the banner's place while the values are gathered
if [[ ${opt_logo} = t ]]; then
  draw
  exit 0
fi

# System Variables
user=${USER}
hostname=${HOST%.local}

# Public v4 and v6 addresses, shown with their age. Lookups don't delay the
# prompt, so the 5-minute cache is only there to be kind to OpenDNS. An old or
# missing one is looked up without waiting: by the calling shell, which
# rewrites the line in place (ARCHEY_BACKFILL, see banner_ip.zsh beside this), or else in
# the background for next time. An empty cache file means "no address".
typeset -A shown stale
if [[ ${opt_offline} = f ]]; then
  zmodload -F zsh/stat b:zstat
  zmodload zsh/datetime
  for v type in 4 A 6 AAAA; do
    file=${cache}/archey-ipv${v}
    fresh=( ${file}(Nms-300) )
    address=
    [[ -s ${file} ]] && address="$(<${file})"
    if [[ -n ${address} ]]; then
      zstat -A mtime +mtime ${file}
      age=$(( EPOCHSECONDS - mtime[1] ))
      if (( age < 3600 )); then age="$(( age / 60 ))m"
      elif (( age < 86400 )); then age="$(( age / 3600 ))h"
      else age="$(( age / 86400 ))d"
      fi
      shown[$v]="${address} (${age} old)"
    fi
    (( $#fresh )) && continue
    if [[ -n ${ARCHEY_BACKFILL} ]]; then
      # an address known to be missing is retried without reserving a line
      [[ -e ${file} && -z ${address} ]] || : ${shown[$v]:=looking up...}
      stale[$v]=${type}
    else
      # dig prints its errors on stdout, so only save the reply if it succeeded
      { reply=$(dig -${v} -p 443 +time=3 +tries=1 +short myip.opendns.com ${type} @resolver1.opendns.com) &&
          print -r -- ${reply} >| ${file} } </dev/null &>/dev/null &!
    fi
  done
fi

if [[ ${opt_localip} = t ]]; then
  # Get the interface used for the default route, then its address
  route=( ${=$(route -n get 0.0.0.0 2>/dev/null)} )
  adapter=${route[${route[(i)interface:]}+1]}
  [[ -n ${adapter} ]] && localip=$(ipconfig getifaddr ${adapter})
fi

plist="$(</System/Library/CoreServices/SystemVersion.plist)"
product=${${plist#*<key>ProductName</key>*<string>}%%</string>*}
version=${${plist#*<key>ProductVersion</key>*<string>}%%</string>*}
distro="${product} ${version}"
kernel=Darwin
uptime=${${"$(uptime 2>/dev/null)"#*up[[:space:]]##}%,[[:space:]]#[0-9]## user*}
terminal="${TERM} ${TERM_PROGRAM//_/ }"

sysinfo=( "${(@f)$(sysctl -n machdep.cpu.brand_string hw.memsize)}" )
# removes (R) and (TM) from the CPU name so it fits in a standard 80 window
cpu=${${(j: :)${=sysinfo[1]}}//\([A-Z](|[A-Z])\)/}
ram="$(( sysinfo[2] / 1024 ** 3 )) GB"

disk=( ${=${(M)${(f)"$(df -h /System/Volumes/Data 2>/dev/null)"}:#*/Volumes/Data}} )
(( $#disk )) && disk="${disk[5]}, ${disk[4]} avail"

typeset -A cap
for line in ${(f)"$(ioreg -c AppleSmartBattery -r)"}; do
  words=( ${=line} )
  [[ ${words[1]} == *Capacity* ]] && cap[${words[1]//\"/}]=${words[3]}
done
max=${cap[MaxCapacity]:-0}
(( max > 0 )) && battery=$(printf '%.2f' $(( 100.0 * ${cap[CurrentCapacity]:-0} / max )))

if [[ ${opt_packager} = t ]]; then
  kegs=( ${HOMEBREW_PREFIX:-/opt/homebrew}/Cellar/*(N) )
  packages=$#kegs
fi

fieldlist=()
field() { fieldlist+=( "${textColor}${(r:9:)1}${normal} ${2}${normal}" ) }
field User:     "${user}"
field Hostname: "${hostname}"
field Distro:   "${distro} | ${kernel}"
field Uptime:   "${uptime}"
field Shell:    "${SHELL}"
field Terminal: "${terminal}"
(( packages )) && field Packages: ${packages}
field CPU:      "${cpu}"
field Memory:   "${ram}"
(( $#disk )) && field Disk: "${disk}"
[[ -n ${battery} ]] && field Battery: "${battery}%"
typeset -A position
for v in 4 6; do
  [[ -n ${shown[$v]} ]] || continue
  field IPv${v}: "${shown[$v]}"
  position[$v]=$#fieldlist
done
[[ ${opt_localip} = t ]] && field "Local IP:" "${localip}"

draw

# Tell the calling shell (on fd 3) what to look up, and how many lines above the
# end of the banner each field is (0: no line to rewrite). A custom logo puts
# the fields elsewhere, so there is nothing to report.
if [[ ! -e ${logofile} ]]; then
  for v type in ${(kv)stale}; do
    k=${position[$v]:-0}
    print -u3 "$v $type $(( k && k <= 13 ? 16 - k : 999 ))"
  done
fi
