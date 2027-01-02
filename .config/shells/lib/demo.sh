#!/bin/sh
# {{SCRIPT}}
#
# Description:
#   Show what the library beside this script prints: the styles, the colors, and
#   the messages. Useful for checking a terminal too.
#
# Usage:
#   {{SCRIPT}} [-h]
#
# Options:
#   -h  Show this help message
#
# Exit codes:
#   0  Success or help displayed
#   1  Invalid usage

usage() {
	sed -n '2,/^$/s/^#[[:space:]]\{0,1\}//p' "$0" |
		sed "s/{{SCRIPT}}/$(basename "$0")/g"
}

while getopts ':h' option; do
	case $option in
		h)
			usage
			exit 0
			;;
		*)
			printf 'Unknown option: -%s\n' "$OPTARG" >&2
			usage >&2
			exit 1
			;;
	esac
done
shift "$((OPTIND - 1))"
if [ "$#" -gt 0 ]; then
	usage >&2
	exit 1
fi

library=$(CDPATH='' cd -P "$(dirname "$0")" && pwd -P)
. "$library/escape.sh"
. "$library/color.sh"
. "$library/log.sh"

# ==== Styles ==================================================================

for style in BOLD DIM ITALIC UNDERLINE DOUBLE_UNDERLINE BLINK BLINK_RAPID \
	INVERSE HIDE STRIKE; do
	eval "sequence=\$$style"
	printf '%s%s%s ' "$sequence" "$style" "$RESET"
done
printf '\n\n'

# ==== The 16 colors ===========================================================

for shade in NOR BRI; do
	for layer in FG BG; do
		for name in BLACK RED GREEN YELLOW BLUE MAGENTA CYAN WHITE; do
			eval "sequence=\$${layer}_${shade}_$name"
			printf '%s %-7s %s' "$sequence" "$name" "$RESET"
		done
		printf ' %s_%s\n' "$layer" "$shade"
	done
done
echo

# ==== The 256 colors ==========================================================

number=0
while [ "$number" -lt 256 ]; do
	color_bg_256 "$number"
	printf ' %03d ' "$number"
	color_reset
	# A row for the 16 colors, rows of 36 for the cube, and one for the grays
	if [ "$number" -eq 15 ] || [ "$number" -eq 255 ] ||
		{ [ "$number" -gt 15 ] && [ "$(((number - 15) % 36))" -eq 0 ]; }; then
		echo
	fi
	number=$((number + 1))
done
echo

# ==== Messages ================================================================

status_info 'status_info'
status_warning 'status_warning'
status_error 'status_error'
status_success 'status_success'
status_failure 'status_failure'
log_info 'log_info'
log_warning 'log_warning'
log_error 'log_error'
log_success 'log_success'
log_failure 'log_failure'
