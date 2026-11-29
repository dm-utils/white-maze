# White Maze - design, section 24: the iOS app (TestFlight)

Status: designed 2026-11-29 (ADR 0018), not built. Section 24 of `docs/design.md`. Scope: the game as it is on the web,
as a native iPhone app in landscape, signed and uploaded to TestFlight for the owner (internal group) first and external
testers later. An App Store release is a later step (24.18.3); nothing here has to be redone for it.

Model: White Sum's iOS build (White Sum `docs/design.md` section 16, ADR 0007; build 5 tested on the owner's iPhone on
2026-11-24) for the preset, icons, privacy and store texts, and White Drift for the release route (`ios-release`,
`apps/white-drift`). O = owner, D = developer, T = tester, PL = project lead.

## 24.1 Assumptions

| # | Assumption | If wrong |
|---|---|---|
| I1 | Godot 4.7.2 on Linux exports an iOS Xcode project with `application/export_project_only` (proven by White Sum and White Drift). | Stop and report to PL; nothing in this section works without it. |
| I2 | With `display/window/handheld/orientation=4` (sensor landscape) Godot writes `UISupportedInterfaceOrientations` with exactly `UIInterfaceOrientationLandscapeLeft` and `UIInterfaceOrientationLandscapeRight`; a `~ipad` key, if written, holds the same two. | D records what the first export writes (24.20) and reports to the architect before pinning anything else. |
| I3 | An iPhone with a Dynamic Island reports in landscape a safe area of about 59 pt left and right and 21 pt at the bottom, nothing at the top (status bar hidden). On a 2556 x 1179 screen that is a canvas of 1561 x 720 with insets of about 108, 0, 108, 38 viewport units. Values from knowledge up to mid 2026, not measured. | Only the screenshot scenarios of 24.8 change; the code reads the real safe area. |
| I4 | The game sends nothing over the network. Checked 2026-11-29 on `develop`: `JavaScriptBridge` is used only behind `OS.has_feature("web")` (`ui/main.gd`, and `MazeChainShare.share` is only called on the web path of `ui/overlays.gd`); no `HTTPRequest`, `HTTPClient`, `StreamPeer*`, `WebSocket*`, `PacketPeer*` or `OS.shell_open` in `ui/`, `sim/` or White Kit. Files written: `user://profile.json`, and `user://chains/*.png` when an image is saved outside the web. | 24.11 and the privacy answers in `docs/store-listing.md` must be redone. |
| I5 | The Mac route of `ios-release` (build keychain, App Store Connect API key with role App Manager) can create a bundle ID and an App Store profile, as it did for White Drift. | Fallback by hand on the developer website (24.18.1, step 2 and 4). |
| I6 | The game tests finish within the 300 s limit of `ios-release/lib/white-prepare.sh` on the VM (the suite has about 2000 checks). | T2 adds an optional time limit argument to `white-prepare.sh` (default 300, the other games unchanged). |
| I7 | GL Compatibility renders on iOS as on White Sum (same engine, same renderer, build 5 works). | Report; no renderer change without a new ADR. |
| I8 | Baked chunk textures (`MazeStaticBake`, `SubViewport` with `UPDATE_ONCE`, design 18.19) survive the app going to the background and back. Not proven. | Check C9; fix by baking again on `NOTIFICATION_APPLICATION_RESUMED`, the same fix as the WebGL context restore of #024. |

## 24.2 Identity

| Field | Value |
|---|---|
| Bundle ID | `nl.steefbeest.whitemaze` (ADR 0018 D2; replaces the "app id (later)" of ADR 0001) |
| Name on the home screen and in App Store Connect | `White Maze` (from `config/name`) |
| SKU | `white-maze` |
| Xcode project and scheme name (`XCODE_NAME`) | `WhiteMaze` |
| Primary language | English (U.K.); second localisation Dutch |
| Version (`CFBundleShortVersionString`) | `application/config/version` of `project.godot`, now `0.1.0`; raised by hand for a new TestFlight line |
| Build (`CFBundleVersion`) | Written by `ios-release`: UTC time `yymmddHHMM` of the build (ios-release ADR 005) |
| Minimum iOS | 16.0 |
| Devices | iPhone only |
| Team | The owner's team; its ID is in `ios-release/config.env`, never in this repository |

If the name `White Maze` is taken in App Store Connect, the owner picks `White Maze: <short description>` (for example
`White Maze: Bounce Rings`); the bundle ID and SKU stay.

## 24.3 Release route and secrets (ADR 0018 D1)

TestFlight builds come from the shared repository `ios-release`, as for White Drift and White Tally:

