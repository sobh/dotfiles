# Emit OSC 7 on directory change
chpwd_osc7() {
	print -Pn "\e]7;file://%m%d\e\\"
}
add-zsh-hook chpwd chpwd_osc7 2>/dev/null || chpwd() { chpwd_osc7; }
# Emit once on startup
chpwd_osc7
