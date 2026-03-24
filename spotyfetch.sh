#!/usr/bin/env bash

set -e

DEST="$HOME/Music/Spotify"
TMP_CSV="/tmp/spotyfetch.csv"

echo "🎧 spotyfetch-lite"
echo "Paste Spotify playlist / liked songs CSV path:"
read -r INPUT

# detect if it's a file or link
if [[ -f "$INPUT" ]]; then
  CSV="$INPUT"
else
  echo "❌ Only CSV supported for now (export your playlist)"
  exit 1
fi

mkdir -p "$DEST"

echo "📥 Processing..."

tail -n +2 "$CSV" | while IFS=, read -r track_uri track_name album_name artist_names release_date duration popularity explicit added_by added_at genres record_label danceability energy key loudness mode speechiness acousticness instrumentalness liveness valence tempo time_signature; do
  artist=$(echo "$artist_names" | cut -d';' -f1 | tr -d '"')
  track_name=$(echo "$track_name" | tr -d '"')

  query="${artist} - ${track_name}"

  echo "⬇️  $query"

  yt-dlp "ytsearch1:$query" \
    --match-filter "duration < 600 & \!is_live" \
    --reject-title '(?i)live|remix|sped up|slowed|reverb|lyrics|amv|edit|cover|guitar|instrumental' \
    --no-playlist \
    -x --audio-format mp3 \
    --embed-thumbnail \
    --add-metadata \
    -o "$DEST/%(artist)s - %(title)s.%(ext)s" ||
    echo "⚠️ Failed: $query"

done

echo "✅ Done. Saved to $DEST"
