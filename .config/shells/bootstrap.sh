#!/bin/sh
# {{SCRIPT}}
#
# Description:
#   Link this shell configuration into the home directory: ~/.config/shells,
#   the startup files of sh, bash, and zsh, include.sh in ~/.local/bin, and the
#   directories of fish and Nushell where this machine has them. Running it
#   again is safe.
#
# Usage:
#   {{SCRIPT}} [-n] [-b] [-h]
#
# Options:
#   -n  Dry run; show the planned changes without making them
#   -b  Back up files that are in the way, then replace them
#   -h  Show this help message
#
# Requirements:
#   POSIX sh and utilities, and readlink
#
# Exit codes:
#   0  Success or help displayed
#   1  Invalid usage, a file in the way without -b, or a filesystem error

# ==== Help and errors =========================================================

usage() {
	sed -n '2,/^$/s/^#[[:space:]]\{0,1\}//p' "$0" |
		sed "s/{{SCRIPT}}/$(basename "$0")/g"
}

fail() {
	printf '%s\n' "$*" >&2
	exit 1
}

# ==== Options =================================================================

dry_run=false
backup_conflicts=false
while getopts ':nbh' option; do
	case $option in
		n) dry_run=true ;;
		b) backup_conflicts=true ;;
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
	fail 'Unexpected arguments'
fi

# ==== Paths ===================================================================

set -eu
case ${HOME-} in
	/*) ;;
	*) fail 'HOME must be an absolute path' ;;
esac
shells_dir=$(CDPATH='' cd -P "$(dirname "$0")" && pwd -P)

# The startup files look for each other here, so the path is fixed.
installed_dir=$HOME/.config/shells
backup_dir=$HOME/.local/state/shells/backup/$(date '+%Y%m%d-%H%M%S')-$$

# One link per line: its path in $HOME, then its target.
startup_links=$(
	cat <<-'EOF'
		.profile      .config/shells/sh/profile
		.bash_profile .config/shells/bash/bash_profile
		.bashrc       .config/shells/bash/bashrc
		.bash_logout  .config/shells/bash/logout
		.zshenv       .config/shells/zsh/env
		.zshrc        .config/shells/zsh/interactive
		.zlogin       .config/shells/zsh/login
		.zlogout      .config/shells/zsh/logout
		.local/bin/include.sh ../../.config/shells/lib/include.sh
	EOF
)

# fish and Nushell only look in ~/.config. Git ignores their directories, so
# link only those that exist here.
for name in fish nushell; do
	if [ -d "$shells_dir/$name" ]; then
		startup_links=$(
			cat <<-EOF
				$startup_links
				.config/$name shells/$name
			EOF
		)
	fi
done

# ==== Filesystem helpers ======================================================

# is_installed: whether ~/.config/shells already is this directory, as a link,
# or because ~/.config itself links into the dotfiles.
is_installed() {
	[ -d "$installed_dir" ] &&
		[ "$(CDPATH='' cd -P "$installed_dir" && pwd -P)" = "$shells_dir" ]
}

# is_linked TARGET PATH: whether PATH is a link to exactly TARGET.
is_linked() {
	[ -L "$2" ] && [ "$(readlink "$2")" = "$1" ]
}

# in_the_way TARGET PATH: whether PATH holds anything but the right link.
in_the_way() {
	if is_linked "$1" "$2"; then
		return 1
	fi
	[ -e "$2" ] || [ -L "$2" ]
}

# link TARGET PATH: back up what is in the way, then make the link.
link() {
	if is_linked "$1" "$2"; then
		printf 'OK: %s\n' "$2"
		return
	fi
	if in_the_way "$1" "$2"; then
		printf 'Backup: %s -> %s/\n' "$2" "$backup_dir"
		if [ "$dry_run" = false ]; then
			mkdir -p "$backup_dir"
			mv "$2" "$backup_dir/"
		fi
	fi
	printf 'Link: %s -> %s\n' "$2" "$1"
	if [ "$dry_run" = false ]; then
		mkdir -p "$(dirname "$2")"
		ln -s "$1" "$2"
	fi
}

# ==== Main ====================================================================

# Find every conflict first, so that a refusal changes nothing.
conflicts=$(
	if ! is_installed && in_the_way "$shells_dir" "$installed_dir"; then
		printf '%s\n' "$installed_dir"
	fi
	printf '%s\n' "$startup_links" |
		while read -r path target; do
			if in_the_way "$target" "$HOME/$path"; then
				printf '%s\n' "$HOME/$path"
			fi
		done
)
if [ -n "$conflicts" ] && [ "$backup_conflicts" = false ]; then
	printf 'In the way:\n%s\n' "$conflicts" >&2
	fail 'Nothing was changed. Run again with -b to back these up.'
fi

if is_installed; then
	printf 'OK: %s\n' "$installed_dir"
else
	link "$shells_dir" "$installed_dir"
fi
printf '%s\n' "$startup_links" |
	while read -r path target; do
		link "$target" "$HOME/$path"
	done
