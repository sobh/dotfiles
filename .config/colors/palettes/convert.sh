#!/bin/sh
# {{SCRIPT}}
#
# Description:
#   Convert a YAML color palette to another format. The YAML file is the
#   source of truth: edit it, then run this script again. The palette needs a
#   "colors" map. It may have "light" and "dark" maps, each with "semantic"
#   colors for interfaces, and one "syntax" map with colors for code. A syntax
#   color may be a reference to a semantic color: semantic.blue.fg. It takes
#   that color from each mode, so the output has light.syntax and dark.syntax.
#
#   "accent" may name a semantic color, such as blue. The output then has
#   semantic.accent, a copy of semantic.blue, in both modes: accent.solid,
#   accent.fg, and so on.
#
#   Formats are named after their file extension. These hold the same maps as
#   the palette, with every alias and reference resolved:
#
#   json  Indented JSON
#   toml  Tables, such as [colors.red]
#   lua   Module that returns a table; steps are numbers: colors.red[500]
#   py    Module with "colors", "light", and "dark"; steps are numbers
#   js    ES module exporting "colors", "light", and "dark"
#   ts    The same module, with exact types: "as const"
#
#   These have one name per color:
#
#   flat.yaml  One line per color, named by its path: light.syntax.keyword
#   h     C macros that start with the file name: IRIS_COLOR_RED_500,
#         IRIS_LIGHT_BG_PRIMARY, IRIS_LIGHT_SYNTAX_KEYWORD
#   go    Package named after the file: iris.ColorRed500, iris.LightBgPrimary
#   rs    Constants: COLOR_RED_500, LIGHT_BG_PRIMARY
#   css   Custom properties: --color-red-500 for base colors, --bg-primary for
#         semantic ones, and --syntax-keyword for code, which keeps its
#         reference: var(--violet-fg). Dark mode follows the system, unless
#         the root element has data-theme="light" or data-theme="dark".
#
# Usage:
#   {{SCRIPT}} [-h] [-a accent] [-f format] [-o output] [--] palette
#
# Arguments:
#   palette       YAML file to convert, or the name of a palette beside this
#                 script, such as iris. A name works from any directory.
#
# Options:
#   -a accent     Semantic color to use as the accent (default: the "accent" of
#                 the palette)
#   -f format     css, flat.yaml, go, h, js, json, lua, py, rs, toml, or ts
#                 (default: json)
#   -o output     File to write, replacing it (default: standard output)
#   -h            Show this help message
#
# Requirements:
#   POSIX sh, sed, tr, basename, dirname, readlink, grep, jq, and yq 4 by
#   mikefarah (Arch: go-yq; Void: yq-go; OpenBSD: yq)
#
# Exit codes:
#   0  Success or help displayed
#   1  Invalid usage
#   2  Missing requirement
#   3  Unreadable or invalid palette, or the output cannot be written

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

accent=
format=json
output=

while getopts ':ha:f:o:' opt; do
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
		format=$OPTARG
		;;
	o)
		[ -n "$OPTARG" ] || usage_error 'Option -o needs a file name'
		output=$OPTARG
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

[ "$#" -eq 1 ] || usage_error 'Expected exactly one palette'
palette=$1

case $format in
css | flat.yaml | go | h | js | json | lua | py | rs | toml | ts) ;;
*) usage_error "Unknown format: $format" ;;
esac

# ---- Validation --------------------------------------------------------------

command -v jq >/dev/null 2>&1 || fail 2 'jq is not installed'
command -v yq >/dev/null 2>&1 || fail 2 'yq is not installed'
# Another tool named yq, a jq wrapper, takes different arguments.
yq --version 2>&1 | grep -q mikefarah || fail 2 'yq 4 by mikefarah is needed'

