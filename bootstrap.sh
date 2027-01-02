#!/bin/sh
# Description:	Bootstrap the dotfiles
#


#---- Variables ----------------------------------------------------------------
bname=$(basename $0)
rdir=$(realpath $(dirname $0) )			# dotfiles repository directory
bdir=$HOME/dotfiles_backup/$(date "+%Y-%m-%d_%H%M%S")	# old dotfiles backup directory

#---- Shells -------------------------------------------------------------------
# The shell configuration is a repository of its own, which installs itself. A
# clone that is already there stays as it is: update it with git pull.
shells_url=https://github.com/sobh/shells.git
shells_dir=$HOME/.config/shells
bootstrap_shells() {
	if [ -e "$shells_dir/.git" ]; then
		echo "The shells are already in '$shells_dir'"
	elif [ -e "$shells_dir" ] || [ -L "$shells_dir" ]; then
		echo "Error: '$shells_dir' is not a clone of $shells_url." >&2
		echo "Move it away, then run this script again." >&2
		return 1
	else
		git clone "$shells_url" "$shells_dir" || return
	fi
	"$shells_dir/bootstrap.sh" -b
}

# When ~/.config is itself a link into the repository, "$HOME/.config/file" is
# the repository's own file, and the steps below would move it to the backup.
if [ "$(realpath "$HOME/.config" 2>/dev/null)" = "$rdir/.config" ]; then
	echo "'$HOME/.config' already links to the repository: only installing the shells"
	bootstrap_shells
	exit
fi

#---- Main ---------------------------------------------------------------------
IFS='
'
# Get Symlinks
links=$(find $rdir -type l -path "$rdir/.*" ! -path "*/.git*" ! -path "$rdir/.config/shells/*" | sed -e "s|$rdir/||g")
# Synthesis a list of file to link to
files=$(find $rdir -type f -path "$rdir/.*" ! -path "*/.git*" ! -path "$rdir/.config/shells/*" | sed -e "s|$rdir/||g")


# Backup Direcotry
echo "Backing-up the existing dotfiles to the directory: '$rdir'"
all_files=$(printf "$links\n$files")
for file in $all_files; do
	tdir="$bdir/$(dirname $file)"
	mkdir -p $tdir
	mv -f "$HOME/$file" "$bdir/$file" 2>/dev/null
done

# Create directory structure for the configuration repository
echo "Creating the 'dotfiles' directory structure..."
find $rdir -type d ! -path "*/.git*" ! -path "$rdir/.config/shells*" |  \
	sed "s|$rdir|$HOME|g" |	    \
	xargs mkdir -p

# Copy symlinks
echo "Copying symlinks from '$rdir' to '$HOME'"
for link in $links; do
	cp -RP "$rdir/$link" "$HOME/$link"
done

# Create the symlinks of files
echo "Creating symlinks in '$HOME'..."
for file in $files; do
	ln -s "$rdir/$file" "$HOME/$file"
done

# Install the shell configuration
bootstrap_shells
shells_status=$?

# Save the repo directory in the configuration directory
echo -n $rdir > $HOME/.config/repo_dir

exit "$shells_status"
