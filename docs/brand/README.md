# Brand assets

| File | What it is |
| --- | --- |
| `thuraya_mark.svg`, `thuraya_mark_dark.svg` | The badge: the telescope inside its two hand-drawn rings |
| `thuraya_badge_small.svg` | The small-size badge: one thicker ring, more air, for 24 and 48 px |
| `thuraya_logo.svg`, `thuraya_logo_dark.svg` | Mark plus wordmark, drawn as outlines |
| `icon_512.png` | Launcher icon at store size |
| `brand-sheet.png` | Logo on light and dark, icon sizes, icon on a phone |
| `splash-01..06*.png` | Six frames of the real splash, from `flutter test` |
| `splash.mp4` | The splash animation, 30 fps |

The Android launcher icons in `android/app/src/main/res/mipmap-*` are rendered
from the same badge. The mark itself is defined once in
`lib/core/brand/thuraya_mark.dart` and mirrored in the SVGs; change both
together. `test/splash_shots_test.dart` regenerates the frames and the video
sequence (tagged `golden`, so CI skips it).
