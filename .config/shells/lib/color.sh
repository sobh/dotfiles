#!/bin/sh
#
# Description:	Print the sequence for any of the 256 or the 16 million colors.
#		For the 16 named ones, use the variables of escape.sh.

# color_reset: drop every color and style.
color_reset() {
	printf '\033[0m'
}

# color_fg_256 NUMBER, color_bg_256 NUMBER: a color of the 256-color palette.
color_fg_256() {
	printf '\033[38;5;%dm' "$1"
}

color_bg_256() {
	printf '\033[48;5;%dm' "$1"
}

# color_fg_rgb RED [GREEN BLUE], color_bg_rgb RED [GREEN BLUE]: each from 0 to
# 255. One number alone is a gray.
color_fg_rgb() {
	printf '\033[38;2;%d;%d;%dm' "$1" "${2:-$1}" "${3:-$1}"
}

color_bg_rgb() {
	printf '\033[48;2;%d;%d;%dm' "$1" "${2:-$1}" "${3:-$1}"
}

# color_fg_reset, color_bg_reset: back to the terminal's own color.
color_fg_reset() {
	printf '\033[39m'
}

color_bg_reset() {
	printf '\033[49m'
}
