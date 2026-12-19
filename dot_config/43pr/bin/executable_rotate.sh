#!/usr/bin/env bash
# rotate.sh — rotate images, GIFs and videos in place (the original is replaced).
# Also clears the wallpaper picker's cached thumbnail so it gets rebuilt.

set -euo pipefail

usage() {
    cat <<'EOF'
Usage: rotate.sh [direction] FILE...

Rotates each FILE in place. The original is replaced.

Direction (default: left):
  -l, --left     90° counterclockwise
  -r, --right    90° clockwise
  -f, --flip     180°
  -d, --deg N    any angle in degrees, clockwise (images only; videos need 90/180/270)

Works on:
  images  jpg jpeg png webp bmp tiff avif heic
  gifs    gif (every frame, stays animated)
  videos  mp4 mkv webm mov (audio is kept untouched)

Examples:
  rotate.sh photo.jpeg                 # turn left
  rotate.sh -r clip.mp4                # turn right
  rotate.sh -f *.png                   # flip several files
  rotate.sh -d 45 art.png              # 45° clockwise
EOF
}

die() { echo "rotate.sh: $*" >&2; exit 1; }

deg=-90
files=()
while (( $# )); do
    case "$1" in
        -h|--help)  usage; exit 0 ;;
        -l|--left)  deg=-90 ;;
        -r|--right) deg=90 ;;
        -f|--flip)  deg=180 ;;
        -d|--deg)   [[ $# -ge 2 && "$2" =~ ^-?[0-9]+([.][0-9]+)?$ ]] || die "--deg needs a number"
                    deg="$2"; shift ;;
        --)         shift; files+=("$@"); break ;;
        -*)         die "unknown option: $1 (see rotate.sh --help)" ;;
        *)          files+=("$1") ;;
    esac
    shift
done

(( ${#files[@]} )) || { usage; exit 1; }

# Normalise the angle to 0..359 for the video check
norm=$(awk -v d="$deg" 'BEGIN { n = d % 360; if (n < 0) n += 360; print n }')

wall_root="$HOME/Pictures/Wallpapers"
thumbs="$HOME/.cache/quickshell/thumbs"
frames="$HOME/.cache/43pr/gif-frames"

clear_thumbs() {
    local f="$1" rel
    case "$f" in
        "$wall_root"/*) rel="${f#"$wall_root"/}" ;;
        *) return 0 ;;
    esac
    rm -f "$thumbs/$rel" "$thumbs/$rel.preview.gif"
    local base; base="$(basename "$(dirname "$f")")-$(basename "${f%.*}").png"
    rm -f "$frames/$base"
}

rotate_one() {
    local f; f="$(realpath -e -- "$1" 2>/dev/null)" || { echo "skip: not found: $1" >&2; return 1; }
    [[ -f "$f" ]] || { echo "skip: not a file: $1" >&2; return 1; }
    [[ -w "$f" && -w "$(dirname "$f")" ]] || { echo "skip: no write permission: $1" >&2; return 1; }

    local name ext dir tmp
    name="$(basename "$f")"
    ext="${name##*.}"; ext="${ext,,}"
    dir="$(dirname "$f")"
    # Temp file sits next to the original (videos can be big; /tmp is RAM)
    # and has no media extension, so the thumbnail watcher ignores it.
    tmp="$(mktemp -p "$dir" ".rotate.XXXXXX")"
    trap 'rm -f "$tmp"' RETURN

    case "$ext" in
        jpg|jpeg|png|webp|bmp|tif|tiff|avif|heic)
            command -v magick >/dev/null || die "needs imagemagick (pacman -S imagemagick)"
            local q=(); [[ "$ext" == jpg || "$ext" == jpeg ]] && q=(-quality 95)
            # -auto-orient first so a hidden EXIF rotation doesn't stack with ours
            magick "$f" -auto-orient -background none -rotate "$deg" "${q[@]}" "$ext:$tmp"
            ;;
        gif)
            command -v magick >/dev/null || die "needs imagemagick (pacman -S imagemagick)"
            magick "$f" -coalesce -background none -rotate "$deg" -layers optimize "gif:$tmp"
            ;;
        mp4|m4v|mkv|webm|mov)
            command -v ffmpeg >/dev/null || die "needs ffmpeg (pacman -S ffmpeg)"
            local vf
            case "$norm" in
                90)  vf="transpose=1" ;;
                270) vf="transpose=2" ;;
                180) vf="hflip,vflip" ;;
                0)   echo "skip: 0° rotation: $name"; return 0 ;;
                *)   echo "skip: videos only rotate by 90/180/270: $name" >&2; return 1 ;;
            esac
            local fmt venc
            case "$ext" in
                mp4|m4v) fmt=mp4;      venc=(-c:v libx264 -crf 18 -preset medium -pix_fmt yuv420p -movflags +faststart) ;;
                mov)     fmt=mov;      venc=(-c:v libx264 -crf 18 -preset medium -pix_fmt yuv420p -movflags +faststart) ;;
                mkv)     fmt=matroska; venc=(-c:v libx264 -crf 18 -preset medium) ;;
                webm)    fmt=webm;     venc=(-c:v libvpx-vp9 -crf 30 -b:v 0 -row-mt 1) ;;
            esac
            # Drop any rotation tag from the source so players don't rotate twice
            ffmpeg -nostdin -hide_banner -loglevel error -stats -y -display_rotation:v:0 0 -i "$f" \
                -map 0:v:0 -map '0:a?' -vf "$vf" "${venc[@]}" -c:a copy \
                -metadata:s:v:0 rotate=0 -f "$fmt" "$tmp" \
              || ffmpeg -nostdin -hide_banner -loglevel error -stats -y -i "$f" \
                -map 0:v:0 -map '0:a?' -vf "$vf" "${venc[@]}" -c:a copy \
                -metadata:s:v:0 rotate=0 -f "$fmt" "$tmp"
            ;;
        *)
            echo "skip: unsupported type .$ext: $name" >&2; return 1 ;;
    esac

    [[ -s "$tmp" ]] || { echo "failed: $name" >&2; return 1; }
    chmod --reference="$f" "$tmp"
    mv -f "$tmp" "$f"            # replaces the original
    clear_thumbs "$f"
    echo "rotated ${deg}°: $name"
}

status=0
for f in "${files[@]}"; do
    rotate_one "$f" || status=1
done
exit "$status"