```
VM: bin/release.sh white-maze --check | --no-upload [--create-profile] | --upload <sha256>
    snapshot of HEAD -> apps/white-maze/prepare.sh (kit pin, import, tests) -> Godot export of the Xcode project
Mac: archive, signing in the owner's desktop session, verification (mac/verify.mjs + apps/white-maze/verify.sh),
     upload with altool, wait for VALID, internal group
```

This repository therefore gets no iOS workflow with secrets. Its CI only proves on every push that the iOS export
works, without any secret (24.12).

**Which White Sum secrets are reused: none in this repository.** The signing identity and the App Store Connect API key
live on the Mac (`~/.appstore` and the build keychain of `ios-release`, design 6 there) and serve every app of the team.
Per app only the App ID and the App Store provisioning profile are new; `release.sh --create-profile` creates the
profile through the API.

### 24.3.1 Fallback: a GitHub Actions workflow as White Sum's

Only if the Mac route is unavailable for a long time and the owner chooses it (PL asks). Then `.github/workflows/ios.yml`
is a copy of White Sum's with these changes, and nothing else:

| In White Sum's `ios.yml` | In White Maze's |
|---|---|
| `MIN_CHECKS` | the value in `ci.yml` |
| `BUNDLE_ID: nl.steefbeest.whitesum` | `nl.steefbeest.whitemaze` |
| `WhiteSum` in paths, project, scheme, archive, IPA | `WhiteMaze` |
| Display name check `White Sum` | `White Maze` |
| Orientation check `["UIInterfaceOrientationPortrait"]` (both the iPhone and the `~ipad` row) | the landscape list pinned in 24.20 |
| `Uploaded White Sum` in the summary | `Uploaded White Maze` |

Secrets and variable in the repository `dm-utils/white-maze` (a personal GitHub account has no organisation secrets, and
a GitHub secret cannot be read back, so the owner needs the original files):

| Name | Kind | Same value as White Sum? |
|---|---|---|
| `APPLE_TEAM_ID` | repository variable | yes |
| `IOS_DIST_CERT_P12_BASE64`, `IOS_DIST_CERT_PASSWORD` | secrets in environment `testflight` | yes: the Apple Distribution certificate is team wide |
| `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64` | secrets, `testflight` | yes: a team API key serves every app |
| `IOS_PROFILE_BASE64` | secret, `testflight` | **no**: a profile is bound to one bundle ID; new profile for `nl.steefbeest.whitemaze` |

The environment `testflight` allows only `develop`, `main` and tags `v*`. Build numbers would then be the workflow's run
number, which is lower than any UTC build number already uploaded: switch routes only together with a new
`config/version` (ADR 0018, consequences).

## 24.4 Files

In this repository:

| File | Change | Ticket |
|---|---|---|
| `export_presets.cfg` | New preset `[preset.1]` "iOS" (24.5); `[preset.0]` "Web" unchanged | T1 |
| `tools/ios_icons.gd` (+ `.gd.uid`) | Copy of White Drift's, unchanged (24.10) | T1 |
| `export/.gdignore` | New, empty | T1 |
| `export/ios/icons/icon_<n>.png`, `export/ios/blank.png` | Made by tools/ios_icons.gd, committed | T1 |
| `tests/ios_tests.gd` (+ `.gd.uid`) | Copy of White Drift's with White Maze values, plus the orientation check (24.19 A1) | T1 |
| `tests/run_tests.gd` | Registers `ios_tests.gd` | T1 |
| `.github/workflows/ci.yml` | Step "Export iOS" (24.12); `MIN_CHECKS` raised | T1 |
| `.gitignore` | Add `*.p12`, `*.p8`, `*.mobileprovision`, `*.cer`, `*.csr`, `*.key` | T1 |
| `README.md` | Section "iOS" as White Drift's (route, preset, bundle ID, icon command) | T1 |
| `ui/touch_overlay.gd` | Home ring of the move stick only while touched (24.7.2) | T3 |
| `ui/chain_share.gd`, `ui/overlays.gd` | Share mode; no share button on iOS (24.8.1) | T3 |
| `ui/overlays.gd`, `ui/game.gd`, `ui/strings.gd` | Frame rate toggle in the pause overlay (24.8.2) | T3 |
| `tools/shots.txt` | iPhone scenarios (24.7.3) | T3 |
| `tests/controls_tests.gd`, `tests/ui_tests.gd`, `tests/chain_view_tests.gd` | Tests of 24.19 A7 to A9 | T3 |

In `ios-release` (T2): `apps/white-maze/app.env`, `expect.json`, `prepare.sh`, `verify.sh`, `verify.mjs`, a node test,
and the White Maze rows of `docs/design-white-games.md` (1.4, 3.3, 4, W8) updated to "as built".

