#!/usr/bin/env bash
# Convert phone videos (variable frame rate) to constant 30 fps for editing.
#
# Usage:
#   video-to-cfr30.sh [options] [INPUT_DIR_OR_FILES...]
#
# Options:
#   -o DIR       Output directory (default: ./cfr30)
#   -r HEIGHT    Downscale, e.g. -r 1080 or -r 1440 (default: keep 4K).
#                1080 converts about twice as fast as 4K.
#   -q N         Quality (lower = better/bigger). Default 20. Try 24-26 for smaller files
#   -s           Force software encoding (libx265, much slower)
#   -h           Help
#
# Examples:
#   video-to-cfr30.sh                         # convert every .mp4 in this folder
#   video-to-cfr30.sh -o ~/Videos/cfr30       # write output to another disk
#   video-to-cfr30.sh -r 1080 -o ~/Videos/cfr30   # 1080p, ~2x faster
#   video-to-cfr30.sh PXL_20261128_131120949.mp4
#
# The originals are never modified or deleted. Already converted files are
# skipped, so you can stop it (Ctrl+C) and launch it again later.

set -uo pipefail

FPS=30
OUT_DIR="./cfr30"
QUALITY=20
RESOLUTION=""
FORCE_SOFTWARE=0
VAAPI_DEVICE="/dev/dri/renderD128"

usage() { sed -n '2,22p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-0}"; }

while getopts "o:q:r:sh" opt; do
  case "$opt" in
    o) OUT_DIR="$OPTARG" ;;
    q) QUALITY="$OPTARG" ;;
    r) RESOLUTION="$OPTARG" ;;
    s) FORCE_SOFTWARE=1 ;;
    h) usage 0 ;;
    *) usage 1 ;;
  esac
done
shift $((OPTIND - 1))

collect_inputs() {
  local arg
  [ $# -eq 0 ] && set -- .
  for arg in "$@"; do
    if [ -d "$arg" ]; then
      find "$arg" -maxdepth 1 -type f \( -iname '*.mp4' -o -iname '*.mov' \) | sort
    elif [ -f "$arg" ]; then
      echo "$arg"
    else
      echo "Not found: $arg" >&2
    fi
  done
}

duration_of() {
  ffprobe -v error -show_entries format=duration -of csv=p=0 "$1" 2>/dev/null
}

free_bytes_in() {
  df --output=avail -B1 "$1" | tail -1
}

encode_hardware() {  # input output
  ffmpeg -hide_banner -nostdin -loglevel error -stats -y \
    -noautorotate \
    -hwaccel vaapi -hwaccel_device "$VAAPI_DEVICE" -hwaccel_output_format vaapi \
    -i "$1" \
    -map 0:v:0 -map '0:a?' -map_metadata 0 \
    -vf "fps=${FPS}${RESOLUTION:+,scale_vaapi=w=-2:h=$RESOLUTION}" -fps_mode cfr \
    -c:v hevc_vaapi -qp "$QUALITY" \
    -c:a copy \
    -movflags +faststart \
    "$2"
}

encode_software() {  # input output
  ffmpeg -hide_banner -nostdin -loglevel error -stats -y \
    -noautorotate \
    -i "$1" \
    -map 0:v:0 -map '0:a?' -map_metadata 0 \
    -vf "fps=${FPS}${RESOLUTION:+,scale=-2:$RESOLUTION}" -fps_mode cfr \
    -c:v libx265 -preset fast -crf "$QUALITY" \
    -x265-params log-level=error \
    -c:a copy \
    -movflags +faststart \
    "$2"
}

same_duration() {  # input output (within 1 s)
  local in_dur out_dur
  in_dur=$(duration_of "$1"); out_dur=$(duration_of "$2")
  [ -n "$out_dur" ] || return 1
  awk -v a="$in_dur" -v b="$out_dur" 'BEGIN { d = a - b; if (d < 0) d = -d; exit !(d < 1.0) }'
}

# Compare the first seconds of both files (PSNR). A garbled picture
# (e.g. green frames) scores far below 25 dB; a good encode scores 30+.
same_picture() {  # input output
  local psnr
  psnr=$(ffmpeg -hide_banner -nostdin -noautorotate -t 3 -i "$2" -noautorotate -t 3 -i "$1" \
    -filter_complex "[0:v]scale=480:270,format=yuv420p[a];[1:v]fps=${FPS},scale=480:270,format=yuv420p[b];[a][b]psnr" \
    -f null - 2>&1 | sed -n 's/.*PSNR.* average:\([0-9.inf]*\).*/\1/p' | tail -1)
  echo "      Picture check: PSNR ${psnr:-?} dB"
  [ "$psnr" = "inf" ] && return 0
  awk -v p="${psnr:-0}" 'BEGIN { exit !(p >= 25) }'
}

output_is_valid() {  # input output
  same_duration "$1" "$2" && same_picture "$1" "$2"
}

convert_one() {  # input
  local input="$1" name output tmp needed
  name=$(basename "${input%.*}")_cfr${FPS}${RESOLUTION:+_${RESOLUTION}p}
  output="$OUT_DIR/${name}.mp4"
  tmp="$OUT_DIR/.${name}.part.mp4"

  if [ -f "$output" ]; then
    echo "SKIP  $name (already converted)"
    return 0
  fi

  # Output can be almost as big as the original, so require that much space.
  needed=$(stat -c %s "$input")
  if [ "$(free_bytes_in "$OUT_DIR")" -lt "$needed" ]; then
    echo "STOP  Not enough free space in $OUT_DIR for $name (needs ~$((needed / 1024**3)) GB)." >&2
    echo "      Free up space or use -o to write to another disk." >&2
    return 2
  fi

  echo "START $name  ($(date +%H:%M))"
  local ok=1
  if [ "$FORCE_SOFTWARE" -eq 0 ]; then
    encode_hardware "$input" "$tmp" && ok=0
    if [ $ok -ne 0 ]; then
      echo "      Hardware encoding failed, retrying with software (slow)..." >&2
    fi
  fi
  if [ $ok -ne 0 ]; then
    encode_software "$input" "$tmp" && ok=0
  fi

  if [ $ok -eq 0 ] && output_is_valid "$input" "$tmp"; then
    mv "$tmp" "$output"
    echo "DONE  $name -> $output  ($(date +%H:%M))"
    return 0
  fi

  rm -f "$tmp"
  echo "FAIL  $name" >&2
  return 1
}

main() {
  command -v ffmpeg >/dev/null || { echo "ffmpeg is not installed." >&2; exit 1; }
  mkdir -p "$OUT_DIR"
  trap 'echo; echo "Interrupted. Run the script again to continue."; rm -f "$OUT_DIR"/.*.part.mp4; exit 130' INT TERM

  local failed=0 input status
  while IFS= read -r input; do
    convert_one "$input"; status=$?
    [ $status -eq 2 ] && exit 2
    [ $status -ne 0 ] && failed=$((failed + 1))
  done < <(collect_inputs "$@")

  echo
  if [ $failed -eq 0 ]; then echo "All done."; else echo "$failed file(s) failed."; exit 1; fi
}

main "$@"
