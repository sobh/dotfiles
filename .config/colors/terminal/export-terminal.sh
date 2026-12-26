#!/bin/sh
# {{SCRIPT}}
#
# Description:
#   Write theme files for terminals from the YAML color schemes beside this
#   script, for every gray temperature, in light and dark mode:
#
#   foot       foot/themes/pupil-warm.ini, with both modes in one file
#   Alacritty  alacritty/themes/pupil-warm_dark.toml
#   Ghostty    ghostty/themes/pupil-warm_dark
#   st         st/themes/pupil-warm_dark.h, to include from config.h. An st
#              with the xresources patch can use the next file instead.
#   xterm      xresources/colors/pupil-warm_dark.Xresources, to include from
#              .Xresources
#
#   Running it again replaces the files it wrote before, but never a file from
#   somewhere else. It does not change any terminal's settings.
#
# Usage:
#   {{SCRIPT}} [-h] [-t temperature] [-o directory] [--] [scheme...]
#
# Arguments:
#   scheme          Color scheme to export (default: pupil)
#
# Options:
#   -t temperature  Write only one: cold, cool, neutral, warm, or hot
#                   (default: all of them)
#   -o directory    Where to write (default: $XDG_CONFIG_HOME, or ~/.config)
#   -h              Show this help message
#
# Requirements:
#   POSIX sh, sed, basename, dirname, readlink, grep, mkdir, mv, jq, and yq 4
#   by mikefarah (Arch: go-yq; Void: yq-go; OpenBSD: yq)
#
# Exit codes:
#   0  Success or help displayed
#   1  Invalid usage
#   2  Missing requirement
#   3  Invalid color scheme, or a file cannot be written

# ---- Helpers -----------------------------------------------------------------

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

# $1: exit code, $2: message
fail() {
	printf '%s\n' "$2" >&2
	exit "$1"
}

# ---- Options -----------------------------------------------------------------

temperatures='cold cool neutral warm hot'
output_dir=${XDG_CONFIG_HOME:-$HOME/.config}

while getopts ':ht:o:' opt; do
	case $opt in
	h)
		usage
		exit 0
		;;
	t)
		case $OPTARG in
		cold | cool | neutral | warm | hot) ;;
		*) usage_error "Unknown temperature: $OPTARG" ;;
		esac
		temperatures=$OPTARG
		;;
	o)
		[ -n "$OPTARG" ] || usage_error 'Option -o needs a directory'
		output_dir=$OPTARG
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

[ "$#" -gt 0 ] || set -- pupil

# The colors are beside the script itself, not beside a link to it.
script=$(readlink -f -- "$0") || exit 3
script_dir=$(dirname -- "$script")
for scheme in "$@"; do
	# The name becomes part of file names, so allow only simple ones.
	case $scheme in
	'' | *[!a-z0-9-]*) usage_error "Unknown color scheme: $scheme" ;;
	esac
	[ -f "$script_dir/$scheme/$scheme.yaml" ] ||
		usage_error "Unknown color scheme: $scheme"
done

command -v jq >/dev/null 2>&1 || fail 2 'jq is not installed'
command -v yq >/dev/null 2>&1 || fail 2 'yq is not installed'

# ---- Color schemes -----------------------------------------------------------

# Print {"light": {...}, "dark": {...}}, each with every color of a theme.
# $1: color scheme, $2: temperature
read_scheme() {
	yq -o=json 'explode(.)' "$script_dir/$1/$1.yaml" |
		jq -c --arg temperature "$2" '
			def names: "black red green yellow blue magenta cyan white
				brightBlack brightRed brightGreen brightYellow brightBlue
				brightMagenta brightCyan brightWhite background foreground
				cursor cursorText selectionBackground selectionForeground"
				| [splits("\\s+")];
			def valid_color: type == "string" and test("^#[0-9A-Fa-f]{6}$");

			.semantic
			| {light: .light[$temperature], dark: .dark[$temperature]}
			| . as $modes
			| [("light", "dark") as $mode | names[] as $name
				| select($modes[$mode][$name] | valid_color | not)
				| "\($mode).\($name)"] as $problems
			| if $problems == [] then . else
				error("missing or invalid colors: \($problems | join(", "))")
			end
		'
}

# Definitions that the formats below share.
jq_library='
	# The 16 colors in the order that terminals number them.
	def palette:
		[.black, .red, .green, .yellow, .blue, .magenta, .cyan, .white,
			.brightBlack, .brightRed, .brightGreen, .brightYellow,
			.brightBlue, .brightMagenta, .brightCyan, .brightWhite];
	def bare: ltrimstr("#");
	def two_digits: tostring | if length < 2 then "0" + . else . end;
'

# Run a jq program on one mode of the color scheme being exported.
# $1: light or dark, $2: jq program
render() {
	printf '%s\n' "$scheme_json" |
		jq -r --arg mode "$1" "$jq_library .[\$mode] | $2"
}

# ---- Formats -----------------------------------------------------------------

