#!/bin/sh
#
# Description: node/npm Configuration
#

# Node Runtime Version Managers
if command -v fnm >/dev/null 2>&1; then
	export FNM_COREPACK_ENABLED=true
	if [ -z "$FNM_MULTISHELL_PATH" ]; then
		# Name the shell: fnm would guess it from the parent process. It can
		# only follow cd in zsh and bash; any sh can read the rest.
		if [ -n "$ZSH_VERSION" ]; then
			eval "$(fnm env --use-on-cd --shell zsh)"
		elif [ -n "$BASH_VERSION" ]; then
			eval "$(fnm env --use-on-cd --shell bash)"
		else
			eval "$(fnm env --shell bash)"
		fi
	fi
fi
