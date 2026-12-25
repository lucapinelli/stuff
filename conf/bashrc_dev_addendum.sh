# Extend user .bashrc using:
# . ~/.bashrc_dev_addendum.sh

# check diff with:
# meld conf/bashrc_dev_addendum.sh ~/.bashrc_dev_addendum.sh

HISTCONTROL=ignoreboth:erasedups # cspell:disable-line

function okko {
  ok=$?
  if [ -z "$1" ]; then # if no arguments
    # verify if the previous executed command has succeed
    if [ "$ok" = "0" ]; then
      art ok green
      sound powerup_success
    else
      art ko red
      sound error_6
    fi
  else
    local_script=""
    if [ -d "localhost" ]; then
      local_script="$(fd --type x "$1" localhost | head -n 1)"
    fi
    if [ -f "$local_script" ]; then # if we found a matching file in the ./localhost folder
      echo "🐙 do you want to execute:"
      echo
      echo "   \$> ${local_script} ${@:2}"
      echo
      read -p "(y/n, default y) ? " yn
      if [ "$yn" = "" ] || [ "$yn" = "y" ]; then
        echo "JABA JABA"
        # time "$local_script" ${@:2}
        okko
      fi
    else
      $@ # run the arguments (as a command with parameters)
      okko
    fi
  fi
}

function lo {
  if [ -z "$1" ]; then # if no arguments
    echo "🐙 what I should run?"
    fd --type x . localhost
    return
  fi

  if [ ! -d "localhost" ]; then
    echo "🐙 localhost folder not found"
    echo "🐙 :("
    return
  fi

  local_script="$(fd --type x "$1" localhost | head -n 1)"

  if [ ! -f "$local_script" ]; then # if there is no matching file in the ./localhost folder
    echo "🐙 the localhost folder does not contain anything that matches '$1'"
    echo "🐙 :("
    return
  fi

  echo "🐙 executing local script: $local_script ${@:2}"
  "$local_script" ${@:2}
}

