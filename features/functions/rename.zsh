#!/bin/zsh
function cc_rename() {
  local old="$1"
  local new="$2"
  shift 2

  if [[ -z "$old" || -z "$new" || $# -eq 0 ]]; then
    print -u2 "Usage: cc_rename OLD NEW DIR..."
    return 2
  fi

  local files
  files=("${(@f)$(rg -l -F -- "$old" "$@" 2>/dev/null)}")

  ((${#files[@]})) || {
    print "No matches: $old"
    return 1
  }

  print "Replace: $old → $new"
  print "Files: ${#files[@]}"

  local file
  for file in "${files[@]}"; do
    print "  $file"
  done

  printf "Continue? [y/N] "
  local answer
  read -r answer

  [[ "$answer" == [yY] ]] || return 1

  for file in "${files[@]}"; do
    sed -i '' "s/${old}/${new}/g" "$file" || return 1
    print "Updated: $file"
  done
}
