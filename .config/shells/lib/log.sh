#!/bin/sh
#
# Description:	Messages with a level, in color when they go to a terminal.
#
#	status_info "Linked 3 files"	INFO     | Linked 3 files
#	log_error "No such file"	(date) | ERROR    | script:12 | No such file
#
# Both come as _info, _warning, _error, _success, and _failure. status_ prints
# to stdout. log_ prints to stderr, and adds the time, the script, and the line.
#
# `local` is not POSIX, but dash, bash, zsh, and the OpenBSD sh all have it.

# _log_level LEVEL FD: print LEVEL padded, and colored if FD is a terminal.
_log_level() {
	local color
	case $1 in
		info | INFO) color=94 ;;
		warning | WARNING) color=93 ;;
		error | ERROR | failure | FAILURE) color=91 ;;
		success | SUCCESS) color=92 ;;
		*) color=95 ;;
	esac
	if [ "$2" = true ]; then
		printf '\033[%dm%-8s\033[0m' "$color" "$1"
	else
		printf '%-8s' "$1"
	fi
}

# status LEVEL MESSAGE...: print a message to stdout.
status() {
	local level terminal
	level=$1
	shift
	terminal=false
	[ ! -t 1 ] || terminal=true
	printf '%s | %s\n' "$(_log_level "$level" "$terminal")" "$*"
}

# log SCRIPT LINE LEVEL MESSAGE...: print a message to stderr, with its origin.
log() {
	local script line level terminal
	script=$1
	line=$2
	level=$3
	shift 3
	terminal=false
	[ ! -t 2 ] || terminal=true
	printf '%s | %s | %s:%s | %s\n' "$(date '+%Y-%m-%d %H:%M:%S%z')" \
		"$(_log_level "$level" "$terminal")" "$script" "$line" "$*" >&2
}

status_info() { status INFO "$@"; }
status_warning() { status WARNING "$@"; }
status_error() { status ERROR "$@"; }
status_success() { status SUCCESS "$@"; }
status_failure() { status FAILURE "$@"; }

# These are aliases because only an alias sees the caller's $LINENO. Scripts in
# bash have aliases off.
if [ -n "${BASH_VERSION-}" ]; then
	# shellcheck disable=SC3044
	shopt -s expand_aliases
fi
# shellcheck disable=SC2142
{
	alias log_info='log "$0" "$LINENO" INFO'
	alias log_warning='log "$0" "$LINENO" WARNING'
	alias log_error='log "$0" "$LINENO" ERROR'
	alias log_success='log "$0" "$LINENO" SUCCESS'
	alias log_failure='log "$0" "$LINENO" FAILURE'
}
