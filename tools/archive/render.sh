#!/usr/bin/env bash
# Export The Archive from the checked-in plate, with no browser dependencies.
set -euo pipefail
cd "$(dirname "$0")"
out=../../public/brand/wallpaper
mkdir -p "$out"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

blood build --release -o "$tmp/archive"
ffmpeg -v error -i plate.png -f rawvideo -pix_fmt rgb24 - | "$tmp/archive" > "$tmp/frames"
frames=(ffmpeg -v error -y -f rawvideo -pix_fmt rgb24 -s 1672x941 -r 24 -i "$tmp/frames")

export_pair() {
  local name=$1 filter=$2 quality=$3
  shift 3
  "${frames[@]}" -vf "$filter" -frames:v 1 "$@"
  "${frames[@]}" -vf "$filter,scale=out_color_matrix=bt709:out_range=tv,format=yuv420p" \
    -an -c:v libx264 -crf "$quality" -preset medium -threads 10 -g 288 -sc_threshold 0 \
    -movflags +faststart -colorspace bt709 -color_trc bt709 -color_primaries bt709 \
    -bsf:v h264_metadata=colour_primaries=1:transfer_characteristics=1:matrix_coefficients=1 \
    -color_range tv "$tmp/$name.mp4"
  mv "$tmp/$name.mp4" "$out/"
}

export_pair scene 'crop=1672:940:0:0' 16 -c:v libwebp -quality 92 "$out/scene.webp"
export_pair archive 'scale=3840:2160:flags=lanczos,setsar=1' 14 "$out/archive.png"
export_pair archive-portrait 'crop=530:941:903:0,scale=2160:3840:flags=lanczos,setsar=1' 14 "$out/archive-portrait.png"
