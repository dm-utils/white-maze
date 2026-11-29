# White Maze - store listing (drafts)

Draft texts for App Store Connect: the TestFlight test information now, the App Store product page later. English is
the primary language; Dutch is the second localisation. Technical background: `docs/design-ios.md` (section 24) and
ADR 0018. Format and limits as White Sum's `docs/store-listing.md`.

The texts describe what is built on `develop` on 2026-11-29: nine levels in three worlds (temple, jungle ruin, cave).
Update them when the roof levels (section 23) ship. Do not promise features that are not built: no sharing in the iOS
app (design 24.8.1), no online profile, no leaderboards.

Limits in App Store Connect: name 30 characters, subtitle 30, promotional text 170, keywords 100 bytes, description
4000.

## 1. Identity

| Field | Value |
|---|---|
| App name | White Maze (both languages; 10 characters) |
| Bundle ID | `nl.steefbeest.whitemaze` |
| SKU | `white-maze` |
| Primary language | English (U.K.) |
| Second localisation | Dutch |
| Primary category | Games > Adventure |
| Secondary category | Games > Puzzle |
| Price | Free, no in-app purchases |
| Copyright | Open: proposal `2026 ST33F` (owner decides, as for White Sum) |

## 2. Subtitle (max 30)

| Language | Text | Length |
|---|---|---|
| English | Throw a bead, bounce away | 25 |
| Dutch | Werp een kraal, stuiter weg | 27 |

## 3. Promotional text (max 170)

English (131):

> Throw a white bead: where it hits, it becomes a ring that bounces you away. Find your way to the door with as few
> rings as you can.

Dutch (127):

> Werp een witte kraal: waar hij raakt, wordt hij een ring die je wegkaatst. Vind de weg naar de deur met zo min
> mogelijk ringen.

## 4. Description (max 4000)

English:

```
White Maze is a calm platformer. Guide Lilith, an explorer with orange hair, from the start to the door of every level. Walk, jump, and throw a white bead. Where the bead hits a floor, a wall or a ceiling, it becomes a ring that bounces you away from that surface: up from a floor, sideways from a wall, down from a ceiling.

Every level has a par: the fewest rings the designer needed. Can you match it? Take a bead back whenever you like, and a fall simply sends you back to the start. Time slows down while you aim, and your time is measured but never hurries you.

- 9 handmade levels in three worlds: a temple, a jungle ruin and a cave
- Touch controls made for landscape: walk with your left thumb, jump and aim with your right
- Time slows down while you aim
- At the finish, the rings you used are strung on a thread in the shape of your route
- Best time, fewest rings and statistics for every level, kept on your device
- Dutch and English
- No ads, no account, no tracking; plays offline

White Maze is part of the White series: quiet, flat games without pressure.
```

Dutch:

```
White Maze is een rustig platformspel. Breng Lilith, een ontdekkingsreiziger met oranje haar, van de start naar de deur van elk level. Loop, spring en werp een witte kraal. Waar de kraal een vloer, een muur of een plafond raakt, wordt hij een ring die je van dat vlak wegkaatst: omhoog van een vloer, opzij van een muur, omlaag van een plafond.

Elk level heeft een par: het kleinste aantal ringen dat de maker nodig had. Haal jij het ook? Neem een kraal terug wanneer je wilt, en een val brengt je gewoon terug naar de start. De tijd gaat langzamer terwijl je richt, en je tijd wordt gemeten maar jaagt je nooit op.

- 9 handgemaakte levels in drie werelden: een tempel, een ruïne in de jungle en een grot
- Aanraakbediening voor liggend spelen: lopen met je linkerduim, springen en richten met je rechter
- De tijd gaat langzamer terwijl je richt
- Bij de finish worden je gebruikte ringen aan een draad geregen, in de vorm van je route
- Beste tijd, minste ringen en statistieken per level, bewaard op je toestel
- Nederlands en Engels
- Geen advertenties, geen account, geen tracking; speelt offline

White Maze hoort bij de White-reeks: rustige, strakke spellen zonder druk.
```

## 5. Keywords (max 100 bytes, comma-separated, no spaces)

Words already in the app name ("white", "maze") are not repeated.

| Language | Keywords | Length |
|---|---|---|
| English | `platformer,jump,bounce,ring,bead,throw,explorer,calm,minimal,adventure,levels,par,route,offline` | 95 |
| Dutch | `platformspel,springen,stuiteren,ring,kraal,werpen,avontuur,ontdekker,rustig,levels,route,offline` | 96 |

## 6. URLs

| Field | English | Dutch |
|---|---|---|
| Marketing URL | https://white-maze.steefbeest.nl/en/ | https://white-maze.steefbeest.nl/ |
| Support URL | https://white-maze.steefbeest.nl/en/ | https://white-maze.steefbeest.nl/ |
| Privacy policy URL | https://white-maze.steefbeest.nl/en/privacy/ | https://white-maze.steefbeest.nl/privacy/ |

The promo site does not exist yet; design 24.11.2 (ticket T4 in `pulse`) adds it with the contact address in the
footer, which makes it the support page as well. Not needed for the internal TestFlight test.

## 7. Privacy policy

Owner's agreement needed before publishing (legal text).

English:

```
Privacy - White Maze

White Maze has no accounts and no server for players. The app collects no personal data: it makes no network connections and contains no ads, no analytics and no trackers.

Your language choice and your results (times, rings, the route of your best runs and simple counters per level) are stored only on your device, in the app's own storage, together with a random installation number that keeps the counters of this device apart. None of this is sent anywhere. It may be part of your device backup; deleting the app removes it.

If you test White Maze through TestFlight and send feedback or a crash report, Apple passes that feedback, the attached screenshot and basic device information on to the developer. It is used only to fix and improve the game and is not shared with anyone else.

The website white-maze.steefbeest.nl and the browser version at play.white-maze.steefbeest.nl set no cookies and use no trackers. The browser version keeps the same results in your browser's own storage.

Questions: privacy@steefbeest.nl

Last updated: <date of publication>
```

