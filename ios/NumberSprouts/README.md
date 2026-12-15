# Number Sprouts — math flash cards for Chad's kids

A small, offline, ad-free iPhone game for ages 6–8. One card at a time; answer
it; every miss shows the trick that cracks it. Built from `BRIEF.md` (Cowork's
brief, approved by Chad), with Primes as its bones.

* **Bundle ID:** `com.chiarotinkertools.numbersprouts` · iPhone, portrait · iOS 17+
* **On the App Store** (1.0 submitted 2026-12-15). Listing text and screenshots: `AppStore/`. Privacy and support page: https://driver-cyber.github.io/number-sprouts-app/
* **Nothing leaves the phone:** profiles and stars live in UserDefaults. No
  network, no ads, no analytics, no links out. **Silent:** haptics only, with no
  read-aloud and no sounds (Chad, after playing: speech paused his music).

## Structure (changed from the brief, by Chad)

The home screen picks a **concept** at the top (Even or Odd, Bigger or Smaller,
Add & Subtract, Times Tables), then a **mode named by its skill**, each with its
own stars, instead of one Easy-to-Hard slider. A kid who has a skill down goes
straight to the next one rather than wading through random easy cards. Under
the hood the modes still map to the brief's Sprout → Grow → Stretch.

| Even or Odd mode | Level | Cards |
|---|---|---|
| Pair the dots | Sprout | 1–10, dots on the card |
| Numbers to 20 | Grow | 1–20, the numeral only |
| Last digit | Stretch | 10–999; past 20 the trick is "look at the last digit" |

## Make It True

A few numbers; put them in order with signs between until the math is true
(1, 1, 2 → 1 + 1 = 2, or 2 − 1 = 1). Every true order counts as a way, so
3 × 5 = 15 and 15 ÷ 3 = 5 are both found; the same way with its sides swapped
is not a new one. A star for each new way.

| Level | Numbers | Signs |
|---|---|---|
| Easy | three single digits | + − |
| Medium | adds one double digit | + − × ÷ |
| Hard | four numbers: 2 × 4 + 3 = 11, or 2 + 6 = 5 + 3 | + − × ÷, × and ÷ first |

Three ways to see the same puzzle, switchable at any time: **Tiles** (drag
numbers and signs, = included, into a strip), **Scale** (= means both pans weigh
the same; the beam tips as you go) and **Machine** (pick what should come out,
turn the dials, pull the lever). Every Hard puzzle has a three-and-one way, so
the Machine can always solve it.

## Home

A menu: **Math Quest** first, as a big tile with the kid's buddy on it, then
Paint by Number (its own screen, with the To 10 / To 20 switch), Make It True,
Dot to Dot, Draw your own and Number games.

## Math Quest

Three chapters of six stops (The Wishing Star, The Frozen Bell, The Storm
Crown), two bosses each. Every beast is original, drawn from parts in one
house style (`BeastArt.swift`; `swift tools/beast-sheet.swift` renders them
all on the Mac): 40 beasts in eight elements. Each element is strong against
one or two others, which doubles a hit.

* **Buddy:** pick Cinder, Puddles or Sprig. Wins give experience (wild 1, stop
  2, boss 3; two points a level). Buddies change form at Lv 5 and 12, other
  beasts at Lv 7, with a "What's happening?" scene. Any caught beast can be the
  buddy (Beast Book).
* **Catching:** each chapter's tall grass has wild beasts. Beat one, then solve
  one more to catch it in a Star Jar; two jars. A beast beaten at a stop joins
  the team. The two buddies not picked turn up in Chapter 2 and 3 grass.
* **Math by chapter:** within 10/20, then to 100, then times tables (×2 ×5 ×10,
  some ×3 ×4); bosses attack with two-digit problems. A miss shows the trick;
  a worn-out buddy rests and tries again, never game over.
* **Old saves:** a buddy and a count of stops become a team with the
  experience of every win, plus every beast already beaten.
* **Publishable:** creature collecting, but nothing borrowed: no balls,
  trainers or gyms; the jar is a gold Star Jar and the collection a Beast Book.
* **Screenshots (Debug builds only):** launch with `NS_SHOT=home|paint|quest`
  and `NS_STAGE=map|book|story|battle|wild|evolve|finale` (via
  `SIMCTL_CHILD_*`) to start on a screen as a demo player.

## Layout

| Path | What |
|---|---|
| `NumberSprouts/Modes.swift` | every concept and its modes, in one list |
| `NumberSprouts/Round.swift` | the shared Card, one round of ten, choices, haptics |
| `NumberSprouts/EvenOdd.swift`, `Compare.swift`, `AddSub.swift`, `Times.swift` | the card engines (seedable) |
| `NumberSprouts/Pictures.swift`, `Draw.swift`, `DotToDot.swift` | Draw: the pictures, Color by Number, Dot to Dot and Explore |
| `NumberSprouts/MakeTrue.swift` | Make It True: puzzles, every true way, why a try isn't true |
| `NumberSprouts/MakeTrueView.swift`, `MakeTrueBoards.swift` | its screen, and the Tiles, Scale and Machine boards |
| `NumberSprouts/Beasts.swift`, `BeastArt.swift` | every beast and element; the parts-based drawing |
| `NumberSprouts/Quest.swift`, `QuestMath.swift` | chapters, stops, saves, one battle; the problems by tier |
| `NumberSprouts/QuestView.swift`, `QuestPieces.swift` | map, story, battle, catching; Beast Book, backdrops, change of form |
| `NumberSprouts/Profiles.swift` | kid profiles and per-profile progress (`AppModel`) |
| `NumberSprouts/WhoView.swift` | "Who's playing?", add and edit a player |
| `NumberSprouts/HomeView.swift` | the home menu, Paint by Number, the card games' concept bar and tiles, the player badge |
| `NumberSprouts/PlayView.swift` | the card loop: drag into a basket, glow, star burst, shake |
| `NumberSprouts/TrickCard.swift` | the Trick card and its visuals, and the round summary |
| `NumberSprouts/Theme.swift` | bright palette (Even blue, Odd orange), rounded type, big buttons |
| `NumberSproutsTests/` | engine, round and profile tests |
| `tools/make-icon.swift` | draws the app icon (`swift tools/make-icon.swift <out.png>`) |
| `handoff/` | the Mac ↔ Cowork channel for this build |

Run the tests with ⌘U, or:

```
xcodebuild test -project NumberSprouts.xcodeproj -scheme NumberSprouts \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```