In `pulse` (T4): `apps/white-maze-site` (24.11.2).

## 24.5 Export preset "iOS"

Copy White Drift's `[preset.1]` (identical to White Sum's, design 16.3 and 16.12 there) and change only:

| Key | Value |
|---|---|
| `export_path` | `"build/ios/WhiteMaze.ipa"` (the file name gives the Xcode project and scheme name `WhiteMaze`) |
| `application/bundle_identifier` | `"nl.steefbeest.whitemaze"` |

Everything else as White Drift, in particular: `include_filter="*.json"` (levels, also `levels/lab/`, harmless: the lab
needs a debug argument that iOS never passes), `exclude_filter` equal to the Web preset's (keeps `tools/`, the native
solver and the tests out), `encrypt_pck=false`, `architectures/arm64=true`, `export_method_release=0` (App Store),
`code_sign_identity_release="Apple Distribution"`, `targeted_device_family=0` (iPhone), `export_project_only=true`,
`min_ios_version="16.0"`, `icon_interpolation=4`, `additional_plist_content` with only `CFBundleLocalizations` `en` and
`nl` (Godot 4.7.2 writes `ITSAppUsesNonExemptEncryption` false itself), `user_data/*` false, `privacy/tracking_enabled`
false, empty tracking domains, the `icons/*` options pointing to `res://export/ios/icons/icon_<n>.png`,
`storyboard/use_custom_bg_color=true`, `storyboard/custom_bg_color=Color(0.106, 0.122, 0.149, 1)`, both
`storyboard/custom_image@2x|3x` to `res://export/ios/blank.png`.

Empty in git, each exactly once in the file (`ios-release/lib/godot.sh` and the CI step fill them in a copy):
`application/app_store_team_id`, `application/short_version`, `application/version`.

`project.godot` needs no change: orientation 4 (sensor landscape, both landscape sides, never portrait), boot splash
without image on `#1B1F26`, ETC2/ASTC import on, GL Compatibility also for mobile, and the iOS defaults
`display/window/ios/hide_home_indicator`, `hide_status_bar`, `suppress_ui_gesture` and `allow_high_refresh_rate` (all
true, not written because they are defaults). `suppress_ui_gesture` matters here: a thumb swiping up from the bottom
edge on the move stick must not send the app home on the first swipe.

## 24.6 Devices, orientation, launch screen

- **iPhone only.** The game would run on an iPad, but needs its own screenshots (13-inch) and a layout check there.
  iPads can still install the iPhone app in compatibility mode. **[later]** iPad.
- **Landscape, both sides.** The phone may be turned 180 degrees; the game turns with it. Portrait never: the rotate hint
  of the web (8.4) does not appear on iOS.
- **Launch screen:** Godot's storyboard on `#1B1F26` with the transparent 64 x 64 image; then the boot splash on the
  same colour. No white flash, no Godot logo.
- **Status bar** hidden, **home indicator** hidden (Godot defaults).

## 24.7 Safe area and touch controls

### 24.7.1 Safe area

Nothing to build: the HUD (`hud.gd`), level select, game screen, overlays and touch overlay already place themselves
with `WhiteSafeArea.insets` (design 4.6, 8.1), which on iOS reads `DisplayServer.get_display_safe_area()`. In landscape
the island sits left or right; iOS reports equal left and right insets, so turning the phone changes nothing. Example on
a 1561 x 720 canvas with insets 108, 0, 108, 38 (I3): jump button centre `(1323, 552)`, throw stick `(1113, 562)`, move
stick default place `(308, 512)`; all controls, their labels and the HUD buttons end at least 40 units inside the safe
rect.

### 24.7.2 Move stick home ring (white-maze#021, ADR 0018 D6)

