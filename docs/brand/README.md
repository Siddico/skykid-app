# Brand assets

| File | What it is |
| --- | --- |
| `icon-source.png` | The delivered photograph of the Pleiades, 1226x1226, untouched |
| `launcher-icons.png` | The generated launcher icons, at every density, plus the adaptive icon under a round and a squircle mask |
| `hero-01.png` … `hero-03.png` | Frames of the simulator stage's entrance |

Nothing here is redrawn. `docs/brand/icon-source.png` is the delivered file, and
every launcher icon in `android/app/src/main/res/mipmap-*` is a LANCZOS
downscale of it: `ic_launcher.png` at 48/72/96/144/192 for the legacy icon, and
`ic_launcher_background.png` at 108/162/216/324/432 for the adaptive icon's
background layer. The adaptive icon has no foreground layer, so the photograph
fills the whole icon and the launcher's mask crops it edge to edge.

To change the artwork, replace `icon-source.png` and re-run the icon pass; do
not retouch the photograph itself.
