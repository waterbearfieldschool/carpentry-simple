#!/usr/bin/env bash
# Render every view of toolbox.scad (needs openscad and ImageMagick).
#   renders/      color images, plus sheet.pdf
#   renders/bw/   black and white line art, plus toolbox-bw.pdf
# PDFs are letter size, landscape.
# Extra arguments go to openscad, e.g.  ./render.sh -D handle_d=1
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p renders/bw
extra=("$@")

# shoot <output> <view> <bw> <width px> <height px> <camera: tx,ty,tz,rx,ry,rz,distance>
# Draws at 2x; callers scale down to smooth the edges.
shoot() {
    openscad -q -o "$1" -D "view=\"$2\"" -D "bw=$3" "${extra[@]}" \
        --imgsize="$(($4 * 2)),$(($5 * 2))" --camera="$6" \
        --projection=ortho --colorscheme=Tomorrow toolbox.scad
}

color() {  # <view> <width> <height> <camera>
    shoot "renders/$1.png" "$1" false "$2" "$3" "$4"
    convert "renders/$1.png" -resize 50% "renders/$1.png"
}

bw() {     # <view> <camera>   one letter page at 300 dpi
    local out="renders/bw/$1.png"
    shoot "$out" "$1" true 3300 2550 "$2"
    # The level step turns OpenSCAD's shaded white into paper white and
    # leaves only a light gray on faces turned away from the light.
    convert "$out" -colorspace Gray -resize 50% -level 0%,70% \
        -units PixelsPerInch -density 300 "$out"
}

# Draw the views side by side, then build the PDFs from them.
pids=()
color assembled 1600 1000 12.3,3.5,3.9,65,0,25,60 & pids+=($!)
color exploded  1600 1000 12,3.5,4.8,65,0,25,77   & pids+=($!)
color cutplan   2000 1000 48,20.5,0,0,0,0,126     & pids+=($!)
color sheet     2200 1700 47.1,38.4,0,0,0,0,220     & pids+=($!)
bw sheet     47.1,38.4,0,0,0,0,220      & pids+=($!)
bw assembled 12.3,3.5,3.9,65,0,25,75  & pids+=($!)
bw exploded  12,3.5,4.8,65,0,25,81    & pids+=($!)
bw cutplan   47.5,22.5,0,0,0,0,206    & pids+=($!)
for pid in "${pids[@]}"; do wait "$pid"; done   # stops here if any view failed

convert renders/sheet.png -level 0%,97% -units PixelsPerInch -density 200 renders/sheet.pdf
convert renders/bw/{sheet,assembled,exploded,cutplan}.png -compress Zip \
    -units PixelsPerInch -density 300 renders/bw/toolbox-bw.pdf

ls -l renders renders/bw
