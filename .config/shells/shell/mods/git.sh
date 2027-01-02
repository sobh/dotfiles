#!/bin/sh

# ==== Aliases =================================================================
alias \
	ga='git add' \
	gc='git commit' \
	gco='git checkout' \
	gd='git diff' \
	gds='git diff --staged' \
	gl='git log --oneline --color=always' \
	gr='git restore' \
	grs='git restore --staged' \
	gs='git status' \
	gs.='git status .' \
	gsu='git status --untracked-files=all' \
	gwl='git worktree list' \
	gwr='git worktree remove'

# ==== Functions ===============================================================

# Adds a new Git worktree for a specified branch.
#
# @param The name of the branch to add as a worktree.
#
# @usage wta <BRANCH_NAME>
#
# @example gwa feature/my-new-feature
gwa() {
	branch="$1"
	[ -z "$branch" ] && {
		echo "Usage:	$0 <BRANCH>" 1>&2
		return 1
	}
	gitroot=$(git rev-parse --show-toplevel)
	echo "Fetching Remote Branch: $branch ..."
	git fetch origin "$branch" >/dev/null 2>&1
	git worktree add "$gitroot/../$branch" "$branch"

}

# Display a compact, colorized git log with short hash, date, author, subject,
# and refs. Dates are in local time, so commits from other timezones sort as
# they read. A merge commit authored by a bot (`name[bot]`, such as an App
# that merges PRs) shows who it merged for instead: a `Merged-for:` line in
# its message, else the author of the merged branch's tip. Pages when the
# output is a terminal.
glt() {
	# One record per commit, ended by the record separator (\036); fields are
	# split by the unit separator (\037): hash, date, author, parents, the
	# subject and refs, then the body, which may span lines.
	git log \
		--color=always \
		--decorate=short \
		--pretty=tformat:"%h%x1f%ad%x1f%an%x1f%p%x1f%s%C(auto)%d%Creset%x1f%b%x1e" \
		--date=format-local:"%Y-%m-%d %H:%M" \
		"$@" |
		awk -F '\037' -v RS='\036' '
			# Pads or cuts a name to 20 characters, as %<(20,trunc) does.
			function column(name) {
				if (length(name) > 20) return substr(name, 1, 18) ".."
				return sprintf("%-20s", name)
			}
			# The login on the first "Merged-for: @login" line of a body, or
			# empty.
			function merged_for(body,    lines, count, i) {
				count = split(body, lines, "\n")
				for (i = 1; i <= count; i++)
					if (lines[i] ~ /^Merged-for:[ \t]*/) {
						sub(/^Merged-for:[ \t]*@?/, "", lines[i])
						sub(/[ \t]+$/, "", lines[i])
						return lines[i]
					}
				return ""
			}
			{
				# Every record but the first starts with the newline that
				# ended the previous one.
				hash = $1
				sub(/^\n/, "", hash)
				if (hash == "") next
				who = $3
				parents = split($4, ids, " ")
				if (who ~ /\[bot\]$/ && parents > 1) {
					found = merged_for($6)
					if (found != "") {
						who = found
					} else {
						# The second parent is the merged branch tip.
						# getline reads up to RS, so the name keeps the
						# newline git ends it with: drop it.
						command = "git log -1 --format=%an " ids[2]
						if ((command | getline tip) > 0) {
							sub(/\n+$/, "", tip)
							who = tip
						}
						close(command)
					}
					who = who " (bot)"
				}
				printf "\033[33m%s\033[m \033[32m%s\033[m \033[34m| %s\033[m | %s\n",
					hash, $2, column(who), $5
			}
		' |
		if [ -t 1 ]; then
			less -FRX
		else
			cat
		fi
}
