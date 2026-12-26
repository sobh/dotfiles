#!/bin/sh
# {{SCRIPT}}
#
# Description:
#   Write palettes as files for other programs. Each file goes beside the YAML
#   file of its palette: iris/iris.css, iris/iris.lua, and so on. Without
#   arguments, write every palette in every format. Run this again after a
#   change in the YAML; it replaces the files.
#
#   See convert.sh -h for what each format holds.
#
# Usage:
#   {{SCRIPT}} [-h] [-a accent] [-f formats] [--] [palette...]
#
# Arguments:
#   palette     Name of a palette directory, such as iris (default: all)
#
# Options:
#   -a accent   Semantic color to use as the accent, such as blue (default: the
#               "accent" of each palette)
#   -f formats  Formats, separated by commas: css, flat.yaml, go, h, js, json,
#               lua, py, rs, toml, ts (default: all)
#   -h          Show this help message
#
# Requirements:
#   POSIX sh, sed, tr, basename, dirname, mv, rm, and convert.sh with its
#   own requirements
#
# Exit codes:
#   0  Success or help displayed
#   1  Invalid usage
#   2  A palette could not be exported; its remaining files are unchanged

# ---- Helpers -----------------------------------------------------------------

all_formats='css flat.yaml go h js json lua py rs toml ts'

usage() {
	sed -n '2,/^$/s/^#[[:space:]]\{0,1\}//p' "$0" |
		sed "s/{{SCRIPT}}/$(basename "$0")/g"
}

# $1: message
usage_error() {
	printf '%s\n' "$1" >&2
	usage >&2
	exit 1
}

# $1: palette name
# Write the palette in every chosen format, each file in one step.
export_palette() {
	source_file=$1/$1.yaml
	for format in $formats; do
		./convert.sh ${accent:+-a "$accent"} -f "$format" -o "$temp_file" -- "$source_file" &&
			mv -f "$temp_file" "$1/$1.$format" || return 1
	done
	printf '%s: %s\n' "$1" "$formats"
}

# ---- Options -----------------------------------------------------------------

accent=
formats=$all_formats

while getopts ':ha:f:' opt; do
	case $opt in
	h)
		usage
		exit 0
		;;
	a)
		[ -n "$OPTARG" ] || usage_error 'Option -a needs a color name'
		accent=$OPTARG
		;;
	f)
		formats=$(printf '%s\n' "$OPTARG" | tr ',' ' ')
		;;
	:)
		usage_error "Option -$OPTARG needs a value"
		;;
	*)
		usage_error "Unknown option: -$OPTARG"
		;;
	esac
done
shift "$((OPTIND - 1))"

# Split the list on spaces, but never expand a pattern in it.
set -f
[ -n "$(printf '%s' "$formats" | tr -d ' ')" ] ||
	usage_error 'Option -f needs at least one format'
for format in $formats; do
	case " $all_formats " in
	*" $format "*) ;;
	*) usage_error "Unknown format: $format" ;;
	esac
done
set +f

cd "$(dirname "$0")" || exit 2

if [ "$#" -eq 0 ]; then
	for source_file in */*.yaml; do
		name=$(dirname "$source_file")
		[ "$source_file" = "$name/$name.yaml" ] && set -- "$@" "$name"
	done
fi

for name; do
	case $name in
	'' | '.' | '..' | */*) usage_error "Not a palette name: $name" ;;
	esac
	[ -f "$name/$name.yaml" ] || usage_error "Unknown palette: $name"
done

# ---- Export ------------------------------------------------------------------

temp_file=.export.$$.tmp
trap 'rm -f "$temp_file"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

status=0
for name; do
	export_palette "$name" || status=2
done
exit "$status"
