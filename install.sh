#!/bin/bash

# Symlink config files to specified directory.

function usage()
{
	echo -e "Usage: $0 [-d destdir] [-s]"
	echo -e "Run this script in the repo directory"
	echo -e "\tdestdir is where to put the symlinks, default is \$HOME"
	echo -e "\t-s skips existing files (default is to back them up)"
	echo -e "\t-h prints this message"
	exit 1
}

# Install specified file to the destination directory
function install_one()
{
	target="$1"
	destpath="$2"

	if [[ -e "$destpath" ]]; then
		if [[ $skip == 1 ]]; then
			echo "Skipping existing file $destpath"
			return
		else
			mv "$destpath" "$backupdir/"
		fi
	fi

	ln -s "$PWD/$target" "$destpath"
}

destdir="$HOME"
skip=0

# Parse command line args
while [[ $# -gt 0 ]]; do
	case $1 in
		"-h")
			usage $@
			;;
		"-d")
			destdir="$2";
			shift 2
			;;
		"-s")
			skip=1;
			shift
			;;
		*)
			usage $@
		;;
	esac
done

# Create backup directory
if [[ $skip == 0 ]]; then
	backupdir=$(mktemp -d --tmpdir=. backupXXXXXX)
	echo "Backing up existing files to $backupdir"
fi

# Everything that starts with an underscore goes to an identically named file
# starting with a dot.
for f in _*; do
	destfile="$(echo $f | sed -e s/^_/\./)"
	install_one "$f" "$destdir/$destfile"
done

# Also install files listed in this directory, that don't match the
# "~/.something" pattern.
for line in `cat custom_install_paths`; do
	target=$(echo $line | cut -d: -f1)
	destpath=$destdir/$(echo $line | cut -d: -f2)
	dir=$(dirname $destpath)
	if ! [[ -d $dir ]]; then
		echo "Creating directory $dir"
		mkdir -p $dir
	fi
	install_one $target $destpath
done

exit 0