# A name stands for a palette beside the script itself, not beside a link to it.
if [ ! -f "$palette" ]; then
	case $palette in
	'' | '.' | '..' | */*) ;;
	*)
		script=$(readlink -f -- "$0") || fail 3 "Cannot find the directory of $0"
		named_palette=$(dirname -- "$script")/$palette/$palette.yaml
		[ ! -f "$named_palette" ] || palette=$named_palette
		;;
	esac
fi

if [ ! -f "$palette" ] || [ ! -r "$palette" ]; then
	fail 3 "Cannot read palette: $palette"
fi

# Protect the source of truth, including through links.
# shellcheck disable=SC3013 # -ef is in POSIX 2024, dash, and OpenBSD sh.
if [ -n "$output" ] && [ "$output" -ef "$palette" ]; then
	fail 3 'The output is the palette itself'
fi

source_json=$(yq -o=json 'explode(.)' <"$palette") ||
	fail 3 "Invalid YAML: $palette"

# Give each mode its own copy of the syntax map.
source_json=$(
	printf '%s\n' "$source_json" | jq '
		if type == "object" and has("syntax") then
			.syntax as $syntax
			| del(.syntax)
			| if (.light | type) == "object" then .light.syntax = $syntax else . end
			| if (.dark | type) == "object" then .dark.syntax = $syntax else . end
		else
			.
		end
	'
) || fail 3 "Cannot read palette: $palette"

accent_error=1
if [ -z "$accent" ]; then
	accent=$(
		printf '%s\n' "$source_json" | jq -r '.accent? // empty | tostring'
	) || fail 3 "Cannot read palette: $palette"
	accent_error=3
fi

if [ -n "$accent" ]; then
	# Only the colors that every mode has, with a solid color, can be an accent.
	accents=$(
		printf '%s\n' "$source_json" | jq -r '
			[(.light, .dark) | objects | .semantic // {}
				| [to_entries[] | select(.value | type == "object" and has("solid")) | .key]]
			| if length == 0 then empty else (.[0] - (.[0] - .[-1]))[] end
			| select(. != "accent")
		'
	) || fail 3 "Cannot read palette: $palette"
	printf '%s\n' "$accents" | grep -Fqx -e "$accent" ||
		fail "$accent_error" "Unknown accent: $accent
Accents in $palette: $(printf '%s\n' "$accents" | tr '\n' ' ')"

	source_json=$(
		printf '%s\n' "$source_json" | jq --arg accent "$accent" '
			def add_accent:
				if type == "object" then
					.semantic.accent = .semantic[$accent]
				else
					.
				end;

			del(.accent)
			| if has("light") then .light |= add_accent else . end
			| if has("dark") then .dark |= add_accent else . end
		'
	) || fail 3 "Cannot read palette: $palette"
fi

# Replace the references of syntax colors. One that names no color stays as it
# is, and the check below reports it.
palette_json=$(
	printf '%s\n' "$source_json" | jq '
		def resolve($semantic):
			. as $value
			| if type == "string" and startswith("semantic.") then
				(try ($semantic | getpath($value | split(".")[1:])) catch null)
				| if type == "string" then . else $value end
			else
				.
			end;

		def resolve_mode:
			.semantic as $semantic
			| if (.syntax | type) == "object" then
				.syntax |= map_values(resolve($semantic))
			else
				.
			end;

		if type == "object" then
			if (.light | type) == "object" then .light |= resolve_mode else . end
			| if (.dark | type) == "object" then .dark |= resolve_mode else . end
		else
			.
		end
	'
) || fail 3 "Cannot read palette: $palette"

# List every problem as "path: value", so that a typo is easy to find.
problems=$(
	printf '%s\n' "$palette_json" | jq -r '
		def valid_color: type == "string" and test("^#[0-9A-Fa-f]{6}$");
		def valid_name: test("^[A-Za-z][A-Za-z0-9_-]*$|^[0-9]+$");

		if type != "object" or (.colors | type) != "object" then
			"colors: missing or not a map"
		elif has("semantic") then
			"semantic: move its light and dark maps to light.semantic and dark.semantic"
		else
			{colors, light: (.light // {}), dark: (.dark // {})}
			| paths(type != "object") as $path
			| getpath($path) as $value
			| select(
				($value | valid_color | not)
				or any($path[]; tostring | valid_name | not)
			)
			| "\($path | map(tostring) | join(".")): \($value | tojson)"
		end
	'
) || fail 3 "Cannot check palette: $palette"
[ -z "$problems" ] || fail 3 "Invalid colors in $palette:
$problems"

# ---- Conversion --------------------------------------------------------------

to_json() {
	printf '%s\n' "$palette_json" | jq --tab '.'
}

to_flat_yaml() {
	echo '# Generated from the YAML palette. Do not edit.'
	printf '%s\n' "$palette_json" | yq -p=json -o=yaml '
		[.. | select(tag == "!!str") | {"key": path | join("."), "value": .}]
		| from_entries
		| .[] style = "double"
	'
}

to_toml() {
	echo '# Generated from the YAML palette. Do not edit.'
	printf '%s\n' "$palette_json" | jq -r '
		# The names are checked above, so none of them needs quotes. The values
		# of a table come before the tables inside it.
		def tables($path):
			(to_entries | map(select(.value | type == "string"))) as $values
			| (if $values != [] then
				"",
				(if $path != [] then "[\($path | join("."))]" else empty end),
				($values[] | "\(.key) = \(.value | tojson)")
			else
				empty
			end),
			(to_entries[]
				| select(.value | type == "object")
				| .key as $key
				| .value
				| tables($path + [$key]));

		tables([])
	'
}

to_lua() {
	echo '-- Generated from the YAML palette. Do not edit.'
	printf '%s\n' "$palette_json" | jq -r '
		def lua_key:
			if test("^[0-9]+$") then
				"[\(tonumber)]"
			elif test("^[A-Za-z_][A-Za-z0-9_]*$") and (IN(
				"and", "break", "do", "else", "elseif", "end", "false", "for",
				"function", "goto", "if", "in", "local", "nil", "not", "or",
				"repeat", "return", "then", "true", "until", "while"
			) | not) then
				.
			else
				"[\(tojson)]"
			end;

		def fields($indent):
			to_entries[]
			| (.key | lua_key) as $key
			| if .value | type == "object" then
				"\($indent)\($key) = {",
				(.value | fields($indent + "\t")),
				"\($indent)},"
			else
				"\($indent)\($key) = \(.value | tojson),"
			end;

		"return {", fields("\t"), "}"
	'
}

to_py() {
	echo '# Generated from the YAML palette. Do not edit.'
	printf '%s\n' "$palette_json" | jq -r '
		def fields($indent):
			to_entries[]
			| (.key | if test("^[0-9]+$") then tonumber else . end | tojson) as $key
			| if .value | type == "object" then
				"\($indent)\($key): {",
				(.value | fields($indent + "    ")),
				"\($indent)},"
			else
				"\($indent)\($key): \(.value | tojson),"
			end;

		{colors, light: (.light // {}), dark: (.dark // {})}
		| to_entries[]
		| "", "\(.key) = {", (.value | fields("    ")), "}"
	'
}

# Print "words<tab>color" for every color, such as "light bg primary". The word
# "semantic" is left out, and focusRing becomes two words.
flat_colors() {
	printf '%s\n' "$palette_json" | jq -r '
		def words: gsub("(?<upper>[A-Z])"; " " + (.upper | ascii_downcase));
		def flat($prefix):
			. as $map
			| paths(type == "string") as $path
			| ($prefix + $path | map(tostring | gsub("[-_]"; " ") | words) | join(" "))
				+ "\t" + ($map | getpath($path));

		(.colors | flat(["color"])),
		(("light", "dark") as $mode
			| .[$mode] // empty
			| (.semantic // {} | flat([$mode])),
				(.syntax // {} | flat([$mode, "syntax"])))
	'
}

# Print the palette file name as words that can start a name in code.
palette_words() {
	palette_name=$(basename "$palette")
	printf '%s\n' "${palette_name%.*}" |
		tr '[:upper:]' '[:lower:]' |
		sed 's/[^a-z0-9][^a-z0-9]*/ /g; s/^ //; s/ $//; s/^[0-9]/palette &/; s/^$/palette/'
}

