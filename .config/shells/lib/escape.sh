#!/bin/sh
#
# Description:	ANSI escape sequences as variables: $BOLD, $FG_BRI_RED, $RESET.
#		Every color is FG_ or BG_, NOR_ or BRI_, then its name.
#
# Set ESCAPE_PREFIX=true first to get them as $E_BOLD, $E_FG_BRI_RED, and so on,
# when the plain names would clash with yours.

# The real character, not "\033", so that echo and printf '%s' work too. Write
# ${ESC}[1m with the braces: zsh reads $ESC[1m as an array.
ESC=$(printf '\033')
CSI="${ESC}["

# _escape_set NAME CODE: set NAME, or E_NAME, to the sequence for CODE.
_escape_set() {
	if [ "${ESCAPE_PREFIX-}" = true ]; then
		eval "E_$1=\${CSI}$2m"
	else
		eval "$1=\${CSI}$2m"
	fi
}

# ==== Styles ==================================================================

_escape_set RESET 0
_escape_set BOLD 1
_escape_set DIM 2
_escape_set ITALIC 3
_escape_set UNDERLINE 4
_escape_set BLINK 5
_escape_set BLINK_RAPID 6
_escape_set INVERSE 7
_escape_set HIDE 8
_escape_set STRIKE 9
_escape_set DOUBLE_UNDERLINE 21 # Per ECMA-48, but some terminals disable bold

_escape_set RESET_BOLD 22
_escape_set RESET_DIM 22
_escape_set RESET_ITALIC 23
_escape_set RESET_UNDERLINE 24
_escape_set RESET_BLINK 25
_escape_set RESET_BLINK_RAPID 25
_escape_set RESET_INVERSE 27
_escape_set RESET_HIDE 28
_escape_set RESET_STRIKE 29

# ==== Colors ==================================================================

_escape_set FG_DEFAULT 39
_escape_set BG_DEFAULT 49

_escape_set FG_NOR_BLACK 30
_escape_set FG_NOR_RED 31
_escape_set FG_NOR_GREEN 32
_escape_set FG_NOR_YELLOW 33
_escape_set FG_NOR_BLUE 34
_escape_set FG_NOR_MAGENTA 35
_escape_set FG_NOR_CYAN 36
_escape_set FG_NOR_WHITE 37

_escape_set BG_NOR_BLACK 40
_escape_set BG_NOR_RED 41
_escape_set BG_NOR_GREEN 42
_escape_set BG_NOR_YELLOW 43
_escape_set BG_NOR_BLUE 44
_escape_set BG_NOR_MAGENTA 45
_escape_set BG_NOR_CYAN 46
_escape_set BG_NOR_WHITE 47

_escape_set FG_BRI_BLACK 90
_escape_set FG_BRI_RED 91
_escape_set FG_BRI_GREEN 92
_escape_set FG_BRI_YELLOW 93
_escape_set FG_BRI_BLUE 94
_escape_set FG_BRI_MAGENTA 95
_escape_set FG_BRI_CYAN 96
_escape_set FG_BRI_WHITE 97

_escape_set BG_BRI_BLACK 100
_escape_set BG_BRI_RED 101
_escape_set BG_BRI_GREEN 102
_escape_set BG_BRI_YELLOW 103
_escape_set BG_BRI_BLUE 104
_escape_set BG_BRI_MAGENTA 105
_escape_set BG_BRI_CYAN 106
_escape_set BG_BRI_WHITE 107