Dutch:

```
Privacy - White Maze

White Maze heeft geen accounts en geen server voor spelers. De app verzamelt geen persoonsgegevens: hij maakt geen netwerkverbinding en bevat geen advertenties, geen analytics en geen trackers.

Je taalkeuze en je resultaten (tijden, ringen, de route van je beste runs en eenvoudige tellers per level) staan alleen op je toestel, in de eigen opslag van de app, samen met een willekeurig installatienummer dat de tellers van dit toestel uit elkaar houdt. Niets daarvan wordt ergens naartoe gestuurd. Het kan in de back-up van je toestel terechtkomen; verwijder je de app, dan is het weg.

Test je White Maze via TestFlight en stuur je feedback of een crashrapport, dan geeft Apple die feedback, de bijgevoegde schermafbeelding en algemene toestelgegevens door aan de ontwikkelaar. Die worden alleen gebruikt om het spel te verbeteren en met niemand anders gedeeld.

De website white-maze.steefbeest.nl en de browserversie op play.white-maze.steefbeest.nl plaatsen geen cookies en gebruiken geen trackers. De browserversie bewaart dezelfde resultaten in de eigen opslag van je browser.

Vragen: privacy@steefbeest.nl

Laatst bijgewerkt: <datum van publicatie>
```

App Privacy in App Store Connect: **Data Not Collected**. Tracking: **No**. Basis: design 24.11.1. Re-check before
every release that adds network access (phase 3: online profile through Pulse); from then on the answers change.

## 8. Age rating

Answers for Apple's age rating questionnaire:

| Topic | Answer |
|---|---|
| Violence (cartoon, fantasy, realistic) | None: there are no enemies and no attacks; touching spikes makes Lilith tip over and fade, then she returns to the start, without injury shown. Owner decides; if in doubt, "Infrequent/Mild Cartoon or Fantasy Violence", which may raise the rating. |
| Horror or fear themes | None |
| Sexual content, nudity, profanity or crude humour | None |
| Alcohol, tobacco, drug use or references | None |
| Mature or suggestive themes; medical or treatment information | None |
| Simulated gambling, real gambling, contests, loot boxes | None / No |
| Unrestricted web access | No |
| User-generated content, messaging or chat | No |
| Advertising | No |
| Parental controls, age assurance | No (not needed) |

Expected result: **4+**. Do not choose the Kids category: it brings extra review rules for no gain.

## 9. TestFlight test information

| Field | Value |
|---|---|
| Feedback email | Open (owner decides; existing address: privacy@steefbeest.nl) |
| Marketing URL | https://white-maze.steefbeest.nl/en/ (once T4 is online) |
| Privacy policy URL | https://white-maze.steefbeest.nl/en/privacy/ (once T4 is online; required for external testers) |
| Sign-in required | No |
| Contact for Beta App Review | The owner's name, phone and email (entered in App Store Connect only, never in the repository) |

Beta App Description, English:

```
White Maze is a calm platformer. Walk, jump and throw a white bead: where it hits, it becomes a ring that bounces you away from that surface. Reach the door of each level with as few rings as you can. This test version has 9 levels in three worlds, played in landscape with touch controls.
```

Beta App Description, Dutch:

```
White Maze is een rustig platformspel. Loop, spring en werp een witte kraal: waar hij raakt, wordt hij een ring die je van dat vlak wegkaatst. Haal de deur van elk level met zo min mogelijk ringen. Deze testversie heeft 9 levels in drie werelden, liggend te spelen met aanraakbediening.
```

What to Test, English:

```
Play the first levels in landscape. We would like to hear:
- Do walking with the left thumb and jumping feel tight and forgiving?
- Is aiming with the throw stick in slow motion comfortable, with jump and aim under the same thumb?
- Is anything hidden behind the Dynamic Island, the notch or the home bar, in either landscape direction?
- Is the game smooth? Pause, tap "Show frame rate", and note the lowest number on levels 1, 6 and 9.
Use the TestFlight screenshot feedback (take a screenshot in the game) for anything that looks wrong.
```

What to Test, Dutch:

```
Speel de eerste levels liggend. We horen graag:
- Voelen lopen met je linkerduim en springen strak en vergevingsgezind?
- Is richten met de werpstick in slow motion prettig, met springen en richten onder dezelfde duim?
- Valt er iets achter het Dynamic Island, de notch of de thuisbalk, in beide liggende richtingen?
- Loopt het spel soepel? Pauzeer, tik op "Beeldsnelheid tonen" en noteer het laagste getal in level 1, 6 en 9.
Gebruik de schermafbeelding-feedback van TestFlight (maak een schermafbeelding in het spel) voor alles wat er vreemd uitziet.
```

## 10. Later: App Review notes

```
White Maze is an offline platformer. No account or login is needed and the app makes no network connections. Open the app, pick level 1 and play in landscape: drag on the left half of the screen to walk, tap the jump button on the right, and drag the throw stick to aim (time slows down) and release it to throw a bead. Where the bead hits a surface it becomes a ring that bounces you away.
```

## 11. Later: screenshots

App Store screenshots in landscape for the 6.9-inch iPhone (2868 x 1320 or 2796 x 1290): temple, jungle ruin, cave,
the throw stick while aiming, and the chain at a finish. The kit's `shots.sh` caps at 1920 x 1440 (design 24.18.3).
