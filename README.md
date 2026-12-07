# Pelorus by Cyclebyte

**The ocean is your playground.**

**Free · No ads · No tracking · 100% Offline · Open Source (MIT)**

[![Build & Test Pelorus (iOS & iPadOS)](https://github.com/ba5eem/pelorus/actions/workflows/ios-build-and-test.yml/badge.svg)](https://github.com/ba5eem/pelorus/actions/workflows/ios-build-and-test.yml)

`Pelorus` is a native **iPhone & iPad** tactile coastal diorama, harbor-conducting, search-and-rescue, and maritime signal adventure built in pure Swift, SwiftUI, SceneKit, ARKit, Core Haptics, and procedural CoreAudio—growing directly out of Baseem Missaghi's original 2018 [`AIS-to-AR` (`logreader`)](https://github.com/ba5eem/aisToAR) hardware project in Honolulu, Hawaiʻi.

---

## Pelorus: Signal & Wake (Unified Toy-to-Instrument Design)

Rather than hiding behind cluttered menus or simulator gauges, **Pelorus** opens in `<1.5 seconds` directly onto a sunlit, reactive 3D ocean where complexity emerges naturally across every age group:

1. **Touch & Wonder (Ages 5+ & Peaceful Tide):**
   - Touch the ocean to send concentric turquoise ripples and marimba droplets across the cove.
   - Tap any of **30 vessels** to hear its synthesized baritone horn, or tap **6 marine wildlife species** (humpback whales, spinner dolphins, green sea turtles, swimming penguins) to stamp sketches into your **Salt-Worn Parchment Harbor Logbook** (complete with 1-tap offline Read-Aloud narration!).
   - Ring the **Peaceful Tide Harbor Bell** anytime for zero timers, zero failure conditions, and soft rubber-fender bounces.
2. **Conduct & Rescue (Direct Capacitive Wake Painting & Tug Towlines):**
   - Paint curving seafoam (and night-bioluminescent!) wake splines directly from any ship's bow (`56pt` forgiving grab-halo) onto shape-matched wooden piers (`●` Circle, `▲` Triangle, `■` Square, `✚` Cross—triple-redundant for pre-literate & colorblind clarity).
   - Double-tap a vessel to blast two short COLREGs yield whistles (`··`) and drop to half-ahead speed, or tap the **5-Second Brass Pocket-Watch Rewind** after a storm grounding.
   - Drag braided yellow towlines from your **Coast Guard Tugboat (`✚`)** onto disabled boats drifting toward surf reefs.
3. **Sight & Master (The Machined Brass Pelorus Ring):**
   - Slide your thumb across the **Brass Pelorus Sighting Bezel** in the one-handed portrait thumb arc (`5°` Core Haptics detents) to sweep a golden dielectric radar/AIS beam across silver sea fog—crystallizing real ITU-R M.1371 `!AIVDM` ships while dissolving `*FF` cliff-bounced multipath radar ghosts!
4. **Low-Fatigue Seated Tabletop AR (`ARKit` Optional Enhancement):**
   - Anchor a compact `0.45m × 0.45m` miniature harbor tray onto your coffee table or desk with two-finger turntable rotation and pinch-scaling—never requiring you to stand up or walk around furniture.

---

## Phase 0 Research & Game Design Suite

All 13 pre-production research, Apple UX, behavioral psychology, accessibility, and playtesting specifications live in [`docs/game-design/`](./docs/game-design/):

- [`GAME_RESEARCH.md`](./docs/game-design/GAME_RESEARCH.md) · [`COMPETITOR_ANALYSIS.md`](./docs/game-design/COMPETITOR_ANALYSIS.md) · [`PLAYER_PSYCHOLOGY.md`](./docs/game-design/PLAYER_PSYCHOLOGY.md)
- [`IOS_UX_GUIDELINES.md`](./docs/game-design/IOS_UX_GUIDELINES.md) · [`GAMEPLAY_CONCEPTS.md`](./docs/game-design/GAMEPLAY_CONCEPTS.md) · [`VISUAL_DIRECTION.md`](./docs/game-design/VISUAL_DIRECTION.md)
- [`PLAYER_JOURNEY.md`](./docs/game-design/PLAYER_JOURNEY.md) · [`GAME_DESIGN_DOCUMENT.md`](./docs/game-design/GAME_DESIGN_DOCUMENT.md) · [`PROGRESSION_SYSTEM.md`](./docs/game-design/PROGRESSION_SYSTEM.md)
- [`ACCESSIBILITY.md`](./docs/game-design/ACCESSIBILITY.md) · [`PLAYTEST_PLAN.md`](./docs/game-design/PLAYTEST_PLAN.md) · [`DESIGN_ANTI_PATTERNS.md`](./docs/game-design/DESIGN_ANTI_PATTERNS.md) · [`RESEARCH_SOURCES.md`](./docs/game-design/RESEARCH_SOURCES.md)

---

## Project Structure

```text
pelorus-ios/
├── Pelorus.xcodeproj            # Universal iPhone & iPad Xcode 15.4 / 16+ project (iOS 17.0+)
├── PelorusApp/                  # App entry (@main), Info.plist, and 1024x1024 AppIcon
├── Packages/PelorusKit/         # Zero-dependency Offline Swift Package
│   ├── Sources/PelorusCore/     # WakeSplineEngine, PelorusSightingAndTow, RewindRingBuffer, AisCodec, HarborSimulation
│   ├── Sources/PelorusUI/       # Tactile 3D Diorama, BrassPelorusControl, Core Haptics, Offline TTS Logbook, Seated AR
│   └── Tests/PelorusCoreTests/  # XCTest suite (Mercator parity, !AIVDM, CPA, wake splines, Pelorus beam, 5s rewind, autosave)
├── docs/game-design/            # 13-document Phase 0 Game Design & Apple UX Research Suite
├── LICENSE                      # MIT License
└── PRIVACY.md                   # Zero-tracking, zero-ads, 100% offline guarantee
```

---

## Running & Playtesting in Xcode on macOS

1. Clone `https://github.com/ba5eem/pelorus` and open `Pelorus.xcodeproj` in **Xcode 15.4 or Xcode 16+**.
2. Select **`Pelorus`** and run (`⌘R`) on any **iPhone** or **iPad Simulator** (or physical device to test Core Haptics & Seated Tabletop AR).
3. To run the deterministic unit test suite from Terminal or Xcode:
   ```bash
   cd Packages/PelorusKit
   xcodebuild test -scheme PelorusKit -destination 'platform=iOS Simulator,name=iPhone 16'
   ```
4. Use [`docs/game-design/PLAYTEST_PLAN.md`](./docs/game-design/PLAYTEST_PLAN.md) to run the `5s / 15s / 30s / 60s / 5m` observational playtest gates across kids and adults!

---

## Cyclebyte Open-Source Pledge

Like every project under **Cyclebyte**, Pelorus is **Free, Ad-Free, Zero-Tracking, 100% Offline, and Open Source** ([MIT License](./LICENSE)).
