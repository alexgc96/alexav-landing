#!/bin/sh
# Rebuild the dithered background art in assets/img from the originals.
# Optional (the PNGs are committed). Run from the repo root; needs ImageMagick 6.
set -e
T=$(mktemp -d)
INK='#2b1350'
PAPER='#fbf8f4'

# Dither to 1 bit, make one tone transparent, tint the other, and double with
# nearest-neighbour. The CSS shows each PNG at half size so the dots stay crisp.
dither() { # in out drop-tone keep-tone tint
  convert "$1" -colorspace Gray -dither FloydSteinberg -remap pattern:gray50 -colorspace sRGB \
    -transparent "$3" -fill "$5" -opaque "$4" -sample 200% -strip "PNG32:$2"
}
# four-point star at x,y with radius r
star() { echo "polygon $1,$(($2-$3)) $(($1+$3/4)),$(($2-$3/4)) $(($1+$3)),$2 $(($1+$3/4)),$(($2+$3/4)) $1,$(($2+$3)) $(($1-$3/4)),$(($2+$3/4)) $(($1-$3)),$2 $(($1-$3/4)),$(($2-$3/4))"; }

# 1. Saint Apollonia (Zurbaran, c. 1636), ink on light. Works from a hand-cut PNG of the figure
#    (transparent background). She is crisp inside her silhouette; outside it a dithered purple halo
#    glows off the shape in every direction and thins to paper, so the plate dissolves into the page.
M=assets/originals/zurbaran-santa-apolonia-MASKED.png
CROP=700x875+100+60 # head to below the apron; the figure is 420x525 on the canvas
PAD=80              # room for the halo on the left, right and top
PADB=60             # and below (the crop ends mid-apron, see CUT)
W=$((420+2*PAD)); H=$((525+PAD+PADB)) # 580x665: the page img is 138.1% of the figure box, see .hero-plate img
GLOW=34             # halo blur radius in px: raise for a longer, softer glow
INKMAX=0.7          # halo density right at her edge (0..1)
# The crop ends mid-apron. Fading her out left a ruler-flat line where the last dots stop, so instead she is
# cut off along a curved, slightly ragged edge (an ellipse + low-frequency noise) and the halo wraps that
# edge just like it wraps the rest of her silhouette. CUT = where the cut falls (% of the ellipse, ~how high
# up the apron), RAG = how much the edge wobbles; -seed changes its shape.
CUT=80%
RAG=0.3
convert -size ${W}x${H} -define gradient:center=$((W/2)),$((PAD+245)) -define gradient:radii=360,350 radial-gradient:black-white \
  \( -size $((W/4))x$((H/4)) -seed 5 plasma:fractal -colorspace Gray -blur 0x2 -auto-level -resize "${W}x${H}!" \) \
  -compose Mathematics -define compose:args=0,$RAG,1,-$(echo "$RAG/2" | bc -l) -composite \
  -threshold "$CUT" -negate -colorspace Gray "$T/cut.png"
convert $M -crop $CROP +repage -resize '420x525!' -background white -alpha remove -alpha off \
  -colorspace Gray -level 2%,85%,1.35 -unsharp 0x1 -background white -extent ${W}x${H}-$PAD-$PAD "$T/figure.png"
# Her silhouette (white = her), cleaned of the cut's specks and hairlines, placed on the same canvas, then trimmed by CUT
convert $M -crop $CROP +repage -resize '420x525!' -alpha extract -threshold 50% -morphology Open Disk:1 \
  -background black -extent ${W}x${H}-$PAD-$PAD "$T/cut.png" -compose Multiply -composite -blur 0x1 "$T/shape.png"
# Halo: the silhouette blurred outwards, remapped so it is densest at her edge and gone past ~2x GLOW
convert "$T/shape.png" -blur 0x$GLOW -level 3%,50% -evaluate multiply $INKMAX -negate "$T/halo.png"
# Her over the halo (shape as mask)
convert "$T/halo.png" "$T/figure.png" "$T/shape.png" -composite -white-threshold 96% -colorspace Gray "$T/saint.png"
dither "$T/saint.png" assets/img/bg-apolonia.png white black "$INK"

