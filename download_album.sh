#!/usr/bin/env bash

# Dependencies:
# - yt-dlp: for downloading from youtube.com.
# - jq: for parsing playlist data.
# - xdg-user-dir (optional): for getting location of music dir.

set -euo pipefail

usage()
{
    echo "Usage: $(basename "$0") <URL> {n} [music dir]" >&2
}

[ "$1" = "-h" ] && { usage; exit; }

url="${1:-}"
procs="${2:-1}"
music_dir="${3:-}"
yt=$(command -v yt-dlp) || \
    { echo "ERROR: 'yt-dlp' is not installed." >&2; exit 1; }
jq=$(command -v jq) || \
    { echo "ERROR: 'jq' is not installed." >&2; exit 1; }

opts="--ignore-config --format ba[ext=m4a] --output %(title)s.%(ext)s \
    --restrict-filenames --no-mtime --embed-thumbnail --no-progress"

# Validate URL.
case "$url" in
    http://*|https://*)
        ;;
    "")
        echo "ERROR: No URL provided." >&2
        usage
        exit 1
        ;;
    *)
        echo "ERROR: Invalid URL provided. Must start with http[s]://" >&2
        usage
        exit 1
        ;;
esac

# Find music directory. Use whatever is supplied in $3, otherwise use
# xdg-user-dir (if installed). If no xdg-user-dir, look for $HOME/Music.
# If no music directory found, fall back to $PWD.
if [ -z "$music_dir" ]
then
    if command -v xdg-user-dir >/dev/null 2>&1
    then
        music_dir=$(xdg-user-dir MUSIC)
    elif [ -d "$HOME/Music" ]
    then
        music_dir="$HOME/Music"
        echo "[$(basename "$0")] No 'xdg-user-dir' installed. Falling back to $music_dir"
    else
        music_dir="$PWD"
        echo "[$(basename "$0")] No music directory found. Falling back to $music_dir"
    fi
fi

# Get playlist JSON
echo "[$(basename "$0")] Getting playlist data"
playlist_json=$("$yt" --ignore-config --flat-playlist --dump-single-json "$url")

# Get name of playlist to use for $dirname
title=$(echo "$playlist_json" | "$jq" -r .title)
title="${title// /_}"   # Spaces to underscores
title="${title//[^a-zA-Z0-9_-]/}" # Delete non-word characters
title="${title#"${title%%[![:space:]]*}"}"  # Trim leading whitespace
title="${title%"${title##*[![:space:]]}"}"  # Trim trailing whitespace

dirname="$music_dir/$title"

[ -d "$dirname" ] || mkdir -p "$dirname"

# Pull down playlist
playlist=$(echo "$playlist_json" | "$jq" -r '.entries.[].url')
if [ -z "$playlist" ]
then
    echo "ERROR: No items found in playlist" >&2
    exit 1
fi

count=$(echo "$playlist_json" | "$jq" '.entries|length')
echo "[$(basename "$0")] Downloading $count items:"
echo "$playlist_json" | "$jq" -r '.entries.[].title' | sed "s/^/[$(basename "$0")] /"

# Send each url to an instance of yt-dlp
echo "[$(basename "$0")] Getting playlist items"
echo "$playlist" | xargs -P "$procs" -I{} \
    "$yt" --paths "$dirname" $opts {}
