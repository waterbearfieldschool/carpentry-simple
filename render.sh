#!/usr/bin/env bash
# Render every view of each toolbox variant (needs openscad and ImageMagick).
#   ./render.sh          both variants
#   ./render.sh 1x6      just the 1x6 version (toolbox.scad -> renders/)
#   ./render.sh 1x8      just the book's 1x8 version (1x8/toolbox-1x8.scad -> 1x8/renders/)
# Each renders/ folder gets color images and sheet.pdf, and renders/bw/ gets
# black and white pages plus toolbox-bw.pdf. PDFs are letter size, landscape.
set -euo pipefail
cd "$(dirname "$0")"

want=${1:-all}
case $want in 1x6|1x8|all) ;; *) echo "usage: $0 [1x6|1x8|all]" >&2; exit 2 ;; esac

failed=$(mktemp)
trap 'rm -f "$failed"' EXIT

# Run a command in the background, at most one per CPU.
job() {
    while (( $(jobs -rp | wc -l) >= $(nproc) )); do wait -n || true; done
    { "$@" || echo "$*" >> "$failed"; } &
}

finish() {  # wait for all jobs and stop if any failed
    wait
    if [[ -s $failed ]]; then echo "failed:" >&2; cat "$failed" >&2; exit 1; fi
}

# shoot <scad> <png> <view> <bw> <width px> <height px> <camera: tx,ty,tz,rx,ry,rz,distance>
# Draws at 2x; callers scale down to smooth the edges.
shoot() {
    openscad -q -o "$2" -D "view=\"$3\"" -D "bw=$4" \
        --imgsize="$(($5 * 2)),$(($6 * 2))" --camera="$7" \
        --projection=ortho --colorscheme=Tomorrow "$1"
}

color() {  # <scad> <folder> <view> <width> <height> <camera>
    shoot "$1" "$2/$3.png" "$3" false "$4" "$5" "$6"
    convert "$2/$3.png" -scale 50% "$2/$3.png"
}

bw() {     # <scad> <folder> <view> <camera>   one letter page at 300 dpi
    local out="$2/bw/$3.png"
    shoot "$1" "$out" "$3" true 3300 2550 "$4"
    # The level step turns OpenSCAD's shaded white into paper white and
    # leaves only a light gray on faces turned away from the light.
    convert "$out" -colorspace Gray -scale 50% -level 0%,70% \
        -units PixelsPerInch -density 300 "$out"
}

# A variant is: <scad> <folder> <cameras for color assembled, exploded,
# cutplan, sheet (color and bw), then bw assembled, exploded, cutplan>
v1x6=(toolbox.scad renders
      12.3,3.5,4.7,65,0,25,60  12,3.5,5.6,65,0,25,78  48,20.5,0,0,0,0,126
      47.1,38.4,0,0,0,0,220
      11.5,3.5,4.7,65,0,25,75  12,3.5,5.6,65,0,25,81  47.5,24.3,0,0,0,0,206)
v1x8=(1x8/toolbox-1x8.scad 1x8/renders
      12.3,4.4,5.3,65,0,25,62  12,2.6,6.1,65,0,25,84  48,21.4,0,0,0,0,128
      47.1,38.4,0,0,0,0,220
      11.5,4.4,5.3,65,0,25,77  12,2.6,6.1,65,0,25,88  47.5,25.2,0,0,0,0,210)

queue_bw() {     # <variant array name>
    local -n v=$1
    mkdir -p "${v[1]}/bw"
    job bw "${v[0]}" "${v[1]}" sheet     "${v[5]}"
    job bw "${v[0]}" "${v[1]}" assembled "${v[6]}"
    job bw "${v[0]}" "${v[1]}" exploded  "${v[7]}"
    job bw "${v[0]}" "${v[1]}" cutplan   "${v[8]}"
}

queue_color() {  # <variant array name>
    local -n v=$1
    job color "${v[0]}" "${v[1]}" assembled 1600 1000 "${v[2]}"
    job color "${v[0]}" "${v[1]}" exploded  1600 1000 "${v[3]}"
    job color "${v[0]}" "${v[1]}" cutplan   2000 1000 "${v[4]}"
    job color "${v[0]}" "${v[1]}" sheet     2200 1700 "${v[5]}"
}

pdfs() {   # <folder>
    convert "$1/sheet.png" -level 0%,97% -units PixelsPerInch -density 200 "$1/sheet.pdf"
    convert "$1"/bw/{sheet,assembled,exploded,cutplan}.png -compress Zip \
        -units PixelsPerInch -density 300 "$1/bw/toolbox-bw.pdf"
}

case $want in
    1x6) chosen=(v1x6) ;;
    1x8) chosen=(v1x8) ;;
    *)   chosen=(v1x6 v1x8) ;;
esac
# The black and white pages take longest, so they start first.
for c in "${chosen[@]}"; do queue_bw "$c"; done
for c in "${chosen[@]}"; do queue_color "$c"; done
finish
for c in "${chosen[@]}"; do declare -n v=$c; job pdfs "${v[1]}"; unset -n v; done
finish
for c in "${chosen[@]}"; do declare -n v=$c; ls -l "${v[1]}" "${v[1]}/bw"; unset -n v; done
