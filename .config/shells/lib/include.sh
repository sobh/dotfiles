#!/bin/sh
#
# Description:	Load files of this library by name. At the top of a script:
#
#	. include.sh
#	include log color
#
# A script cannot inherit the function from your shell, so it needs the first
# line too. `.` finds this file in $PATH: bootstrap.sh links it in ~/.local/bin.
#
# Set LIBSH to load a copy of the library from elsewhere.

# include NAME...: load NAME.sh of the library, for each NAME.
include() {
	local _include_name _include_file
	for _include_name in "$@"; do
		_include_file=${LIBSH:-$HOME/.config/shells/lib}/$_include_name.sh
		if [ ! -r "$_include_file" ]; then
			printf 'include: no such library: %s\n' "$_include_file" >&2
			return 1
		fi
		. "$_include_file" || return
	done
}
