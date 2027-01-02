#!/bin/sh
#
# Description: node/npm Configuration
#

# Node Runtime Version Managers
if command -v fnm >/dev/null 2>&1; then
	export FNM_COREPACK_ENABLED=true
	if [ -z "$FNM_MULTISHELL_PATH" ]; then
		eval "$(fnm env --use-on-cd)"
	fi
fi