# Each function prints a theme. $1: light or dark

# shellcheck disable=SC2016 # $mode belongs to jq.
foot_colors() {
	render "$1" '
		"[colors-\($mode)]",
		"background=\(.background | bare)",
		"foreground=\(.foreground | bare)",
		"cursor=\(.cursorText | bare) \(.cursor | bare)",
		"selection-foreground=\(.selectionForeground | bare)",
		"selection-background=\(.selectionBackground | bare)",
		(palette | to_entries[]
			| (if .key < 8 then "regular\(.key)" else "bright\(.key - 8)" end)
				+ "=\(.value | bare)")
	'
}

# shellcheck disable=SC2016 # These variables belong to jq.
alacritty_theme() {
	render "$1" '
		def table($name; $colors):
			"", "[colors.\($name)]",
			($colors | to_entries[] | "\(.key) = \"\(.value)\"");
		def named($first):
			["black", "red", "green", "yellow", "blue", "magenta", "cyan", "white"]
				as $names
			| palette as $palette
			| [range(8) | {key: $names[.], value: $palette[$first + .]}]
			| from_entries;

		table("primary"; {background, foreground}),
		table("cursor"; {text: .cursorText, cursor}),
		table("selection"; {text: .selectionForeground, background: .selectionBackground}),
		table("normal"; named(0)),
		table("bright"; named(8))
	'
}

ghostty_theme() {
	render "$1" '
		(palette | to_entries[] | "palette = \(.key)=\(.value)"),
		"background = \(.background)",
		"foreground = \(.foreground)",
		"cursor-color = \(.cursor)",
		"cursor-text = \(.cursorText)",
		"selection-background = \(.selectionBackground)",
		"selection-foreground = \(.selectionForeground)"
	'
}

# This replaces colorname and the four default colors in config.h.
st_theme() {
	render "$1" '
		"static const char *colorname[] = {",
		(palette[] | "\t\"\(.)\","),
		"",
		"\t[255] = 0,",
		"",
		"\t\"\(.cursor)\", /* 256: cursor */",
		"\t\"\(.cursorText)\", /* 257: reverse cursor */",
		"\t\"\(.foreground)\", /* 258: foreground */",
		"\t\"\(.background)\", /* 259: background */",
		"};",
		"",
		"unsigned int defaultfg = 258;",
		"unsigned int defaultbg = 259;",
		"unsigned int defaultcs = 256;",
		"static unsigned int defaultrcs = 257;"
	'
}

xresources_theme() {
	render "$1" '
		(palette | to_entries[]
			| "#define term_color\(.key | two_digits)\t\(.value)"),
		"",
		"#define accent_color\tterm_color04",
		"",
		"#define term_opacity\t0.98",
		"#define term_foreground\t\(.foreground)",
		"#define term_background\t\(.background)",
		"#define term_cursorcolor\t\(.cursor)",
		"#define term_selectionbackground\t\(.selectionBackground)",
		"#define term_selectionforeground\t\(.selectionForeground)"
	'
}

# ---- Export ------------------------------------------------------------------

marker='Generated by export-terminal.sh'

# Write standard input to a theme file, in one step.
# $1: path inside the output directory
# $2: start of a comment, $3: end of a comment, if the format needs one
write_theme() {
	theme_file=$output_dir/$1
	if [ -e "$theme_file" ] && ! grep -qF "$marker" "$theme_file"; then
		fail 3 "Not replacing a file from somewhere else: $theme_file"
	fi

	mkdir -p "$(dirname "$theme_file")" || exit 3
	temp_file=$theme_file.$$.tmp
	if ! {
		printf '%s %s from %s, %s grays. Do not edit.%s\n' \
			"$2" "$marker" "$scheme" "$temperature" "${3-}"
		cat
	} >"$temp_file" || ! mv "$temp_file" "$theme_file"; then
		rm -f "$temp_file"
		fail 3 "Cannot write: $theme_file"
	fi
	printf '%s\n' "$theme_file"
}

# Write every theme file for one color scheme and temperature.
export_themes() {
	{
		foot_colors light
		echo
		foot_colors dark
	} | write_theme "foot/themes/$scheme-$temperature.ini" '#' || exit 3

	for mode in light dark; do
		name=$scheme-${temperature}_$mode
		alacritty_theme "$mode" |
			write_theme "alacritty/themes/$name.toml" '#' || exit 3
		ghostty_theme "$mode" |
			write_theme "ghostty/themes/$name" '#' || exit 3
		st_theme "$mode" |
			write_theme "st/themes/$name.h" '/*' ' */' || exit 3
		xresources_theme "$mode" |
			write_theme "xresources/colors/$name.Xresources" '!' || exit 3
	done
}

for scheme in "$@"; do
	for temperature in $temperatures; do
		scheme_json=$(read_scheme "$scheme" "$temperature") &&
			[ -n "$scheme_json" ] ||
			fail 3 "Invalid color scheme: $scheme"
		export_themes
	done
done
