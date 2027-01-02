# Run Claude Code with the gh keyring token exported for the GitHub MCP plugin,
# without leaking the token into the rest of the shell environment.
# The subshell body keeps `token` scoped to this call.
claude() (
	token=$(gh auth token 2>/dev/null)
	if [ -n "$token" ]; then
		GITHUB_PERSONAL_ACCESS_TOKEN="$token" command claude "$@"
	else
		echo "claude: no gh token; run 'gh auth login' for GitHub MCP" 1>&2
		command claude "$@"
	fi
)
