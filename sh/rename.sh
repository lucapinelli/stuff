#!/usr/bin/env bash

HELP="
NAME
  rename.sh - renames files using a regular expression

USAGE
  rename.sh [OPTIONS] <find-regex> <replace-with>

  Searches the current directory recursively with 'fd' and renames every
  file whose name matches <find-regex>.

OPTIONS
  -s, --silent
    Do not print skipped files
  -n, --nono
    No action: print names of files to be renamed, but don't rename.
  -y, --yes
    Auto-accept all the rename

EXAMPLES
  rename.sh -s -n ' \[.{11}\]' ''               # removes codes like [fJt10Q1RTg4]
  rename.sh -s -n -- '-[^ ]{9,12}\.mp3$' '.mp3' # removes codes like -EUpi1NjdWFQ.mp3
  rename.sh -s -n '^(.*) \.mp3$' '$1.mp3'       # removes multiple spacing
"

silent=false
nono=false
rename_all=false

while (( $# > 0 )); do
  case "$1" in
    -s|--silent) silent=true; shift ;;
    -n|--nono)   nono=true;   shift ;;
    -y|--yes)    rename_all=true; shift ;;
    -h|--help)   printf '%s\n' "$HELP"; exit 0 ;;
    --)          shift; break ;;
    -?*)         printf 'Invalid option: %s\n' "$1" >&2; exit 1 ;;
    *)           break ;;
  esac
done

if (( $# != 2 )); then
  printf '%s\n' "$HELP" >&2
  exit 1
fi

process_file() {
  local filename="$1"
  local find_regex="$2"
  local replace_with="$3"
  local dir name new_name answer

  dir="$(dirname "$filename")"
  name="$(basename "$filename")"
  new_name="$(printf '%s' "$name" | sd -- "$find_regex" "$replace_with")"

  if [[ "$name" == "$new_name" ]]; then
    if [[ "$silent" != true ]]; then
      printf "skipping: the filename is not changed\n" "$filename"
    fi
  elif [[ "$nono" == true ]]; then
    printf "no action:\n"
    printf "     from: %s\n" "$dir/$name"
    printf "       to: %s\n" "$dir/$new_name"
  elif [[ "$rename_all" == true ]]; then
    printf "rename:\n"
    printf "  from:  %s\n" "$dir/$name"
    printf "    to:  %s\n" "$dir/$new_name"
    mv -iv -- "$dir/$name" "$dir/$new_name"
  else
    while true; do
      printf 'Do you want to rename\nfrom: %s\n to: %s\n? [y=yes, n=no, a=yes to all, e=exit] ' \
        "$dir/$name" "$dir/$new_name"
      if ! read -r answer; then
        printf '\n'
        exit 0
      fi
      case "$answer" in
        y|Y|yes|Yes|YES)
          mv -iv -- "$dir/$name" "$dir/$new_name"
          break
          ;;
        n|N|no|No|NO)
          break
          ;;
        a|A|all|All|ALL)
          rename_all=true
          mv -iv -- "$dir/$name" "$dir/$new_name"
          break
          ;;
        e|E|exit|Exit|EXIT)
          exit 0
          ;;
      esac
    done
  fi
}

find_regex="$1"
replace_with="$2"

while IFS= read -r -d '' filename <&3; do
  process_file "$filename" "$find_regex" "$replace_with"
done 3< <(fd --type file -0 -- "$find_regex")