to_h() {
	prefix=$(palette_words | tr '[:lower:] ' '[:upper:]_')
	echo '/* Generated from the YAML palette. Do not edit. */'
	printf '#ifndef %s_COLORS_H\n#define %s_COLORS_H\n\n' "$prefix" "$prefix"
	flat_colors | jq -Rr --arg prefix "$prefix" '
		split("\t")
		| "#define \($prefix)_\(.[0] | ascii_upcase | gsub(" "; "_")) \(.[1] | tojson)"
	'
	printf '\n#endif\n'
}

to_go() {
	echo '// Code generated from the YAML palette. DO NOT EDIT.'
	printf '\npackage %s\n\n' "$(palette_words | tr -d ' ')"
	# Align the values, as gofmt does.
	flat_colors | jq -Rrn '
		[inputs
			| split("\t")
			| [(.[0] | split(" ") | map(.[:1] | ascii_upcase) as $first
				| [., $first] | transpose | map(.[1] + .[0][1:]) | join("")), .[1]]]
		| (map(.[0] | length) | max) as $width
		| "const (",
			(.[] | "\t\(.[0])\(" " * ($width - (.[0] | length)) // "") = \(.[1] | tojson)"),
			")"
	'
}

to_rs() {
	echo '// Generated from the YAML palette. Do not edit.'
	printf '#![allow(dead_code)]\n\n'
	flat_colors | jq -Rr '
		split("\t")
		| "pub const \(.[0] | ascii_upcase | gsub(" "; "_")): &str = \(.[1] | tojson);"
	'
}