# Molar cut out of Hunter's plate (1771): flood-fill the paper, keep the rest as a mask
convert assets/originals/hunter-1771-plate14-fig22.jpg -colorspace Gray -level 12%,70% "$T/tooth.png"
convert "$T/tooth.png" -blur 0x1 -bordercolor white -border 10 -colorspace sRGB -fuzz 12% -fill red \
  -floodfill +0+0 white -shave 10x10 -fuzz 0 -fill white +opaque red -fill black -opaque red \
  -morphology Open Disk:3 "$T/mask.png"
convert "$T/tooth.png" "$T/mask.png" -alpha off -compose CopyOpacity -composite -trim +repage "$T/molar.png"

# 2. Molar with stars, ink on light
convert -size 160x216 xc:white \( "$T/molar.png" -resize x200 \) -gravity center -compose over -composite \
  -gravity none -fill '#333333' -draw "$(star 19 50 8)" -draw "$(star 141 30 5)" -draw "$(star 144 171 6)" "$T/plate.png"
dither "$T/plate.png" assets/img/bg-molar.png white black "$INK"

# 3. Moon and molar, light on dark. The inner (top) edge of the crescent is blurred
#    and noised so that it breaks up into grain like everything else.
convert -size 360x450 xc:black -fill white -draw 'circle 180,240 180,390' "$T/disc.png"
convert -size 360x450 xc:white -fill black -draw 'circle 180,182 180,328' -blur 0x7 \
  -seed 7 -attenuate 0.9 +noise Gaussian -colorspace Gray "$T/bite.png"
convert "$T/disc.png" "$T/bite.png" -compose Multiply -composite -level 28%,100% "$T/moon.png"
convert \( -size 320x320 radial-gradient:'#1a1a1a-#000000' -background black -gravity center -extent 360x450-0-8 \) "$T/moon.png" -compose Lighten -composite \
  \( "$T/molar.png" -channel RGB -level 0%,85%,1.5 +channel -resize x230 \) -gravity center -geometry +0-25 -compose over -composite \
  -gravity none -fill white -draw "$(star 70 120 11)" -draw "$(star 292 92 7)" -draw "$(star 305 190 5)" -draw "$(star 52 230 5)" \
  -resize 240x300 -crop 240x230+0+40 +repage "$T/night.png"
dither "$T/night.png" assets/img/bg-luna.png black white "$PAPER"

# 4. Sea at a low sun (photo), full background for the treatment index. Same 1-bit dither as the
#    rest, tinted SOFT. The level curve lifts the dark water so the glints and the sun read as paper.
SOFT='#a68dd2' # a touch stronger than --soft: the cards sit over most of the sea, so the visible part must carry
convert assets/originals/sea-sunset.jpg -resize '720x405!' -colorspace Gray -level 0%,60%,1.4 -unsharp 0x1 \
  -dither FloydSteinberg -remap pattern:gray50 -colorspace sRGB \
  -transparent white -fill "$SOFT" -opaque black -sample 200% -strip -colors 2 PNG8:assets/img/bg-mar.png

# 5. Share previews (og:image, 1200x630) for WhatsApp, iMessage, etc.: the dithered sea full bleed (native size, so
#    the dots stay crisp) with the copy on a bordered paper card, like the service cards over the sea on the site.
#    Name set in system fonts that sit close to the site's (Avenir Next Condensed for Barlow Condensed,
#    Baskerville Italic for Cormorant). Optional; the PNGs are committed. macOS fonts.
og() { # lang-suffix caption tagline
  convert -size 1200x630 xc:"$PAPER" \( assets/img/bg-mar.png -crop 1200x630+120+120 +repage \) -compose over -composite \
    -fill "$PAPER" -stroke "$INK" -strokewidth 2 -draw 'rectangle 214,64 986,566' -stroke none \
    -gravity North -fill "$INK" -font Courier -pointsize 20 -kerning 3 -annotate +0+130 "$2" \
    -font Avenir-Next-Condensed-Demi-Bold -pointsize 132 -kerning 0 -annotate +0+180 'DRA. ALEXA' -annotate +0+300 'VILLALOBOS' \
    -fill '#674692' -font Baskerville-Italic -pointsize 54 -annotate +0+458 "$3" \
    -colors 32 -strip "PNG8:assets/img/og-$1.png"
}
og es 'CIRUJANA DENTISTA / ENSENADA, B.C.' 'con precisión y calma.'
og en 'DENTAL SURGEON / ENSENADA, B.C.' 'with precision and calm.'

rm -r "$T"
