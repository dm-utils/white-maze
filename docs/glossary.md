# Glossary

Terms used in the code, the design (`docs/design.md`) and the ADRs. Code names in brackets. Terms shared by the series
(safe area, test runner, game id, ...) are defined in White Kit's glossary (`addons/white_kit/docs/glossary.md`) and
repeated here only where White Maze adds something. Terms marked [later] belong to phases after phase 1.

| Term | Meaning |
|---|---|
| Active tick | A tick with left/right input, a jump press or a valid throw. The first one starts the clock. |
| Aim | Choosing a throw direction: hold `J`, hold the left mouse button, or drag the throw stick out of its dead zone. The game runs in slow motion while aiming. |
| Aim framing | The camera shifting towards the aim's hit point while aiming with the keyboard or the throw stick, so target and player are both in view; kept until the thrown bead has become a ring. Not done for mouse aims (design 19.7). |
| Aim index (`MazeAim`) | One of 144 throw directions, `i * 2.5` degrees counter-clockwise from pointing right (36 up, 72 left, 108 down). |
| Aim line | The dotted line from the player to where the bead would hit, drawn while aiming; dimmed with a cross when the throw would be invalid. |
| Aim source (`MazeControls.AimSource`) | Where the current aim comes from: keys, mouse or touch; decides whether the camera frames the aim. |
| Apex hang | Half gravity near the top of a jump while the jump button is held (`APEX_GRAVITY`, `APEX_THRESHOLD`). |
| App record | The app's entry in App Store Connect (name, bundle ID, SKU `white-maze`, primary language); made by the owner by hand, the API cannot create it (design 24.18). |
| Arm mode (`MazeLilith.Arm`) | What Lilith's throwing arm does: rest, aim, throw or up; chosen independently of the body pose. |
| Attempt | One go at a level, from opening or restarting it until the finish, a restart or leaving. Not the kit's `WhiteAttempt`. |
| Back decor | Quiet decoration on the back wall or in empty cells (pillars, reliefs, torches, arches, vines, crystals), drawn behind the level at low contrast. Never in front of or next to a ring face, never pointed. |
| Bandolier | The strap across Lilith's chest with up to four bead slots; filled slots show the beads left. |
| Bead | The white ball the player throws. A level has `beads` of them (a level field, usually three). It becomes a ring where it hits. Beads are the supply, not the score; the score is rings used. |
| Bead back (`undo`) | Taking back the most recently thrown ring (or the bead still in flight) and getting the bead back into the supply. Does not lower rings used. `Z` or the HUD button. |
| Beads left (`beads_left`) | The beads the player can still throw in the current attempt; a valid throw takes one, bead back returns one. Shown as the bead dots in the HUD. |
| Beads used | Former score (beads at the start minus beads left at the finish); replaced by rings used (ADR 0009). |
| Best rings (`best_rings`) | Rings used in the fastest finish of a level; travels with `best_ticks` and `best_run`. Formerly `best_beads`. |
| Best run (`best_run`) | The run script of the fastest finish of a level, stored in the profile. |
| Best time (`best_ticks`) | The fastest finish of a level, in ticks. |
| Bevel | The sloped border of a carved stone: light on the top and left, dark on the bottom and right, `stones.bevel` px wide; follows the crumbly edge (design 21.6.2). |
| Body pose (`MazeLilith.Body`) | Lilith's whole-body animation state: idle, run, jump, launch, fall or dead, a pure function of the simulation state. |
| Bundle ID | `nl.steefbeest.whitemaze`: the iOS app's permanent identifier at Apple; an App ID can never be renamed (ADR 0018 D2). |
| Camera guard | A hard limit of the follow camera: the player centre stays at least a set distance inside the play rect (sideways 3 tiles, top 1 tile, bottom 2.4 tiles or 4 while falling). The camera's counterpart of a dead zone (design 19.6, values in 20.5). |
| Camera rig (`MazeCameraRig`) | The pure class that computes the camera's position and zoom each frame from the player, the aim, the intro and the overview; the `Camera2D` only receives its result (ADR 0011). |
| Cap row | The top stone row of a mass drawn in the cap colours (the Andalusian roof tiles), never under a pin (design 23.11.3). |
| Cast (`MazeSim.cast`) | The pure query that marches the throw ray through the grid and reports the target face and whether the throw is valid. |
| Chain (`MazeChain`) | The necklace shown at the finish: the rings the player used, as beads on a thread in the order of their first launch, in the shape of the route, from the start to the door. One bead per ring used, so its length is the score (design 22). |
| Chain bead | A bead on the chain: one thrown ring at its first launch (a counted launch). Always white, the same in every world. |
| Chain record (`chain`) | The best chain of a level in the profile: rings used, time in ticks and the link text of a finish; the fewest rings wins, the faster on a tie. Ranked on its own, independent of the best time. |
| Chip (`MazeSkin.chip`) | The 45 degree cut at a convex outer corner of a `#` cell where both sides face air: at most 3 px next to a floor, at most 6 px elsewhere. |
| Chunk | A 16 x 16 tile part of a static layer, drawn once per level. |
| Clasp | The buckle at the door end of the chain, in the world's lip tint, shown when rings used is at most par. Over par the thread ends in a plain knot. |
| Clock | Game time of the current attempt, shown as `m:ss.cc`; starts at the first active tick. Runs at the level speed and slower while aiming. |
| Contour | The dark band, 3 px wide, inside the edge of a block where it faces air, a spike or `X` (1.5 px per side at a seam). Its colour is derived by the engine from the block colour. Lilith's own outline is half as thick. |
| Covered face | A face whose front cell is solid or a slope; never a ring face, never a lip. |
| Coyote time (`COYOTE_TICKS`) | A jump still works for a few ticks after walking off a ledge. |
| Corner correction (`CORNER_CORRECTION`) | A rising player whose head clips a ceiling corner by a few pixels is shifted sideways instead of stopped. |
| Counters (`counts`) | Per-device statistics of a level in the profile: `starts`, `finishes`, `deaths`, `play_ticks`. |
| Crumbly edge | The slightly irregular outer edge of `#` where it faces air: whole-pixel inward offsets per edge vertex from the hash of its world position; straight on floors, at most 3 px on walls and ceilings (2 px on one-tile-thick masses). Never outwards (design 21.5). |
| Dead zone | The part of a stick around its centre where input counts as none (move stick 20 px horizontally, throw stick 26 px). For the camera see camera guard. |
| Death | Touching a spike's hitbox or falling below the level. The player returns to the start after 30 ticks; nothing else is lost. |
| Decor plan (`MazeDecor.plan`) | The deterministic list of details and back decor of a level in a world, derived from the cells and the cell hash. |
| Delta E | The CIELAB colour difference used by rule C16 (hazard red against blocks, caps and roofs). |
| Device id (`device`) | 16 random hex characters created with the profile; the key of this installation's counters. |
| Door | How the finish tile is drawn: a doorway with posts, a lintel and warm light. Engine-owned: a skin pack cannot change it. |
| Door shape | The engine-drawn outline of the door, chosen by a pack: post, fanlight, arch, horseshoe, hatch. |
| Door view | The camera view centred on the door, shown at the start of the intro pan. |
| Eave | The low end of a roof over open air. |
| Edge marker | A small chevron at the edge of the play rect where the aim line leaves the view, when the hit point is off screen. |
| Engine-owned | A look value a skin pack may not set: lip placement and shape, lip shades, contour, pin colours, door, white, `X` form, floor straightness, maximum edge offsets (design 21.4.1). |
| Face | One side of a tile: `UP` (top, floor), `DOWN` (bottom, ceiling), `LEFT`, `RIGHT` (walls), named after the direction it points to. |
| Fewest rings (`fewest_rings`) | The finish with the fewest rings used; the faster one (`fewest_ticks`) wins a tie. Formerly `fewest_beads`. |
| Finish (`F`) | The goal tile; touching it ends the level. Drawn as the door. |
| Fit zoom | The zoom at which the whole level fits in the play rect with a small margin; used by the overview, never above the target zoom. |
| Flight | A thrown bead on its way; it becomes a ring at its arrival tick. |
| Follow camera | The zoomed camera that follows Lilith with a look-ahead, a ground anchor and camera guards, clamped to the level (design 19.6). |
| Format (`format`) | Version number of the profile (2 since the chain record and its backfill, design 22.9), of a level file or of a skin pack; raised when a field changes meaning. |
| Frame rate toggle | The pause overlay button that shows or hides the frame rate label for the session, as `--fps` does; the way to measure on a phone without arguments (design 24.8.2). |
| Game rate | Simulation ticks per real second divided by 60: the level speed times the aim rate (a quarter while aiming), 0 while paused or in the overview. |
| Game time | Time counted in simulation ticks (60 per second at a game rate of 1). Slow motion and the level speed slow game time down. |
| Gentle slope | Half of a 1 in 2 slope pair (`rR`, `Ll`); walked on like a floor. |
| Ghost map | The faint picture of a level's solid cells behind the chain on the result card and the share card. |
| Ground (`MazeSim.Ground`) | What the player stands on after a step: none, flat, gentle or steep. |
| Ground anchor | The feet height of the last ground Lilith stood on; the follow camera keeps it at a fixed height in the play rect, so jumps do not move the view. Falling below it moves the view down. |
| Gutter | A block at the low end of a roof whose top is a floor (and a ring face). |
| Hazard box | The player's hitbox shrunk by 4 px on every side; used against spikes. |
| Hazard colour (`MazeWorlds.HAZARD`) | The one warm red of spikes in every world; no other world colour comes near its hue. |
| High side, low side | The vertical end of a slope tile (it blocks like a wall from outside) and the open lower end. |
| Hint | An optional line of a level shown at the bottom of the game screen, with control names filled in for the current input mode. |
| Home ring | The move stick drawn at its default place while no finger is on it. Not drawn since ADR 0018 D6 (`MazeTouchOverlay.MOVE_IDLE_RING` false), because it covered Lilith at the start on a phone. |
| HUD band | The top 110 px of the screen (plus the safe area) with the HUD, darkened by a scrim; not part of the play rect. |
| Index (`levels/index.json`) | The ordered list of level ids that forms the series. |
| Inner corner joint | Where a floor runs into a wall (or a ceiling into a wall), the solid cell in the corner continues both trims until they meet, so the lip turns the corner like a moulding (design 21.8). |
| Input mode | Keyboard or touch, whichever was used last; decides the touch overlay's visibility and the control names in hints. |
| Intro pan | At the opening of a level the camera shows the door, holds briefly and pans to Lilith; any input skips it, and it never blocks play. |
| Jump buffer (`JUMP_BUFFER_TICKS`) | A jump pressed shortly before landing still happens on landing. |
| Knot | A small knot on the chain where the route used a preset ring for the first time; not a bead and never counted. |
| Lab | The test series `levels/lab/`, opened with `--lab` or `?lab`; every card open, never written to the profile. |
| Launch | A ring setting the player's velocity away from its face. The first launch of a thrown ring makes it a used ring. |
| Level (`MazeLevel`) | One handmade map with metadata, loaded from `levels/<id>.json`. |
| Level check (`tools/check_levels.gd`) | Headless tool that validates all levels and replays their solutions. |
| Level format 2 | The level format with slope tiles and `sky`; format 1 stays valid. |
| Level id | Stable name of a level (`l001`), the key of its statistics. |
| Level speed (`MazeGame.speed`) | The time scale of a level, from its position in the series (`SPEED_PCT`, 80 % for level 1 up to 96 % from level 9); fewer ticks per real second, the same trajectories (ADR 0012). |
| Lilith (`MazeLilith`) | The player character: an original explorer with orange hair, a rose-red headband with two fluttering tails and a bandolier, drawn in code inside the 30 x 32 hitbox. |
| Link | One element of the chain between start and door: a bead or a knot, with its cell and face (`b` or `k`, face letter, `x.y`). |
| Link text | The chain as text, for example `bu7.11-bu19.11-bu31.11`; stored in the chain record and in the share code. |
| Lip | The light marking on a `#` face where a ring can be placed (`MazeArt.lip_face`), drawn as a trim. No lip on `X`, on faces towards a spike or a block, or along the level edge. |
| Lip tint (`MazeSkin.LIP_TINTS`) | A named set of three engine colours for the lip (lip, light stripe, dark stripe): `sand`, `moss`, `frost`. A skin pack picks one by name. |
| Look-ahead | The follow camera's horizontal offset of 3 tiles in the walking direction, taken from the velocity with a short turn delay. |
| Look velocity | The per-tick smoothed velocity that Lilith's tails and launch tilt follow, so they swing round instead of snapping (design 20.3.4). Not used by the camera. |
| Map button | The touch button under the HUD band on the right that shows the overview while held. |
| Merge (`MazeProfile.merge`) | Deterministic combination of a local and a remote profile, for the online profile [later]. |
| Mini chain | The small picture of a level's best chain on its card in the level select. |
| Mortar | The dark gap between two stones of one mass, `stones.mortar` px wide, in the pack's `mortar` colour. |
| Motif | A small carved detail on some stones, chosen by the pack: an incised sun (temple), moss (jungle), a crack or a blunt crystal (cave). Never inside a trim. |
| Move stick | The floating touch control on the left for walking; horizontal only. |
| Native solver (`tools/solver/maze_solver`) | A C++ port of the movement part of the simulation for par searches, kept equal to it by a tick-for-tick trace diff (`tools/check_solver.sh`). |
| No-ring block (`X`) | A solid block on which beads do not stick; drawn as a smooth slab with straight edges, without a lip. |
| Overview | Holding `Tab`, `M` or the map button zooms out to show the whole level; the game is held (no ticks, the clock stops) until released. |
| Palette | The colours of one world, from its skin pack plus the engine-derived colours (`MazeWorlds.palette`), checked by `MazeSkin.check_palette`. |
| Par | The fewest rings used the level designer needs for a level (0 to 20). May be larger than the level's beads, because bead back lets a bead be reused. |
| Play rect | The part of the world visible below the HUD band; the follow camera frames the player and the level in it. |
| Pose blend (`MazePoseBlend`) | The short crossfade (6 ticks of render time) of Lilith's rig from the pose last drawn to a new body pose or arm mode, so legs and arms never jump. Off while the game is frozen for screenshots. |
| Preset ring | A ring placed by the level file; it cannot be taken back and never counts as used. |
| Profile (`MazeProfile`, `user://profile.json`) | The local file with the language and per-level statistics. |
| Release route | How an iOS build is made: Godot exports the Xcode project on the Linux VM, the owner's Mac archives, signs and uploads it to TestFlight, all driven by the repository `ios-release` (`apps/white-maze`, ADR 0018 D1). |
| Render time | The moment the view draws, in ticks as a float: `tick - 1 + alpha`. The interpolated position is the state at this moment; Lilith's animation runs on it. |
| Respawn | Returning the player to the start after a death. The camera cuts to the start at that moment. |
| Ridge | Two slopes meeting at their high sides (`/\`, `rRLl`). |
| Rig (`MazeLilith.rig`) | Lilith's joints for one pose: feet, hands, upper-body drop, tilt and how far the hair tips are up. The shapes are built from it; blends mix two rigs. |
| Ring | A bounce ring on a block face, made by a bead or preset; it launches the player away from its face. Drawn white with a dark outline. |
| Rings used (`rings_used`) | The score of an attempt: the number of thrown rings that launched the player at least once. Never goes down within an attempt (not by bead back, not by a death); compared with par (ADR 0009). |
| Ring zone | The thin area in front of a ring's face that triggers a launch. |
| Roof style | The engine-drawn look of slope tiles, chosen by a pack: plain, glazed, pantile, plaster, slate. |
| Run script (`MazeRunScript`) | Text form of a per-tick input sequence, for example `R40 RJ12 T30 -5`. |
| Seam | The border between `#` and `X`: a 3 px contour line exactly on the tile border, 1.5 px on each side. |
| Series | The fixed, ordered levels of the game; level `n + 1` opens after level `n` is finished. |
| Share card | The 1200 x 675 PNG of a finish: level, time, rings and par, the chain and the share code; shared with the system share sheet or downloaded. |
| Share code | Text form of a finish's chain: `wm1/<level>/<rings>/<par>/<ticks>/<links>`. Identifies a route; not a proof. |
| Share mode (`MazeChainShare.mode()`) | What the result screen's share button does: `sheet` (web, the system share sheet), `file` (desktop, saved under `user://chains/`) or `none` (iOS and Android: no button, design 24.8.1). |
| Side kind (`MazeSkin.Side`) | What a face of a block looks at: `AIR`, `SPIKE`, `SAME` (same block kind), `SEAM` (the other block kind) or `EDGE` (outside the level). Decides contour, trim, crumbly edge and inset. |
| Skin (`MazeSkins.skin`) | The resolved look of a world: a skin pack with clamped numbers, parsed colours and the engine-derived colours added. |
| Skin pack (`MazeSkins.TEMPLE`, ...) | The data that makes a world look like itself: palette, lip tint name, pin shape, back line pattern, stone grouping and bevel, mortar, edge amplitudes, motifs. JSON-compatible; validated by `MazeSkin.validate` (design 21.4). The base for a world studio [later]. |
| Sky (`sky`) | Level field (format 2): a bead that leaves the grid at the top flies on; the player is still stopped at the top edge. |
| Skyline | Low-contrast, half-scale silhouettes of a city in the back layer; never lined up with the tile grid (design 23.11.5). |
| Slab | One `X` block drawn as a single rounded, smooth plate over a whole row run (or a column run when the row run is one cell). |
| Slide | Moving down a steep slope: the speed goes to 360 px/s, 480 with input downhill, 240 with input uphill; never stops while on the slope. |
| Slope (`MazeSlope`) | A sloped tile: `/` and `\` (steep, 45 degrees) or a gentle pair `rR` / `Ll`. Always on a full block with air above; never a ring face. |
| Slope surface | The line a slope tile's walking surface follows; the player's centre stands on it. |
| Slow motion | A quarter of the level speed while aiming (`AIM_TIME_SCALE`), ramped over 0.08 s. |
| Snap | Moving the camera to its follow target at once, without smoothing: at the start of an attempt, at a respawn and for screenshots. |
| Snap | Keeping the feet on the roof when walking or sliding downhill, within 16 px plus the horizontal speed. |
| Solid | A tile the player cannot pass: `#`, `X`, and everything outside the grid to the left, right and top. |
| Solution | A run script in `tests/solutions.json` that finishes a level within par (rings used <= par). |
| Spawn (`S`) | The start tile; the player stands on the floor below it. |
| Speed curve (`MazeGame.SPEED_PCT`) | The table of level speeds by series position (design 20.6.2). |
| Spike (`^`) | A hazard tile; its hitbox is the lower half of the tile, slightly narrower. Drawn in the hazard colours with a dark inner outline. |
| Static layer (`MazeStaticLayer`) | The back wall or tile layer of the world view, split into chunks and drawn once per level. |
| Steep slope | A 45 degree slope tile; standing on it means sliding. |
| Step band (`SLOPE_STEP`) | The bottom 16 px of the box that may overlap a full block while standing on a slope, so a slope runs into the floor at its top without a wall. |
| Stone (`MazeSkin.stone_of`) | One carved block of a `#` mass: 1 x 1, 2 x 1 or 2 x 2 cells, chosen from lattice anchors and the hash, with a chamfer, a bevel and a slight shade. |
| Stringing | The finish animation: the beads drop onto the thread one by one, the thread pulls taut, the clasp closes; at most 2.05 s, skippable, off with reduced motion. |
| Supply | The beads left; see beads left. |
| Target zoom | The camera's fixed zoom for a screen size: 9 tiles of visible height (at least 16 tiles of width), so Lilith is about 8.9 % of the screen height on 16:9 and wider (design 19.4, 20.5). |
| TestFlight build | A signed iOS build uploaded to App Store Connect and installed by testers with Apple's TestFlight app; the internal group (the owner) first, external testers after Apple's beta review. |
| Thin mass | A `#` cell whose opposite faces both face air (a one-tile tower, wall or platform); its crumbly edge is limited to 2 px. |
| Thread | The line of the chain, straight between links when taut; in the world's door frame colour (or a fallback with enough contrast). |
| Throw | Releasing an aim; a valid throw spends a bead from the supply and starts a flight. A throw alone does not count towards par. |
| Throw stick | The touch control on the right for aiming and throwing: drag to aim, release to throw, back to the centre to cancel. |
| Tick | One simulation step, 1/60 s of game time. |
| Tile | A 40 x 40 px square of the level grid. |
| Touch overlay (`MazeTouchOverlay`) | The on-screen move stick, throw stick, jump button and map button. |
| Trim | How the lip is drawn: a band of 8 px on floors and 6 px on walls and ceilings inside the contour, with a light outer stripe, a dark inner stripe and a shadow; continuous along a face across cells (design 21.8). |
| Tuning (`MazeTuning`) | The movement and ring values, each as a readable value and as the integer the simulation uses. |
| Unit | 1/1000 px; the simulation's distance unit. A tile is 40000 units. |
| Used ring (`used`) | A thrown ring that has launched the player at least once; counted once in rings used. |
| Wall lock (`WALL_LOCK_TICKS`) | After a wall launch, left/right input is ignored for 12 ticks. |
| White Kit | The shared base of the White games, a submodule at `addons/white_kit`, pinned to `v0.3.0`. |
| World (`MazeWorlds.World`) | The look of a group of three levels: temple (1-3), jungle ruin (4-6), cave (7-9 and later). Derived from the level's position in the series, never stored in a level file. Each world has a skin pack. |
| `X` pattern | An engine-drawn quiet pattern inside `X` slabs, chosen by a pack: window, azulejo, zellige, lead. |