# $1: exported name, which is also the top-level key in the palette
# $2: text to add after the value
js_export() {
	printf 'export const %s = ' "$1"
	printf '%s\n' "$palette_json" |
		jq --tab --arg key "$1" '.[$key] // {}' |
		sed "\$s/\$/$2;/"
}

to_js() {
	echo '// Generated from the YAML palette. Do not edit.'
	for key in colors light dark; do
		js_export "$key" ''
	done
	echo 'export default { colors, light, dark };'
}

to_ts() {
	echo '// Generated from the YAML palette. Do not edit.'
	for key in colors light dark; do
		js_export "$key" ' as const'
	done
	echo 'export default { colors, light, dark };'
}

to_css() {
	printf '%s\n' "$source_json" | jq -r '
		# focusRing becomes focus-ring.
		def kebab: gsub("(?<upper>[A-Z])"; "-" + (.upper | ascii_downcase));

		# Turn a nested map into indented custom properties.
		def properties($prefix; $indent):
			. as $map
			| paths(type == "string") as $path
			| ($path | map(tostring | kebab) | join("-")) as $name
			| "\($indent)--\($prefix)\($name): \($map | getpath($path));";

		# Semantic names stand alone; names for code start with "syntax".
		# A reference stays one: semantic.blue.fg becomes var(--blue-fg).
		def reference:
			if startswith("semantic.") then
				"var(--\(split(".")[1:] | map(kebab) | join("-")))"
			else
				.
			end;
		def theme:
			(.semantic // {}) + {syntax: (.syntax // {} | map_values(reference))};

		"/* Generated from the YAML palette. Do not edit. */",
		":root {",
		(.colors | properties("color-"; "\t")),
		"}",
		(.light // empty | theme
			| "",
			":root {",
			"\tcolor-scheme: light;",
			properties(""; "\t"),
			"}"),
		(.dark // empty | theme
			| "",
			"@media (prefers-color-scheme: dark) {",
			"\t:root:not([data-theme=\"light\"]) {",
			"\t\tcolor-scheme: dark;",
			properties(""; "\t\t"),
			"\t}",
			"}",
			"",
			":root[data-theme=\"dark\"] {",
			"\tcolor-scheme: dark;",
			properties(""; "\t"),
			"}")
	'
}

# Convert fully before writing, so that a failure never truncates the output.
result=$("to_$(printf '%s\n' "$format" | tr . _)") ||
	fail 3 "Cannot convert palette: $palette"

if [ -z "$output" ]; then
	printf '%s\n' "$result"
else
	printf '%s\n' "$result" >"$output" || fail 3 "Cannot write: $output"
fi
