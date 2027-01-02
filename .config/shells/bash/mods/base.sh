# Emit OSC 7 so terminal emulators track CWD
osc7_cwd() {
	local url_path=""
	url_path=$(printf "%s" "$PWD" | sed 's/ /%20/g')
	printf "\e]7;file://%s%s\e\\" "$HOSTNAME" "$url_path"
}

# Append to PROMPT_COMMAND so it runs every time the prompt renders
if [[ ! "$PROMPT_COMMAND" =~ osc7_cwd ]]; then
	PROMPT_COMMAND="osc7_cwd;$PROMPT_COMMAND"
fi
