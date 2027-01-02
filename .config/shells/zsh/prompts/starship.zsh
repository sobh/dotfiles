#!/bin/zsh
#
# Description:	Starship Prompt
#

# Initialize Prompt
zle-line-init() {
	# Start in vi-insert mode
	zle -K viins
	# Set beam cursor
	echo -ne '\e[5 q'
}
zle -N zle-line-init
# Define the keymap hook so that the prompt updates on <Esc>
function zle-keymap-select() {
	if [ $KEYMAP = vicmd ]; then # Normal Mode
		# Set block cursor
		echo -ne '\e[2 q'
	else # Insert Mode
		# Set beam cursor
		echo -ne '\e[5 q'
	fi
	zle reset-prompt
}
zle -N zle-keymap-select

# Initialize Startship
eval "$(starship init zsh)"
