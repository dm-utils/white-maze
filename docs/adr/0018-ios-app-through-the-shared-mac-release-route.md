# 0018 The iOS app: TestFlight builds through the shared Mac release route

Date: 2026-11-29. Status: accepted. Design: `docs/design-ios.md` (section 24). Board: #050.

## Context

The owner wants every White game in the App Store as soon as possible and asked the team to prepare as much as it can
without waiting for him (2026-11-29). White Maze was designed for phones in landscape from the start (ADR 0001,
ADR 0006), but phase 1 left native builds out (design 1.1, assumption A4: the phone test runs in a mobile browser).

Two proven routes to TestFlight exist in the series:

- White Sum: `.github/workflows/ios.yml`, Godot export on an Ubuntu runner, archive, signing and upload on a macOS
  runner, with six secrets and one variable in the repository (White Sum ADR 0007). Build 5 runs on the owner's iPhone.
- White Drift and White Tally: the shared repository `ios-release`: Godot export on the Linux VM, archive and signing on
  the owner's Mac in his desktop session, upload with the App Store Connect API key kept on the Mac. Its design for the
  remaining White games (`docs/design-white-games.md`) already lists White Maze with the values used here.

The repository is public and lives on a personal GitHub account, which has no organisation secrets; a GitHub secret
cannot be read back. White Maze differs from the puzzle games in ways that matter on a phone: landscape, a touch overlay
with sticks, a share button whose non-web path saves a file, a frame rate budget measured only in headless Chrome so far,
and an open phone test (#005) with two findings waiting on it (#021, #024).

## Decisions

D1. **TestFlight builds come from `ios-release` (`apps/white-maze`), as for White Drift; this repository gets no
workflow with secrets.** The signing identity and the API key already live on the Mac and serve every app of the team;
per app only an App ID and an App Store profile are new, and the API creates both after the owner's OK. One route for
all White games keeps renewal (certificate, profile, key) in one place.
  Rejected: a copy of White Sum's `ios.yml`, because the owner would have to put the same five secrets and the variable
  into one more public repository by hand from the original files, plus a new profile, and renew them there every year;
  it stays the documented fallback (design 24.3.1) for a long outage of the Mac.
  Rejected: both routes side by side, because their build numbers differ in kind (run number against UTC time) and an
  App Store Connect version line only accepts increasing numbers.

D2. **Bundle ID `nl.steefbeest.whitemaze`, name `White Maze`, SKU `white-maze`.** It replaces the "app id (later)
`com.st33f.whitemaze`" of ADR 0001. All published and planned apps of the owner use `nl.steefbeest.*` (White Sum,
White Drift, Idiomio, the Play apps), and an App ID can never be renamed.
  Rejected: `com.st33f.whitemaze` from White Kit ADR 0008, because it would be the only app outside the owner's
  namespace; amending the kit ADR is a kit card (already noted in `ios-release/docs/design-android.md` section 9).

D3. **iPhone only, landscape on both sides, never portrait, minimum iOS 16.0.** Orientation comes unchanged from
`project.godot` (sensor landscape). Safe area, status bar and home indicator need no new code: every screen already
uses the kit's safe area insets.
  Rejected: iPhone and iPad, because it needs 13-inch screenshots and a layout check; iPads run the iPhone app in
  compatibility mode until a later decision.

D4. **CI exports the iOS Xcode project on every push, unsigned, with a placeholder team id in the runner's copy of the
preset.** It catches a broken preset, missing icons or a portrait orientation long before a release.
  Rejected: relying on `release.sh --check` alone, because it only runs when someone starts it and needs the Mac.

D5. **No share button on iOS (and Android) for now.** `MazeChainShare.mode()` gives `sheet` on the web, `file` on
desktop and `none` on mobile native; with `none` the result screen has no share button and renders no share card.
Saving into `user://chains/` on iOS would land inside the app container, which the player cannot open.
  Rejected: exposing the app's files in the Files app, because it also exposes `profile.json` to the player for one
  image folder. Rejected for now: a native share sheet, because it needs an iOS plugin with native code; its own
  decision later.

D6. **The move stick is drawn only while a finger is on it (`MOVE_IDLE_RING := false`).** This is the advice of #021:
at the start of a level the idle ring covers Lilith on a phone. It is adopted before the owner's phone test because the
TestFlight build is that test (D7), and a known defect would spoil it; reverting is one constant.
  Rejected: waiting for the phone test, because the test would only confirm a defect the team has already seen.

D7. **The TestFlight build doubles as the native half of the phone test (#005); a pause overlay button shows or hides
the frame rate label for the session.** The budget stays that of design 18.10 (50 fps on a phone), measured on
l001, l006 and l009 in Safari and in the app; native below budget blocks external testers, web below budget does not
block the app.
  Rejected: a separate debug build with `--fps`, because `ios-release` builds the release configuration only and a
  second build variant doubles the signing work. Rejected: a hidden gesture, because the owner, who measures, would not
  find it.

D8. **App Privacy "Data Not Collected"; privacy manifest from Godot's preset; privacy pages on a new promo site
`white-maze.steefbeest.nl` in `pulse`, built with the shared `puzzle-site` like White Sum's (white-sum#010).** The
game has no network code; the profile, including its random device id, stays on the device.
  Rejected: one shared privacy page for all White games on `steefbeest.nl`, because the stored data differ per game and
  the per-site pattern of white-sum#010 already exists.

## Consequences

- Each signed build needs the owner logged in on the Mac and his OK for the upload; `--check` and the CI export need
  nothing from him.
- `ios-release` gets `apps/white-maze` with its own landscape `verify.mjs`; White Sum's files there stay unchanged. The
  White Cap family (landscape too) can reuse it.
- Switching to the fallback workflow later requires a new `config/version`, because its run numbers are lower than the
  UTC build numbers already uploaded.
- `ui/` changes (D5 to D7) wait until `feature/roofs-c` is merged; the preset, icons, tests and CI step (D3, D4) and the
  `ios-release` configuration (D1) can be built at once.
- Design 1.1 ("Android/iOS builds" out of scope) and assumption A4 are superseded for iOS by section 24.
- Before App Store review: a distinct icon, landscape store screenshots at 6.9 inch (needs a kit change or another
  capture route), the privacy page online, the owner's legal choices (design 24.18.3).