Problem (#021, test M1 of the camera): at the start of a level the follow camera places Lilith low on the left, under
the move stick drawn at its default place at 50 % alpha.

Change in `MazeTouchOverlay`: a constant `MOVE_IDLE_RING := false`. When no finger has the move role, the move stick is
drawn only when `MOVE_IDLE_RING` is true (then as today). With a finger on it, it is drawn as today (base at the
touch-down point, knob, label). Jump button, throw stick and map button are unchanged. A pure query
`func move_ring_drawn() -> bool` (true when a move finger exists or `MOVE_IDLE_RING`) is used by `_draw` and the test.
The hint of l001 ("{move}" = "your left thumb") and the controls legend in the pause overlay already explain walking.

This is the team's advice in #021, adopted now so that the TestFlight build, which doubles as the phone test (24.9), does
not test a known defect. The owner confirms or reverses it after his test; reversing is setting the constant to true.

### 24.7.3 Screenshot scenarios (`tools/shots.txt`)

```
iphone 1561x720 --level=l001 --touch --safe=108,0,108,38
iphone-select 1561x720 --all-levels --safe=108,0,108,38
iphone-pause 1561x720 --level=l001 --touch --pause --safe=108,0,108,38
iphone-result 1561x720 --level=l006 --solve --touch --safe=108,0,108,38
```

The tester checks on them that nothing lies within the insets and that Lilith is fully visible in `iphone` (no ring
over her). The existing `phone-wide`, `phone-follow` and `phone-small` stay.

## 24.8 Native behaviour

### 24.8.1 Share button (ADR 0018 D5)

On the web the result screen's share button opens the system share sheet; elsewhere it saves the PNG into
`user://chains/` (design 22.11). On iOS that folder is inside the app container, which the player cannot open: the
button would report success and nothing would be visible.

- `MazeChainShare` gets `static func mode() -> String`: `"sheet"` when `OS.has_feature("web")`, `"none"` when
  `OS.has_feature("ios")` or `OS.has_feature("android")`, else `"file"`.
- `MazeOverlays` replaces `var web := OS.has_feature("web")` by `var share_mode := MazeChainShare.mode()` (tests set it,
  as they set `web` today). `"sheet"` and `"file"` behave exactly as `web` true and false did. With `"none"` the result
  screen has no share button and no share feedback label, and the share card is not rendered (`_export.render` is not
  called; it costs a frame on a phone). The chain itself is shown as everywhere.
- **[later]** a native share sheet needs an iOS plugin (native code); its own decision.

### 24.8.2 Frame rate toggle (ADR 0018 D7)

There are no command line arguments on iOS, so `--fps` cannot be passed. The pause overlay gets one more button, below
the existing ones: `t("fps_show")` when the label is hidden, `t("fps_hide")` when it is shown. Pressing it toggles the
same state that `--fps` sets (`hud.show_fps` and the game's `options["fps"]`), for this session only; it is not saved in
the profile. On every platform, so it is tested once.

| Key | nl | en |
|---|---|---|
| `fps_show` | `Beeldsnelheid tonen` | `Show frame rate` |
| `fps_hide` | `Beeldsnelheid verbergen` | `Hide frame rate` |

### 24.8.3 Lifecycle

Nothing to build: focus loss pauses the game and `NOTIFICATION_APPLICATION_PAUSED` flushes the statistics (design 7.5,
`ui/game.gd`). iOS may end a background app without warning; the flush on pause covers it. Checked on the device (C9,
C10).

## 24.9 Performance on the phone (white-maze#005)

The budget is that of design 18.10: at least 50 fps on a phone in landscape, on every level. Measured so far only in
headless Chrome with software GL (design 18.19). The owner's phone test (#005) gets two parts, both with the same
levels l001, l006 and l009 (the lightest and the two heaviest of 18.19), 20 s each of walking, jumping and aiming:

| Part | How | Record |
|---|---|---|
| Web | Safari on the iPhone (and an Android phone if available): `https://play.white-maze.steefbeest.nl/?fps&level=<id>` | lowest value of the label |
| Native | TestFlight build: pause, "Show frame rate", resume | lowest value of the label |

Also on the native build: opening each of these levels shows no freeze longer than about half a second (the bake of
18.19 runs in the first frame), and after going to the home screen and back the level art is complete (I8).

| Result | Action |
|---|---|
| Both at least 50 | Performance part of #005 done. |
| Native at least 50, web below 50 | The app goes on as planned. A web ticket follows (#024: bake again after a context restore; possibly a lower bake scale on mobile browsers); it does not block the app. |
| Native below 50 | Not to external testers. The numbers go to the architect, who designs the measure (candidates: bake scale 2 to 1.5 on mobile, fewer back items). |
| Art missing after the background (I8) | Fix ticket: bake again on `NOTIFICATION_APPLICATION_RESUMED`; blocks external testers, not the owner's internal test. |

A 120 Hz iPhone may show values above 60; that is fine. `allow_high_refresh_rate` stays at its default unless the
native test shows a problem only at 120 Hz.

## 24.10 App icon

- `tools/ios_icons.gd` is White Drift's: it renders `res://icon.svg` (128 x 128, dark rounded square) at 17 sizes onto
  `#1B1F26` as opaque RGB squares, plus the blank launch image. Run
  `godot --headless --path . -s res://tools/ios_icons.gd` after every change of `icon.svg` and commit the PNGs; the test
  A2 fails until then.
- The current `icon.svg` (a light square on dark) is good enough for internal TestFlight.
- **Before App Store review** (24.18.3): a distinct icon, because several White apps from one account with look-alike
  icons raise the App Review 4.3 risk (`ios-release/docs/design-white-games.md` section 2). Proposal for the game
  designer: a white bounce ring on a carved stone ledge with a small orange spot (Lilith's hair), on `#1B1F26`, readable
  at 60 px. A new `icon.svg` changes nothing else: run the tool, commit.

## 24.11 Privacy

### 24.11.1 App

- No data leaves the device (I4): no network, no analytics, no ads, no crash reporter of its own, no account.
- Stored on the device only: `user://profile.json` with the language, per-level statistics (times, rings, the best run
  as a run script, counters, chain records) and a random device id that keys this installation's counters (design 7.2).
  On iOS no image is saved (24.8.1).
- App Privacy in App Store Connect: **Data Not Collected**; tracking: **No**.
- Privacy manifest: Godot writes `PrivacyInfo.xcprivacy` from the preset: `NSPrivacyTracking` false, no tracking
  domains, no collected data types, and the engine's own required-reason API entries (file timestamp, system boot time,
  disk space, as in White Sum's `build/ios/PrivacyInfo.xcprivacy`). The game adds no required-reason API. Checked by
  `apps/white-maze/verify.mjs` (24.13) on every build.
- Encryption: `ITSAppUsesNonExemptEncryption` false (Godot), so no export compliance question per build.
- Re-check this section before phase 3 (online profile through Pulse): from then on the answers change.

### 24.11.2 Privacy page (as white-sum#010)

There is no White Maze promo site yet. T4 adds `apps/white-maze-site` in `pulse`, built with `packages/puzzle-site`
like `apps/white-sum-site`, at `white-maze.steefbeest.nl`: a short page per language (what the game is, landscape
screenshots of temple, jungle ruin and cave from the CI shots, a link to the play version) and the privacy pages
`/privacy/` and `/en/privacy/` through `cfg.privacyPage` (added by white-sum#010), with the text of
`docs/store-listing.md` section 7. If the shared layout assumes portrait images, T4 adds an option to `puzzle-site`
without changing the other sites' output.

Needed before external TestFlight testers and the App Store, not for the owner's internal test. The text is a legal
text: published only after the owner's agreement (as for White Sum's privacy pages).

## 24.12 CI: unsigned iOS export on every push

`ci.yml` gets one step after "Export Web" (ADR 0018 D4). No secrets, no Mac; it proves the preset, icons and export.

```yaml
      - name: Export iOS (Xcode project only, unsigned, design 24.12)
        run: |
          set -euo pipefail
          cp export_presets.cfg "$RUNNER_TEMP/export_presets.cfg"
          python3 -I - <<'EOF'
          import re
          v = re.search(r'^config/version="(.*)"$', open("project.godot").read(), re.M).group(1)
          path = "export_presets.cfg"
          lines = open(path).read().split("\n")
          # placeholder team id: Godot needs one; it never leaves the runner
          subs = {'application/short_version=""': 'application/short_version="%s"' % v,
                  'application/version=""': 'application/version="1"',
                  'application/app_store_team_id=""': 'application/app_store_team_id="ABCDE12345"'}
          for old, new in subs.items():
              hits = [i for i, l in enumerate(lines) if l == old]
              if len(hits) != 1:
                  raise SystemExit("%s occurs %d times in export_presets.cfg, expected 1" % (old, len(hits)))
              lines[hits[0]] = new
          open(path, "w").write("\n".join(lines))
          EOF
          mkdir -p build/ios && touch build/.gdignore
          timeout 600 godot --headless --path . --export-release "iOS" build/ios/WhiteMaze.ipa
          cp "$RUNNER_TEMP/export_presets.cfg" export_presets.cfg
          test -f build/ios/WhiteMaze.xcodeproj/project.pbxproj
          test -n "$(find build/ios -name '*.pck' -print -quit)"
          plist=build/ios/WhiteMaze/WhiteMaze-Info.plist
          grep -q UIInterfaceOrientationLandscapeLeft "$plist"
          grep -q UIInterfaceOrientationLandscapeRight "$plist"
          if grep -q UIInterfaceOrientationPortrait "$plist"; then echo "::error::portrait in the iOS plist"; exit 1; fi
```

If the source plist has another name or place in the export, D uses the real one and records it in 24.20.

## 24.13 `ios-release`: `apps/white-maze` (T2)

As White Drift (`ios-release/docs/design-white-games.md` 3.2), with a landscape verification:

- `app.env`: `KIND=godot`, `REPO=` the VM path of this repository (as the other apps), `RELEASE_BRANCHES="develop main"`,
  `BUNDLE_ID=nl.steefbeest.whitemaze`, `XCODE_NAME=WhiteMaze`, `CAPABILITIES=""`, `GODOT_VERSION=4.7.2`,
  `GODOT_PRESET=iOS`.
- `prepare.sh`: `exec bash "$(dirname "$0")/../../lib/white-prepare.sh" "$1" "$2" 764 <N>`, `<N>` = `MIN_CHECKS` of
  this repository's `ci.yml` on `develop` when T2 is done (a minimum; a later, higher count does not break it).
- `expect.json`: `CFBundleDisplayName` `White Maze`, `MinimumOSVersion` `16.0`, `UIDeviceFamily` `[1]`,
  `UISupportedInterfaceOrientations` the list of the first export (24.20, expected `LandscapeLeft`, `LandscapeRight`),
  `ITSAppUsesNonExemptEncryption` false, `CFBundleLocalizations` `["en", "nl"]`.
- `verify.mjs`: a copy of `apps/white-sum/verify.mjs` in which the `~ipad` row expects the same landscape list
  (constant `ORIENTATIONS`); everything else as White Sum (keys once, `.pck`, privacy manifest with tracking false and
  no collected data types, icons opaque with a 1024, launch images at most 64 px and transparent). White Sum's file is
  not changed. A later landscape game (White Cap family) may import from this file.
- `verify.sh`: one line, `exec node "$(dirname "${BASH_SOURCE[0]}")/verify.mjs" "$@"`.
- A node test as `tests/white_sum_verify.test.mjs`: the White Maze checks pass on a landscape fixture and fail on a
  portrait `~ipad`, on a collected data type and on an icon with alpha; `ORIENTATIONS` equals `expect.json`.

`release.sh` needs a clean tree of this repository at the release commit (V2 there). The main working tree stays on
`develop`; feature work happens in separate working trees, so this holds.

## 24.14 Before the first TestFlight build

| # | What | Needed for | Ticket |
|---|---|---|---|
| 1 | Preset, icons, iOS tests, CI export step green on `develop` | `--check` | T1 |
| 2 | `apps/white-maze` and `release.sh white-maze --check` green | signed build | T2 |
| 3 | No share button on iOS; home ring hidden; frame rate toggle | a useful first test | T3 |
| 4 | Feature branch `feature/roofs-c` merged into `develop`: T3 changes files in `ui/` and `tools/shots.txt`, which that branch also changes | T3 start | - |
| 5 | Owner steps 1 to 3 of 24.18.1 (names, App ID, app record) | signed build | O |
| 6 | Signed build, upload, internal group (24.18.2) | TestFlight | PL, O |

Not needed for the internal TestFlight build: the privacy page (T4), the store texts in App Store Connect, a new icon,
the result of #005. T1 and T2 can start at once; T3 waits for item 4. If item 4 takes long, the PL may decide to build
the first TestFlight version from T1 and T2 only (the share button then reports a saved file the player cannot see; the
home ring covers Lilith at the start), knowing what the owner will see.

## 24.15 Store listing

Draft texts, privacy policy, age rating answers and TestFlight test information: `docs/store-listing.md`. Category:
Games > Adventure, secondary Games > Puzzle (a platformer with a theme of exploring; it also keeps the app apart from
White Sum's Games > Puzzle).

## 24.16 Developer tickets

Each about 40 turns. The PL creates the board tickets; each ticket refers to the sections named here.

| # | Repository | Content | Sections | Depends on |
|---|---|---|---|---|
| T1 | white-maze | Preset, `tools/ios_icons.gd`, `export/`, `tests/ios_tests.gd`, `.gitignore`, CI step, README "iOS"; fill 24.20 (orientation list, plist path, Godot messages). Local spike first: export on Linux with a placeholder team id in a scratch copy of the preset. | 24.4, 24.5, 24.10, 24.12, 24.19 A | none; merge with `feature/roofs-c` in either order, recount `MIN_CHECKS` |
| T2 | ios-release | `apps/white-maze/*`, node test, `release.sh white-maze --check` green, design-white-games rows | 24.13, 24.19 B | T1 on `develop` |
| T3 | white-maze | Home ring (#021), share mode, frame rate toggle, iPhone shots, tests, `MIN_CHECKS` | 24.7, 24.8, 24.19 A7-A10 | `feature/roofs-c` merged |
| T4 | pulse | `apps/white-maze-site` with privacy pages, not published before the owner agrees to the text | 24.11.2, `docs/store-listing.md` 6-7 | owner's agreement for publishing |
| T5 | (PL with O) | ensure-bundle, app record, `--no-upload --create-profile`, upload, internal group | 24.18 | T2, T3 (or the PL decision of 24.14) |
| T6 | (tester with O) | Device test C and the measurements of 24.9; report; outcome feeds #005, #021, #024 | 24.9, 24.19 C | T5 |

## 24.17 Fallback and risks

- The Mac is off or the owner is not logged in: signed builds wait; `--check` still works. Long outage: 24.3.1.
- Upload refused because a build number already exists: start a new build (new UTC number); never repeat an upload
  (ios-release design 5.2).
- App Review 4.3 (similar apps): not relevant for TestFlight internal; before review a distinct icon and screenshots
  (24.10).

## 24.18 Owner steps

### 24.18.1 Once, before the first build

1. Agree to the bundle ID `nl.steefbeest.whitemaze` and the name `White Maze` (an App ID can never be renamed).
2. App ID: the PL runs `bin/asc.sh ensure-bundle white-maze` in `ios-release`, shows the plan, and runs it with
   `--apply` after your OK. By hand instead: developer.apple.com > Certificates, IDs & Profiles > Identifiers > + >
   App IDs > App; description `White Maze`, explicit bundle ID `nl.steefbeest.whitemaze`, no capabilities.
3. App record (cannot be done by the API): App Store Connect > Apps > + > New App: platform iOS, name `White Maze`,
   primary language English (U.K.), bundle ID `nl.steefbeest.whitemaze`, SKU `white-maze`, user access full.
4. Profile: nothing by hand; the first `release.sh white-maze --no-upload --create-profile` creates it through the API
   after your OK. By hand instead: Profiles > + > App Store Connect > App ID White Maze > the existing Apple
   Distribution certificate > name `White Maze App Store`.

### 24.18.2 Per TestFlight build

1. Be logged in on the Mac (desktop session) when the PL starts `release.sh white-maze --no-upload`.
2. Agree to the upload of the IPA whose sha256 the PL shows; the PL runs `--upload <sha256>`.
3. First build only: the PL adds the internal group (`asc.sh testflight white-maze --apply`); if the API refuses, add
   yourself in App Store Connect > TestFlight > internal testing.
4. Install through TestFlight; test with the list of 24.19 C and note the frame rates of 24.9.

### 24.18.3 Later: external testers and App Store

Agree to the privacy text and the promo site going online (T4); App Privacy "Data Not Collected"; the age rating
questionnaire (`docs/store-listing.md` 8); feedback address and Beta App Review contact (entered in App Store Connect
only); a new icon (24.10); App Store screenshots in landscape for the 6.9-inch iPhone (2868 x 1320 or 2796 x 1290; the
kit's `shots.sh` caps at 1920 x 1440, so a kit change or another capture route is needed, as for White Sum 16.10); the
EU trader declaration and the seller name of an individual account.

## 24.19 Acceptance criteria

**A. Automated, every CI run** (`tests/ios_tests.gd` and the other suites, counted in `MIN_CHECKS`):

- A1 Exactly one preset with `platform="iOS"`, named `iOS`, with: `export_path` `build/ios/WhiteMaze.ipa`; include filter
  with `*.json`; exclude filter equal to the Web preset's; `encrypt_pck` false; bundle ID `nl.steefbeest.whitemaze`;
  iPhone only; `export_project_only` true; release method App Store; release identity `Apple Distribution`; minimum
  iOS `16.0`; team id, short version and version empty; plist content with `CFBundleLocalizations` `en` and `nl` and
  without `ITSAppUsesNonExemptEncryption`; tracking off; launch colour `#1B1F26`; both launch images small and
  transparent; every icon option points to an existing file under `res://export/ios/icons/`, the 1024 option set. And
  `project.godot` has `display/window/handheld/orientation=4`.
- A2 Every icon of `IosIcons.SIZES` exists, is n x n, RGB8 without alpha, with `#1B1F26` corners; 1024, 180 and 120
  equal `render(n)`; the blank image is up to date.
- A3 The Web preset is unchanged (name, path, filters, options) and the web export in CI stays green.
- A4 `git ls-files` lists no `*.p12`, `*.p8`, `*.mobileprovision`, `*.cer`, `*.csr` or `*.key` (tester).
- A5 The CI step of 24.12 is green: Xcode project and `.pck` present, landscape both sides, no portrait;
  `export_presets.cfg` is unchanged after the step (the team id placeholder never in git).
- A6 No file under `sim/` uses `OS.has_feature` (tester, `rg`).
- A7 Home ring: with no finger, `move_ring_drawn()` is false; after a touch-down in the move zone it is true and the base
  is at the touch point; after the lift false again; with `MOVE_IDLE_RING` true it is true without a finger. C5 of design
  4.7 still passes.
- A8 Share mode: with `share_mode` `"none"` the result overlay of a finish has no share button and no share feedback
  label, and no share card render starts; with `"sheet"` and `"file"` the existing tests of 22 pass unchanged.
  `MazeChainShare.mode()` returns `"file"` in the headless test run.
- A9 Frame rate toggle: the pause overlay has the button with `fps_show`; pressing it shows the frame rate label and
  the button reads `fps_hide`; pressing again hides it; the profile file is byte-identical before and after; both keys
  exist in nl and en.
- A10 The four iPhone scenarios of 24.7.3 are produced; the tester sees nothing within the insets and Lilith uncovered
  in `iphone`.

**B. Release route** (`ios-release`, tester or PL):

- B1 `bin/release.sh white-maze --check` is green: bundle ID, version, name, landscape orientations, icons, launch
  image, privacy manifest, keys once.
- B2 The node test of 24.13 passes; all existing `ios-release` tests pass; `apps/white-sum/*` unchanged.
- B3 The signed build reaches `VALID` and appears in TestFlight without "Missing Compliance".

**C. Device** (owner and tester, iPhone, TestFlight):

- C1 The home screen shows the icon as a full square under the iOS mask, label "White Maze".
- C2 Cold start: one dark screen until the level select, no white flash, no logo.
- C3 Holding the phone upright does not rotate the game; turning it 180 degrees in landscape turns the game.
- C4 In both landscape directions: HUD, its buttons, the four touch controls and their labels, the hint, the overlays
  and the level select are fully visible; nothing under the island or the home indicator.
- C5 Walking with the left thumb, jumping (held higher), aiming and throwing with the throw stick in slow motion, the
  map button, two fingers at once; a swipe up from the bottom edge while walking does not leave the app on the first
  swipe.
- C6 At the start of l001 Lilith is not covered by a ring; the move stick appears under the thumb.
- C7 At a finish the chain is shown; there is no share button.
- C8 The frame rate toggle works; the frame rates of 24.9 are recorded in the test report.
- C9 Home screen and back during a level: the game is paused, the same position, the level art complete.
- C10 Results and the language survive closing the app from the app switcher.
- C11 Flight mode on: everything works. The app never asks for a permission or tracking consent.

**D. Store texts** (tester, `docs/store-listing.md`): name and subtitle at most 30 characters, promotional text at most
170, keywords at most 100 bytes without the words of the app name, description at most 4000; no feature promised that
the build does not have (no sharing on iOS, no online profile, no leaderboards); both languages say the same.

## 24.20 As built

T1 (white-maze `feature/ios-export`), local spike on Linux with Godot 4.7.2, placeholder team id in a scratch copy of the
preset:

- Orientations: `UISupportedInterfaceOrientations` holds exactly `UIInterfaceOrientationLandscapeLeft` and
  `UIInterfaceOrientationLandscapeRight`; Godot also writes `UISupportedInterfaceOrientations~ipad` with the same two
  (assumption I2 holds). No portrait value anywhere.
- Source plist: `build/ios/WhiteMaze/WhiteMaze-Info.plist` (as in 24.12). `ITSAppUsesNonExemptEncryption` false is
  written by Godot; `CFBundleLocalizations` en and nl come from the preset. The plist uses build variables for bundle id
  and versions (`$(PRODUCT_BUNDLE_IDENTIFIER)`, `$(MARKETING_VERSION)`, `$(CURRENT_PROJECT_VERSION)`); the values are in
  `project.pbxproj`.
- Godot messages: one warning, "Xcode Build: .ipa can only be built on macOS. Leaving Xcode project without building the
  package", expected with `export_project_only`. Without a team id the export stops with a configuration error.
- Output: `WhiteMaze.xcodeproj`, `WhiteMaze/`, `WhiteMaze.pck`, `PrivacyInfo.xcprivacy` and the xcframeworks.
- Tests: `tests/ios_tests.gd` adds 34 checks (1934 to 1968 on this branch); `MIN_CHECKS` was 1968 on that branch and is 2155 after the merge with
  `feature/roofs-c` (recounted).
- CI step: also `git diff --exit-code export_presets.cfg` after restoring the copy, so the placeholder team id can
  never stay in the working tree.
- Difference: none otherwise.

T3 (white-maze `feature/ios-controls`):

- Home ring (24.7.2), share mode (24.8.1), frame rate toggle (24.8.2) and the four iPhone scenarios (24.7.3) as designed.
- Frame rate toggle: `MazeOverlays` emits `fps_pressed`; `MazeGame._toggle_fps` flips `hud.show_fps` and `options["fps"]`
  and relabels the button via `set_fps_label`. `show_pause(touch, fps_on)` sets the first label.
- Tests: 11 checks (A7 3, A8 3, A9 5); `MIN_CHECKS` 2155 to 2166.
- Difference: none otherwise.

To be filled by T2: anything that differs from this section there.
