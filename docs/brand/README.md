# Brand assets

| File | What it is |
| --- | --- |
| `thuraya_logo_06.png` | The delivered artwork, 1024x1021, untouched |
| `icon_512.png` | The launcher icon at store size: the artwork on paper, cropped to its ink |
| `brand-sheet.png` | The artwork, the icon sizes, the icon on a phone, and the film's first and last frame |
| `splash.mp4` | The brand film, played by the app exactly as delivered |
| `splash-first-frame.png`, `splash-last-frame.png` | Frame 0 and frame 89 of that film |

Nothing here is redrawn. `assets/brand/thuraya_logo_06.png` is the user's own
drawing, and every launcher icon in `android/app/src/main/res/mipmap-*` is a
LANCZOS downscale of it, cropped to its ink and centred on paper. To change the
artwork, replace the PNG and re-run the icon pass; do not retrace it.
