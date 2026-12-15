# Native iPhone apps — index

Every native app lives on `main`, one folder each. Start here when asked
for **Number Sprouts**, **Lingo Sprouts** or **Primes**, then read that
app's own README.

| App | Folder | Bundle ID | Status |
|---|---|---|---|
| **Number Sprouts** (math, for Chad's kids) | [`NumberSprouts/`](NumberSprouts/README.md) | `com.chiarotinkertools.numbersprouts` | Family install; App Store later |
| **Lingo Sprouts** (letters, sounds, words) | [`LingoSprouts/`](LingoSprouts/README.md) | `com.chiarotinkertools.lingosprouts` | Family install; App Store later |
| **Primes** | [`Primes/`](Primes/README.md) | — | On the App Store |

## Rules for the Sprouts apps

* **Native only.** Swift / SwiftUI Xcode projects. There is no web version
  and none is kept in parallel (Chad, 2026-12-14).
* **One branch.** The Sprouts apps live on `main`. Work on a short feature
  branch and merge back; never leave an app only on a side branch (until
  2026-12-14 Number Sprouts lived only on `kids-math-v1` and Lingo Sprouts
  only on `lingo-sprouts-v1`, so each one looked missing from the other).
* The two Sprouts apps share bones (profiles, card loop, trick card, theme)
  but are separate Xcode projects with separate code; a fix in one may be
  wanted in the other.
* Open each with its `.xcodeproj`. Install to Chad's iPhone over Wi-Fi with a
  Release build and `xcrun devicectl device install app`.
* Nothing in `ios/` is deployed by Cloudflare Pages, which publishes only `src/`.
