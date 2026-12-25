# Extend user and root .bashrc using:
# . ~/.bashrc_addendum.sh

# check diff with:
# meld conf/bashrc_addendum.sh ~/.bashrc_addendum.sh
# sudo meld conf/bashrc_addendum.sh /root/.bashrc_addendum.sh

### Completion and Colorize

if [ "$(whoami)" != "root" ]; then
  PS1='${debian_chiroot:+($debian_chroot)}' # cspell:disable-line
  PS1=$PS1'\[\033[00;36m\]$(date +"%H:%M:%S") '
  PS1=$PS1'\[\033[00;32m\]\u@\h '
  PS1=$PS1'\[\033[01;34m\]\w'
  PS1=$PS1'\[\033[00;34m\]$(__git_ps1)'
  PS1=$PS1'\[\033[00m\] \$ '
else
  PS1='${debian_chiroot:+($debian_chroot)}' # cspell:disable-line
  PS1=$PS1'\[\033[00;36m\]$(date +"%H:%M:%S") '
  PS1=$PS1'\[\033[00;33m\]\u@\h '
  PS1=$PS1'\[\033[01;34m\]\w'
  PS1=$PS1'\[\033[00m\] \$ '
fi

# If this is an xterm set the window title to user@host:dir
case "$TERM" in
xterm*|rxvt*) # cspell:disable-line
    PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
    ;;
*)
    ;;
esac

# get the package that contains the command
function which_package {
  dpkg -S $(which $1)
}

function show_alias {
  echo -en "\033[00;34m⚙ " # set color blue and prefix '⚙' without new line
  alias $1 | sd '^[^=]*=' '' | sd '^[^;]*; *' ''  | sd '.$' ''
  echo -e '\033[00m' # reset the color
}

function is_command {
  found=$(compgen -c | rg "^$1$" | wc -l)
  if (( found > 0 )); then echo true; else echo false; fi
}

function is_alias {
  found=$(compgen -a | rg "^$1$" | wc -l)
  if (( found > 0 )); then echo true; else echo false; fi
}

function is_function {
  found=$(compgen -A function | rg "^$1$" | wc -l)
  if (( found > 0 )); then echo true; else echo false; fi
}

function is_builtin {
  found=$(compgen -b | rg "^$1$" | wc -l)
  if (( found > 0 )); then echo true; else echo false; fi
}

function is_keyword {
  found=$(compgen -k | rg "^$1$" | wc -l)
  if (( found > 0 )); then echo true; else echo false; fi
}

### Alias

alias ..='cd ..'
alias ...='..; ..'
alias ....='..; ..; ..'
alias l='ls --group-directories-first'
alias la='ls -a --group-directories-first'
alias ll='show_alias ll; ls -ohN --group-directories-first'
alias lla='show_alias lla; ls -ohNa --group-directories-first'
# // cspell:disable-next
alias commands='show_alias commands; compgen -abckA function | sort -u'
alias bp='bat -pp'
alias trash='gio trash'
alias docker_ps='show_alias docker_ps; docker ps --format "table {{.ID}}\t{{.Names}}\t{{.Image}}\t{{.Status}}"'
alias apt_history="show_alias apt_history; zcat /var/log/apt/history.log.*.gz | cat - /var/log/apt/history.log | sd ' \([^)]+\)' '' | sd ':amd64' '' | sd ',' '' | rg -i 'install|upgrade|remove|purge'"
alias dpkg_history="show_alias dpkg_history; zcat /var/log/dpkg.log.*.gz | cat - /var/log/dpkg.log | rg 'install |upgrade |remove ' "
alias clip='xclip -selection c -i' # copy the content of the file or of the piped input in the clipboard
alias clip_cat='xclip -selection c -o' # cat the clipboard
alias clip_save='xclip -selection c -o >' # copy the content of the clipboard in a file
alias clip_jq='j="$(xclip -selection c -o)" && echo "$j" | bat -l json --style=grid,numbers --paging never && echo "$j" | jq'
alias hg='show_alias hg; history | rg'
alias gte='show_alias gte; gnome-text-editor'

### PATH
export PATH="$PATH:/home/luca/.cargo/bin"

######################################################################
# WARNING!                                                           #
######################################################################
# Do not use ~ in the PATH variable.                                 #
# Paths that uses ~ are not recognized by not script programs        #
# so the executables in these paths are not discovered by them       #
# (e.g. using `whereis` or `find ... -exec ...` or `fd ... -x ...` ) #
######################################################################
