#!/bin/bash

# ====================================================================================================
# yt_trans.sh
# Download Czech auto-generated subtitles and convert them to plain text.
# Usage: yt_trans.sh <class> <number> <url>
# ====================================================================================================

# Output directory and arguments.
CLASS="$1"
NUMBER="$2"
URL="$3"
DEST="$HOME/desktop/uni/SEM3/transcripts/$CLASS"

mkdir -p "$DEST" && cd "$DEST" || exit 1

# Download subtitles and strip timestamps and markup.
yt-dlp --no-playlist --skip-download --write-auto-sub --sub-lang "cs" --sub-format "vtt" -o "${CLASS}_${NUMBER}.%(ext)s" "$URL"
sed -E 's/\r//g; /^[0-9]{2}:/d; /^WEBVTT/d; /^Kind:/d; /^Language:/d; s/<[^>]*>//g; /^[[:space:]]*$/d' "${CLASS}_${NUMBER}".cs.vtt | uniq >"${CLASS}_${NUMBER}".txt


# ====================================================================================================