# sets the terminal title
function title {
  if [ "$1" == "--help" ] || [ "$1" == "-help" ] || [ "$1" == "-h" ]; then
    echo -e "\nUsage:\n  set_title [title]\n";
  else
    if [[ -z "$ORIG" ]]; then
      ORIG=$PS1
    fi

    if (( $# < 1 )); then
      TITLE="\[\e]2;${PWD##*/}\a\]"
    else
      TITLE="\[\e]2;$*\a\]"
    fi

    PS1=${ORIG}${TITLE}
  fi
}

function clip_title {
  if (( $# < 1 )); then
    echo "Usage: clip_title <TITLE>"
    exit 1
  fi
  ps1='PS1="${PS1}\[\e]2;'"$*"'\a\]"'
  echo "$ps1" | xclip -selection c -i
  echo "$ps1 copied to the clipboard"
}

function doc {
  mkdir -p /tmp/alldoc
  if [ ! -f /tmp/alldoc/$1.txt ]; then
    echo "generating the doc for $1 ..."
    echo "  - cht.sh"
    banner cht.sh | sd '╋' '┼' | ansi2txt > /tmp/alldoc/$1.txt
    cht.sh $1 2>&1 | ansi2txt >> /tmp/alldoc/$1.txt
    echo "  - --help"
    banner help | sd '╋' '┼' | ansi2txt >> /tmp/alldoc/$1.txt
    $1 --help 2>&1 | ansi2txt >> /tmp/alldoc/$1.txt
    echo "  - man"
    banner man | sd '╋' '┼' | ansi2txt >> /tmp/alldoc/$1.txt
    man $1 2>&1 | ansi2txt >> /tmp/alldoc/$1.txt
    echo "done :)"
  fi
  hx /tmp/alldoc/$1.txt
}

export SNIPPETS_HOME="${HOME}/code/luca.pinelli/snippets"
export NOTES_PATH="/baita/code/my/notes"
export STUFF_PATH="/baita/code/my/stuff"
export ZIMNOTE_PATH="/baita/code/my/zimnote"
function everywhere {
  snippets ${@:1:$#-1} "${@: -1}"
  SNIPPETS_HOME="$NOTES_PATH" snippets ${@:1:$#-1} "${@: -1}"
  SNIPPETS_HOME="$STUFF_PATH" snippets ${@:1:$#-1} "${@: -1}"
  SNIPPETS_HOME="$ZIMNOTE_PATH" snippets ${@:1:$#-1} "${@: -1}"
}
alias snippets=". snippets"
alias stuff="SNIPPETS_HOME="${STUFF_PATH}" snippets"
alias notes="SNIPPETS_HOME="${NOTES_PATH}" snippets"
alias zimnote="SNIPPETS_HOME="${ZIMNOTE_PATH}" snippets"

function dict {
  curl "https://api.dictionaryapi.dev/api/v2/entries/en/$1" \
  | formatCurl \
  | bat --language JavaScript --paging=never --style=plain
}

function wait_get {
  echo -n "GET $1 ..."
  count=0
  http_status=$(curl -o /dev/null -s -w "%{http_code}\n" $1 || echo "ignore error" > /dev/null)
  while [ "$http_status" != "$2" ]
  do
    count=$((count + 1))
    if (( count > 60 )); then
        echo "failed: '$1'"
        exit $http_status
    fi
    sleep 3
    echo -n "."
    http_status=$(curl -o /dev/null -s -w "%{http_code}\n" $1 || echo "ignore error" > /dev/null)
  done
  echo " $2"
}

function wait_for {
  echo -n "WAIT FOR $1 ..."
  count=0
  eval "$1" &> /dev/null
  status=$?
  while [ "$status" != "0" ]
  do
    count=$((count + 1))
    if (( count > 60 )); then
        echo " failed: exit status is ${status}"
        exit $status
    fi
    sleep 3
    echo -n "."
    eval "$1" &> /dev/null
    status=$?
  done
  echo " completed successfully"
}

function clip_date {
  now="$(node -e 'console.log(new Date())')"
  echo -n "$now" | xclip -selection c
  echo "$now"
}

function clip_uuid {
  next="$(uuid)"
  echo -n "$next" | xclip -selection c
  echo "$next"
}

function sqcli {
  echo ".mode column
  $2
  " | sqlite3 $1
}

function sqclip {
  echo
  xclip -selection c -o | bat -pp -l sql
  echo
  echo ".mode column
  $(xclip -selection c -o)
  " | sqlite3 $1
}

### Alias

alias brush='brush --enable-highlighting'
alias trim='sed '"'"'s/^ *//;s/ *$//'"'"
alias to_lower_case="tr '[:upper:]' '[:lower:]'"
alias to_upper_case="tr '[:lower:]' '[:upper:]'"
alias npm_audit_high='show_alias npm_audit_high; npm audit | grep -B 1 -A 10 High'
alias serve='show_alias serve; miniserve --dirs-first --enable-zip --upload-files --overwrite-files --color-scheme-dark monokai --title $(basename $(pwd))'
alias git_untracked='show_alias git_untracked; git status --short --untracked-files | cut --delimiter=" " --fields=2'
alias git_tree='show_alias git_tree; git-tree -- --format="%C(auto)%h %d %<(50,trunc)%s"'
alias watch_modify="inotifywait -qq --event modify --recursive --exclude 'node_modules'" # e.g. while watch_modify .; do dum test; done
alias clip_extract_uuid='
xclip -selection c -o \
 | sd '"'"'.*([a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}).*'"'"' '"'"'$1'"'"' \
 | xclip -selection c \
 && echo "new clipboard content: $(xclip -selection c -o)"
'
alias clip_toit='text="$(xclip -selection c -o)" && echo "$text" && echo "IT" && trans -brief -to it "$text"'
alias clip_toen='text="$(xclip -selection c -o)" && echo "$text" && echo "EN" && trans -brief -to en "$text"'

#alias bottom='show_alias bottom; xfce4-terminal --title=bottom --geometry=128x48+100+100 --command "btm --mem_as_value -g" &'
alias bottom='show_alias bottom; gnome-terminal --title=bottom --geometry=128x48+100+100 -- btm --mem_as_value -g'
alias jsonkv="jq -r '
paths(scalars) as \$p
  | [ ([\$p[] | tostring] | join(\".\")), (getpath(\$p) | tojson) ]
  | join(\": \")
'"
alias xt='show_alias xt; xterm -fa monaco -fs 10 -fg rgb:BB/90/90 -bg rgb:3B/10/10  -geometry 100x8'
alias saysomething='show_alias saysomething; fortune | cowsay -f `ls /usr/share/cowsay/cows/ | shuf -n 1`'
alias speak='show_alias speak; espeak -g 4 -s 110'
alias yt-mp3='show_alias yt-mp3; yt-dlp --extract-audio --audio-format mp3'
alias render_html='lynx --stdin -dump -width 160'
alias weather='show_alias weather; curl wttr.in'
alias clima='clima --skin ${STUFF_PATH}/conf/clima/skin_luca.hjson -p' # markdown viewer
alias ide='show_alias ide; codium . && title'
alias search='show_alias search; banner search && rg --sort=path'

alias db='psql -U postgres -h localhost -p 5432 mydb' # cspell:disable-line
alias dbclip='sql="$(xclip -selection c -o)" && \
echo "$sql" | bat --style grid --paging never -l sql && \
db -c "$sql" | cat && \
history -s "db -c \"\$(
cat <<EOF
${sql}
EOF
)\" | cat"'
alias dbxclip='sql="$(xclip -selection c -o)" && \
echo "$sql" | bat --style grid --paging never -l sql && \
db -xc "$sql" | cat && \
history -s "db -xc \"\$(
cat <<EOF
${sql}
EOF
)\" | cat"'
alias dbhistory='history | awk '"'"'
{ if ($1 ~ /[0-9]+/ && $2 == "db") db_cmd = "true" }
{ if ($1 ~ /[0-9]+/ && $2 != "db") db_cmd = "false" }
{ if (db_cmd == "true") print $0 }
'"'"' '

alias amic24='show_alias amic24; amixer set Capture 24%'
alias amic64='show_alias amic64; amixer set Capture 64%'
alias ffdisplay1='show_alias ffdisplay1; ffplay -window_title "Display 1" -framerate 8 -f x11grab -i :0+0:0 -video_size 1920x1080'
alias ffdisplay2='show_alias ffdisplay2; ffplay -window_title "Display 2" -framerate 8 -f x11grab -i :0+1920:0 -video_size 2560x1440'
alias ffdisplay2small='show_alias ffdisplay2small; ffplay -window_title "Display 2" -framerate 8 -f x11grab -i :0+1920:0 -video_size 1920x1080'
alias ffwebcam='show_alias ffwebcam; ffplay -window_title "Webcam" -framerate 8 -f video4linux2 -i /dev/video0 -video_size 240x240'

alias chrome_unsafe='
google-chrome \
  --user-data-dir=/opt/alternative-home/chrome_unsafe \
  --ignore-certificate-errors \
  --unsafely-treat-insecure-origin-as-secure=https://localhost
'
alias grok='show_alias grok; prompt && opencode -m xai/grok-4.6'
alias qwen='show_alias qwen; prompt && opencode -m ollama/qwen2.5-coder'

alias prompt='show_alias prompt; pulsar ~/prompt'

alias jaba="
mkdir -p /tmp/jaba
cd /tmp/jaba
title
touch draft.md
touch draft.js
touch draft.sql
echo '
## Log error levels

| 60 | fatal |
| 50 | error |
| 40 | warn  |
| 30 | info  |
| 20 | debug |
| 10 | trace |
' > pino.md
pulsar .
"

### GIT config by env vars
# @see https://git-scm.com/book/en/v2/Git-Internals-Environment-Variables
export GIT_PAGER=riff
export GIT_EDITOR=hx

### PATH
export PATH="$PATH:$HOME/bin:$STUFF_PATH/sh:$STUFF_PATH/zx:$STUFF_PATH/nodejs"

######################################################################
# WARNING!                                                           #
######################################################################
# Do not use ~ in the PATH variable.                                 #
# Paths that uses ~ are not recognized by not script programs        #
# so the executables in these paths are not discovered by them       #
# (e.g. using `whereis` or `find ... -exec ...` or `fd ... -x ...` ) #
######################################################################
