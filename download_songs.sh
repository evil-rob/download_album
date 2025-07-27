#!/usr/bin/env bash

usage()
{
    echo "Usage: $(basename "$0") <URL> [n]" >&2
}

[ "$1" = "-h" ] && { usage; exit; }

url="${1:-x}"
procs="${2:-1}"
yt=$(command -v yt-dlp)
music_dir=$(xdg-user-dir MUSIC)

[ "$url" = "x" ] && { echo "ERROR: No URL provided" >&2; usage; exit 1; }

# Get name of playlist to use for $dirname
echo "[$(basename "$0")] Geting name of playlist"
dirname=$("$yt" --ignore-config \
    --skip-download --playlist-items 1 --restrict-filenames \
    --get-filename -o "%(playlist_title)s" "$url")

opts="--ignore-config --format ba[ext=m4a] --output %(title)s.%(ext)s \
    --restrict-filenames --no-mtime --embed-thumbnail --no-progress"

[ -d "$dirname" ] || mkdir -p "$dirname"

# Pull down playlist
echo "[$(basename "$0")] Getting playlist data"
playlist=$("$yt" --flat-playlist --get-url "$url")

# Send each url to an instance of yt-dlp
echo "[$(basename "$0")] Getting playlist items"
echo "$playlist" | xargs -P "$procs" -I{} \
    "$yt" --paths "$music_dir/$dirname" $opts {}
