# App icon and launch screen v1 (T-4, Pist)

**Status:** **provisional, internal builds and TestFlight only.**

- D-032 allows no logo, wordmark or public use of a mark before trademark clearance (F-2). This icon has **no wordmark and no letters**: it's a generic Pist lap.
- Before the public App Store release, F-2's search should **also cover this figurative mark**, or the Founder should confirm that it's acceptable as a non-distinctive graphic.
- If the name and trademark result calls for a different mark, only this folder changes.

## The mark

The Home lap, reduced:
- A stadium lane, with your lap at **74 % in volt** and the remainder in dark lane grey.
- The **amber finish tick** at the start and finish line.
- A volt runner dot.
- Two faint lane lines.
- Background `#0B0D0C` (Pist bg).

It uses Pist colours only: volt for "you", amber only for par. It reads at 29 pt (58 px) as an open volt loop with a dot.

## Files

| Path | Use |
|---|---|
| `src/*.svg` | Masters: `icon-default`, `icon-dark` (transparent), `icon-tinted` (white on transparent), `launch-mark` |
| `AppIcon.appiconset/` | **Drop-in replacement** for `app/ios/Runner/Assets.xcassets/AppIcon.appiconset`. Same filenames and Contents.json as the Flutter template. 1024 has no alpha (App Store rule). |
| `ios18/` | **Do not use** (2026-11-29). The rasterizer filled the transparent background white, so these dark and tinted variants are wrong. E2 kept the multi-size set, so they aren't needed. Re-export them with real transparency if the project ever adopts them. |
| `LaunchImage.imageset/` | Drop-in for `Assets.xcassets/LaunchImage.imageset`: the empty lap with the amber tick, **opaque on `#0B0D0C`** (fixed 2026-11-29: the first export had a white fill), at 200/400/600 px (200 pt square). It matches the storyboard background, so it's seamless. |

## Launch screen (LaunchScreen.storyboard)

- **Background:** `#0B0D0C` (sRGB 11/13/12), in both light and dark appearance. The app opens dark by default.
- **Image:** `LaunchImage` at 200×200 pt, centred both ways, aspect fit.
- **Content:** no text and no wordmark (D-032), no spinner and no animation.
- **Hand-off:** Flutter's first frame should match. Home's lap later draws in with `motion.pist.lapTrace`, so the empty launch lap "fills" into the real one.

All the art is original vector work, made from Pist tokens. No fonts or third-party assets are used.
