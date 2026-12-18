# Thuraya

A native Flutter companion app for **Thuraya** (ثريا), the smart motorized
alt-azimuth telescope: a two-axis mount on a tripod, driven by two geared
stepper motors and an ESP32. The app reproduces the Skykid project site
(<https://skykid-rho.vercel.app/>) as native Flutter widgets and keeps the
interactive pointing simulator working.

Thuraya is the Arabic name for the Pleiades, the star cluster the mark aims at.
The display name is Thuraya everywhere people see it (launcher, header, splash);
the Dart package, the Android application id (`com.skykid.app`) and this
repository keep the Skykid name so existing installs and links keep working.

| | |
| --- | --- |
| ![Brand](docs/brand/brand-sheet.png) | ![Splash](docs/brand/splash-06-settled.png) |

| Simulator | Build guide | Firmware | Team |
| --- | --- | --- | --- |
| ![Simulator](docs/screenshots/simulator-phone.png) | ![Build guide](docs/screenshots/build-guide-phone.png) | ![Firmware](docs/screenshots/firmware-phone.png) | ![Team](docs/screenshots/team-desktop.png) |

## What it does

* **Simulator** — connect to the mount, pick a target, tap Go and watch the tube
  slew and track. The maths is the real pointing maths: Keplerian elements for
  the planets, local sidereal time, hour angle and the altitude/azimuth
  conversion, advanced on a frame ticker with a selectable clock speed
  (real time, ×60, ×600).
* **Build guide** — the sixteen-part project plan as a hand-drawn diagram; tap a
  part to read its "What to build" and "Done when" list.
* **Firmware** — the reference ESP32 sketch with a copy button.
* **Team** — the ten people behind the project.

The app follows the system light/dark appearance and can be toggled from the
header.

## Brand

The mark is the telescope from the project sketch, redrawn as clean vectors:
a tube on a tripod, aimed at the seven stars of the Pleiades. It is one drawing
in two forms — `assets/brand/thuraya_mark.svg` for artwork and
`lib/core/brand/thuraya_mark.dart` for the app, on the same 96x96 grid, so the
splash can animate the mount, the tube and the stars separately.

* **Name.** Display name Thuraya / ثريا. Android label `Thuraya`, header title
  `Thuraya – smart motorized telescope`, package id and repo unchanged.
* **Splash.** A widget, not an image: the stars arrive, the tripod rises from
  below, the tube swings down and settles, then the name comes up. It runs for
  2.2 s, fades into the app over 320 ms, opens settled when the system asks for
  reduced motion, and is skipped entirely by the tests.
* **Hero.** The simulator stage keeps the site's artwork and coordinates; the
  only change is an entrance that draws it in and settles the tube, ending on
  the exact resting pose so pointing behaviour and readouts are untouched.
* **Icons.** Legacy, adaptive and 512px icons are generated from the same mark.

Proof images, frames and the splash video live in `docs/brand/`.

## Project structure

```
lib/
├── main.dart                     # entry point
├── app.dart                      # MaterialApp, providers, content gate
├── core/
│   ├── brand/thuraya_mark.dart   # the mark, drawn as vectors
│   ├── sky_strings.dart          # every user-visible string
│   └── theme/
│       ├── sky_colors.dart       # the seven CSS variables, light + dark
│       ├── sky_theme.dart        # ThemeData built from the palette
│       ├── sky_layout.dart       # spacing, radii and breakpoints from the CSS
│       └── sky_typography.dart   # Patrick Hand / IBM Plex Sans / IBM Plex Mono
├── data/
│   ├── models/                   # BuildRole, RoleGroup, TeamMember, SkyObject,
│   │                             # FirmwareDoc, SkykidContent
│   └── repositories/
│       └── skykid_repository.dart# reads the bundled JSON, one seam for a future API
├── features/
│   ├── shell/                    # view (header, tab bar, frame) + viewmodel
│   ├── splash/                   # the animated opening screen
│   ├── simulator/
│   │   ├── model/                # astronomy.dart (pure maths), device_location.dart
│   │   ├── viewmodel/            # SimulatorViewModel (all simulator state)
│   │   └── view/                 # SimulatorView, StageView, SimControls
│   ├── build_guide/              # view + viewmodel + graph and detail widgets
│   ├── firmware/                 # view + viewmodel
│   └── team/                     # view + viewmodel
└── widgets/                      # shared, reusable widgets
assets/
├── brand/                        # the mark and lockup, SVG + a 512px icon
├── data/                         # build_guide.json, team.json, firmware.json,
│                                 # sky_objects.json
├── stage/                        # the three drawings of the telescope stage
├── build/                        # the project diagram, light and dark
└── google_fonts/                 # bundled typefaces (no network at runtime)
```

## Architecture

**MVVM with `provider`.** Each screen has a view model that owns its state and
logic; the views only read from it and forward gestures.

* **Model** — immutable data classes plus `SkykidRepository`, which reads
  `assets/data/*.json`. Swapping the repository for an HTTP client is the only
  change needed to load the content from a server later.
* **ViewModel** — `AppViewModel` (tab, appearance), `SimulatorViewModel`
  (connection, target, pointing loop, coordinates, status line),
  `BuildGuideViewModel` (open part), `FirmwareViewModel` (copy feedback),
  `TeamViewModel` (roster).
* **View** — `HomeShell` plus one view per tab. No logic in the widgets.

`provider` was chosen over Riverpod because the graph is small and linear: the
shell owns one `AppViewModel`, and the content gate creates the four screen view
models once the repository resolves. Dependencies are injected through
`MultiProvider`; there are no global singletons. `SimulatorViewModel` takes its
location resolver as a constructor argument, so the pointing loop is testable
without a device.

## Design decisions

**Native, not a WebView.** The site is a single static page. Wrapping it would
have shipped a browser in an app frame; the brief was the opposite — no address
bar, no browser chrome, instant start, offline. Every screen here is a widget
tree, and the content is bundled, so the app opens with no network at all.

**The telescope stage is the original artwork.** The site draws the stage as one
SVG whose viewBox is 1400×614: a hand-drawn sketch plus three animated overlays.
`assets/stage/` holds those exact three drawings, and `StageView` reproduces the
overlays at the coordinates the SVG uses — the tube rotates about (274, 228),
the azimuth dot travels on the ellipse around (278, 330), the phone overlays sit
at (885, 362) and (1045, 298), and the readouts sit at x = 28. Nothing was
redrawn by hand, so the drawing matches the site pixel for pixel at any width.

**The build diagram is the site's own SVG.** The site generates that diagram with
JavaScript. `assets/build/graph_light.svg` and `graph_dark.svg` are that
generator's exact output, with the stylesheet classes inlined as presentation
attributes and a light and a dark variant, rendered with `flutter_svg`. The node
rectangles in `BuildGraph` repeat the generator's geometry so taps and the
selection highlight land on the drawn nodes.

**Colours, type and spacing come from the CSS, not from estimates.**
`SkyColors` holds `--bg`, `--paper`, `--ink`, `--mute`, `--ind`, `--line` and
`--ok` for both themes; `SkyLayout` holds the page width, gutters, radii and the
media-query breakpoints; `SkyTypography` holds the families and the sizes the
stylesheet uses (`clamp(30px, 5vw, 46px)` for the title, 15px/1.55 for body
text, 26px for `h2`).

**Fonts are bundled.** Patrick Hand, IBM Plex Sans (400/500/600) and IBM Plex
Mono live in `google_fonts/` and are declared both as assets for `google_fonts`
and as families in `pubspec.yaml` (so `flutter_svg` can resolve the family used
by the diagram). Nothing is fetched at runtime.

**Content is data, not code.** The sixteen build-guide parts, the team roster,
the firmware listing and the sky-object list are JSON assets parsed into typed
models, so the copy can be updated without touching a widget.

## Responsive behaviour

| Width | Behaviour |
| --- | --- |
| `< 600` | single column; the build diagram scrolls horizontally inside its card (the site's own `min-width: 760px` rule); the control row wraps |
| `600 – 900` | team cards move to two and three columns; the diagram fits without scrolling |
| `> 900` | the page is centred at the site's 1100px measure; the team grid fills up to four columns; the title reaches its 46px cap |

The header, tab bar and every card keep the site's measurements at all widths,
and long content (the firmware listing, the diagram) scrolls inside its own card
rather than clipping.

## Build

Requirements: Flutter 3.50+ (Dart 3.14), JDK 17, Android SDK with platform 34+.

```bash
flutter pub get
flutter analyze          # no issues
flutter test             # 8 tests, all green
flutter build apk --release --split-per-abi --tree-shake-icons
```

The APKs are written to `build/app/outputs/flutter-apk/app-<abi>-release.apk`.
`--split-per-abi` emits one APK per architecture instead of a universal one, and
`--tree-shake-icons` replaces the 1.6 MB Material icon font with a subset that
only holds the four icons the app uses.

### APK builds

CI (`.github/workflows/android.yml`) builds four APKs on every push to `main`
and on every pull request, and uploads them as one artifact named
`skykid-apk`:

| File | ABIs inside | Installs on |
| --- | --- | --- |
| `app-arm64-v8a-release.apk` | arm64-v8a | nearly every phone from 2017 on |
| `app-armeabi-v7a-release.apk` | armeabi-v7a | older 32-bit ARM phones |
| `app-x86_64-release.apk` | x86_64 | emulators and x86 tablets |
| `skykid-universal-release.apk` | all three | any device, when you are not sure which file to pick |

The universal APK comes from the same command without `--split-per-abi`, so it
carries all three native libraries and is the largest of the four. To build it
locally:

```bash
flutter build apk --release --tree-shake-icons
```

All four are signed with the debug key (see above); add a keystore before
publishing anywhere.

### Next step

Over-the-air Dart updates are not wired up yet. The next step is
[Shorebird](https://shorebird.dev): `shorebird init`, then
`shorebird release android --artifact apk` for the build people install, and
`shorebird patch android` for later Dart-only changes.

### Tests

`test/behavior_test.dart` drives the app the way a person would:

1. the Connect chip toggles the connection;
2. picking a target selects it, enables Go, and an object under the horizon
   cannot be selected;
3. Go starts a slew, moves the readings, and settles into tracking;
4. the clock selector changes the simulated time rate (×600 measured against
   real time);
5. each of the four tabs opens its own screen;
6. the appearance toggle switches light and dark;
7. back returns to the first tab before it leaves the app.

`test/widget_test.dart` renders every tab at 390x844, 834x1112 and 1280x800 and
compares the result against the goldens in `test/goldens/`.

### Size

The bundled Flutter assets come to about 2.2 MB before icon tree-shaking, of
which the Material icon font is 1.6 MB and this app's own assets are about
0.33 MB: the four bundled typefaces (212 KB), the three stage drawings (59 KB),
the two diagram SVGs (40 KB) and the four JSON data files (18 KB).

Android configuration: `applicationId com.skykid.app`, `minSdk 24`,
`targetSdk 34`, `INTERNET` plus coarse/fine location (the "Use my location"
chip). The release build is signed with the debug key — add a keystore before
publishing.

## Limitations

* The Bluetooth link is not implemented: the simulator runs the pointing maths
  locally, exactly like the site does. `flutter_blue_plus` and the ESP32
  characteristics are described in the Build guide.
* The app is a companion to the project site, not a replacement for the
  firmware; the ESP32 sketch is reference material and is untested on hardware.
* The appearance toggle is not persisted across launches.
* No iOS folder: this build targets Android.
