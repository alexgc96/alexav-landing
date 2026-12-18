# Alexa Villalobos landing page
This is a mockup site for Dra Alexa who is very cool. 
stack is: 
- vanilla css/js/html
- no buildstep at all! just a plain site so its easy to host and preview anywhere.
- static by design , no php or forms.

## Art direction
"The Apollonia Archive": clinical conversion UI with historical/esoteric figure plates.
Dither belongs to the artwork, not every UI surface. Keep the public copy clear and clinical.
Alexa's approved portrait and biography are still TODO in both language pages.

## Before launch
- Both pages carry `noindex, nofollow` (draft): remove it once Alexa approves and the domain is live.
- `og:image` points at the GitHub Pages host: swap it for the real domain, and add canonical + hreflang (see the TODO in the head).
- Share previews are `assets/img/og-es.png` / `og-en.png`, built by the last step of `assets/originals/dither.sh`.

## Layout
```
index.html            Spanish (canonical), served at /
en/index.html         English, served at /en/
assets/css/style.css  shared styles
assets/js/main.js     service modals + their copy (both languages)
assets/img/           web-ready images (resized, .webp)
assets/originals/     source art, photos and logos, never linked from the pages
                      (dither.sh there rebuilds the background art; optional)
```
A markup change in one HTML page needs the same change in the other.

## Preview
`python3 -m http.server` then open http://localhost:8000
(double-clicking the file works too, except the EN/ES switch, which needs a server.)


