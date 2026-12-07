# Phase 0 Guardrails — Design Anti-Patterns & Prototype Deprecation List

**Project:** Pelorus by Cyclebyte  
**Document:** `DESIGN_ANTI_PATTERNS.md`  
**Status:** Phase 0 Complete (Pre-Production Gate)

---

## 1. Extractive Mobile Industry Anti-Patterns (Permanently Banned)

Per Cyclebyte's charter (**Free. No ads. No tracking. Open Source.**) and Self-Determination Theory research, the following mechanics are **strictly forbidden** in *Pelorus*:

1. **NO Interstitial, Banner, or "Rewarded" Video Ads:** Hipster Whale noted interstitial ads are literal exit doors from immersion; Cyclebyte bans *all* ad SDKs permanently.
2. **NO Energy / Fuel Meters or Wait Timers:** *Harry Potter: Wizards Unite* proved that stopping an enthusiastic player after 20 minutes destroys trust.
3. **NO Punitive Daily Streak Counters:** *Daily Tide* celebrates playing today's calendar seed without ever shaming or resetting a player who takes days off.
4. **NO Virtual Currencies, Gems, Loot Crates, or Ship Paywalls:** All 30 vessels and 12 marine species are earned purely through exploration and seamanship.
5. **NO Push Notifications, Account Walls, or "Rate Us!" Popups Interrupting Gameplay:** Respect player serenity unconditionally.
6. **NO Analytics, Crash-Tracking Beacons, or Fingerprinting SDKs:** Zero outbound network sockets (`URLSession` / `Network` imports remain banned across the codebase).

---

## 2. Mobile Gameplay & UI/UX Anti-Patterns (Learned from Research)

| Anti-Pattern | Where It Failed in Studied Games | How *Pelorus* Explicitly Prevents It |
|---|---|---|
| **Menu-Before-Toy Cold Launch** | Generic mobile simulators (and our own `pelorus-ios` v0.1!) greet players with mode cards and settings toolbars before touching the world. | Cold launch opens **directly onto living sunlit water** with one inviting boat and glowing pier in `<1.5s`. |
| **Modal Tool / Mode Toggles for Basic Touch** | Early whiteboxes of *The Room* forced toggling "Move" vs. "Interact" buttons, causing players to tap dead controls and blame the puzzle. | **Context-free direct touch:** tap to greet/honk, drag ship to paint wake, drag tug to tow, pinch to zoom, spin bottom brass ring for Pelorus beam. |
| **Two-Step CRUD Inspector Routing** | Our `pelorus-ios` v0.1 [`GameHUDView.swift`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusUI/GameHUDView.swift) required tapping a ship, reading a bottom card, and tapping `"Pier A"`. | **Deleted in Phase 2.** Replaced by direct finger wake-painting onto physical piers (plus tap-ship -> tap-pier accessibility support). |
| **Blocking Cutout Text Tutorials** | Grayed-out screens with *"Welcome Captain! Tap the highlighted button to continue (1/9)"* cause immediate mobile churn (*Good Sudoku* case study). | **Wordless *Kishōtenketsu* cove design:** visual water shimmers and safe 1-ship discovery teach every verb without a single modal dialog box. |
| **Unfair Simultaneous Edge Spawns** | *Harbor Master* (IGN review) and *Mini Motorways* (App Store reviews) frustrated players when units spawned overlapping or right on top of hazards. | **Bearing-Clearance Scheduler + 8-Second Horizon Forecast Pips** guarantee fair spatial reaction time on every arrival. |
| **18-Minute Slow-Burn Instant Permadeath** | *Flight Control* ended a 20-minute run on 1 pixel touch, forcing a tedious 5-minute slow restart. | **Brisk 3-minute Voyages** + **Double-Tap Yield Horn** + **5-Second Pocket-Watch Rewind** + zero-fail **Peaceful Tide**. |
| **Exceeding the ~8-Object Human Tracking Limit** | Sandbox traffic games that dump 15–25 moving units onto a 6-inch screen trigger cognitive panic (`PMC3911935` iMOT study). | Hard cap of **8 simultaneous active vessels**; late-game challenge comes from inertia, fog Pelorus sighting, currents, and tug rescues—not unreadable clutter. |
| **Dark Night Levels With Invisible Obstacles** | *Alto's Odyssey* App Store complaint when night rain obscured dark rocks on dim commuter screens. | Night water uses **glowing bioluminescent wakes**, self-lit ship running lights, white breaking surf foam around every rock, and sweeping lighthouse beams. |
| **"Gorilla Arm" Mandatory Camera AR** | *Minecraft Earth* & *Wizards Unite* failed when sessions required holding a phone aloft and walking around rooms. | AR is **100% optional**, anchored to a **seated coffee-table `0.45m` tray** with two-finger turntable rotation and automatic haptic muting. |
| **Generic Glassmorphism Cards & Pill Soup** | AI-generated SwiftUI dashboards full of `.ultraThinMaterial` cards, segmented pickers, and SF Symbol badge rows look like enterprise utilities, not games. | **92% unobstructed ocean canvas**; only physical diegetic brass/canvas nautical instruments touch the screen perimeter. |

---

## 3. Specific `pelorus-ios` v0.1 Prototype Elements Slated for Replacement (Post-Approval)

To make our transition from Phase 0 research into Phase 1/2 production crystal clear, here is what we **keep** vs. **retire** in [`/home/antigravity/pelorus-ios`](file:///home/antigravity/pelorus-ios):

| Existing v0.1 Component | Verdict | Rationale |
|---|---|---|
| [`AisCodec.swift`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusCore/AisCodec.swift) | **KEEP & SHOWCASE** | Authentic ITU-R M.1371 `!AIVDM` bit-level codec powers the Brass Pelorus fog-beam truth check. |
| [`DeterministicRNG.swift`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusCore/DeterministicRNG.swift) | **KEEP** | Guarantees reproducible simulation physics, 5-second rewind determinism, and offline *Daily Tide* seeds. |
| [`VesselCatalog.swift`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusCore/VesselCatalog.swift) & [`MarineWildlife.swift`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusCore/MarineWildlife.swift) | **KEEP & ENRICH** | Expand 30 vessels with realistic turning-radius inertia classes, geometric berth emblems (`○ △ □ ✚`), and horn synth profiles. |
| [`ProfileStore.swift`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusCore/ProfileStore.swift) | **KEEP & UPGRADE** | Add `<50ms` atomic in-voyage `scenePhase` interruption snapshot alongside offline family profiles. |
| `TitleOceanOverlay` (4-mode card strip + 14 buttons in [`PelorusRootView.swift`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusUI/PelorusRootView.swift)) | **RETIRE & REPLACE** | Violates 5-second toy-first cold launch; replace with direct-touch living cove opening. |
| `SelectedVesselCard` dock-picker text buttons in [`GameHUDView.swift`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusUI/GameHUDView.swift) | **RETIRE & REPLACE** | Violates tactile direct manipulation; replace with `TouchWakeGestureLayer` spline wake-drawing & tug towline dragging. |
| 4 Separate Siloed `GameMode`s (`Explorer`, `Coast Guard`, `Harbor Master`, `Command Center`) | **UNIFY INTO ONE WORLD** | Merge discovery, wake conducting, tug rescues, and Brass Pelorus fog sighting into one cohesive coastal diorama with an anytime *Peaceful Tide* bell. |
