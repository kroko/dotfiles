#!/usr/bin/env bash

# print the xterm 256 colour palette as numbered swatches
# 0-15 come from the terminal theme, 16-255 are fixed (6x6x6 cube + greys)
# must be kept bash and BSD/GNU userland compatible

set -euo pipefail

# black text on light swatches, white on dark
fg_for() {
  local n=$1
  if (( n < 16 )); then
    case $n in
      2|3|6|7|9|10|11|13|14|15) echo 0 ;;
      *) echo 15 ;;
    esac
  elif (( n < 232 )); then
    local i=$(( n - 16 )) levels=(0 95 135 175 215 255)
    local r=${levels[i / 36]} g=${levels[i / 6 % 6]} b=${levels[i % 6]}
    (( (299 * r + 587 * g + 114 * b) / 1000 > 128 )) && echo 0 || echo 15
  else
    (( n >= 244 )) && echo 0 || echo 15
  fi
}

swatch() {
  printf '\e[48;5;%dm\e[38;5;%dm  %3d  \e[0m' "$1" "$(fg_for "$1")" "$1"
}

# print colours $1..$2 inclusive, $3 per row
section() {
  local n
  for (( n = $1; n <= $2; n++ )); do
    swatch "$n"
    (( (n - $1 + 1) % $3 == 0 )) && printf '\n'
  done
  printf '\n'
}

echo "system 0-15 (terminal theme; 0-7 normal, 8-15 bright)"
section 0 15 8
echo "6x6x6 colour cube 16-231"
section 16 231 6
echo "greyscale 232-255"
section 232 255 8

cat <<'EOF'
using colour N (e.g. 202):
  tmux        colour202  (also color202, black..white, brightblack..brightwhite, #rrggbb)
  zsh prompt  %F{202} fg, %K{202} bg
  vim         ctermfg=202 ctermbg=202
  git config  color.diff.old = 202
  fzf         --color=fg:202
  escape      \e[38;5;202m fg, \e[48;5;202m bg (also LS_COLORS: 38;5;202)
  tput        tput setaf 202 / tput setab 202
EOF
