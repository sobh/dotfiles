#!/bin/sh
#
# Description:	Read and change one setting in a configuration file, in the form
#		"key=value" (cfg_get_key, cfg_set_key) or "#define NAME value"
#		(cfg_get_def, cfg_set_def).
#
# Without FILE they read stdin, and the set functions print the result. With it,
# they change the file in place. Keys and values are plain text, not patterns.
#
# `local` is not POSIX, but dash, bash, zsh, and the OpenBSD sh all have it.

# _cfg_awk ACTION STYLE KEY VALUE [FILE]: the work behind all four.
_cfg_awk() {
	# The values go through the environment: awk -v would expand backslashes
	cfg_action=$1 cfg_style=$2 cfg_key=$3 cfg_value=$4 awk '
		# Whether the line sets the key; if so, its value is in "found"
		function matches(line) {
			if (style == "define") {
				if (line !~ /^#define[ \t]+/) return 0
				sub(/^#define[ \t]+/, "", line)
			} else {
				sub(/^[ \t]+/, "", line)
			}
			if (index(line, key) != 1) return 0
			line = substr(line, length(key) + 1)
			if (style == "define") {
				if (line != "" && line !~ /^[ \t]/) return 0
			} else {
				if (line !~ /^[ \t]*=/) return 0
				sub(/^[ \t]*=/, "", line)
			}
			sub(/^[ \t]+/, "", line)
			found = line
			return 1
		}
		BEGIN {
			action = ENVIRON["cfg_action"]
			style = ENVIRON["cfg_style"]
			key = ENVIRON["cfg_key"]
			value = ENVIRON["cfg_value"]
			if (style == "define") setting = "#define " key " " value
			else setting = key "=" value
		}
		matches($0) {
			seen = 1
			print (action == "get" ? found : setting)
			next
		}
		action == "set" { print }
		END { if (action == "set" && !seen) print setting }
	' ${5:+"$5"}
}

_cfg_get() {
	if [ -n "$3" ] && [ ! -e "$3" ]; then
		printf "File: '%s' does not exist.\n" "$3" >&2
		return 1
	fi
	_cfg_awk get "$1" "$2" '' "$3"
}

_cfg_set() {
	local result
	if [ -z "$4" ]; then
		_cfg_awk set "$1" "$2" "$3"
		return
	fi
	if [ ! -e "$4" ]; then
		printf "File: '%s' does not exist.\n" "$4" >&2
		return 1
	fi
	# Write into the file, not over it, to keep its mode and any link to it
	# The "x" saves the blank lines at the end, which $() would drop
	result=$(_cfg_awk set "$1" "$2" "$3" "$4" && echo x) || return
	printf '%s' "${result%x}" >"$4"
}

# cfg_get_key KEY [FILE]: print the value of each "KEY=value" line.
cfg_get_key() {
	_cfg_get equals "$1" "${2-}"
}

# cfg_set_key KEY VALUE [FILE]: change the "KEY=..." lines, or add one at the end.
cfg_set_key() {
	_cfg_set equals "$1" "$2" "${3-}"
}

# cfg_get_def NAME [FILE]: print the value of each "#define NAME value" line.
cfg_get_def() {
	_cfg_get define "$1" "${2-}"
}

# cfg_set_def NAME VALUE [FILE]: change the "#define NAME" lines, or add one at
# the end.
cfg_set_def() {
	_cfg_set define "$1" "$2" "${3-}"
}
