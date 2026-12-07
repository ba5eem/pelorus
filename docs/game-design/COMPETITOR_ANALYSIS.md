# Phase 0 Research — Competitor Analysis & Prototype Audit

**Project:** Pelorus by Cyclebyte  
**Document:** `COMPETITOR_ANALYSIS.md`  
**Status:** Phase 0 Complete (Pre-Production Gate)

---

## 1. Competitive Landscape Overview

*Pelorus* sits at the uncrowded intersection of **four mobile categories** that almost never talk to each other:

1. **Line-Drawing Traffic Conductors** (*Flight Control*, *Harbor Master*, *Air Control 2*)
2. **Realist Maritime & Radar Simulators** (*Ship Mooring 3D*, *Sailaway*, *MarineTraffic / Boat Beacon* AR utilities)
3. **Cozy Ecological & Diorama Discovery Games** (*Alba: A Wildlife Adventure*, *Townscaper*, *Sea Hero Quest*)
4. **Tactile Instrument & AR Tabletop Games** (*The Room*, *LEGO Builder's Journey*, *Angry Birds AR: Isle of Pigs*)

No existing iOS title combines **authentic maritime engineering** (AIS radio physics, radar multipath ghosts, COLREGs right-of-way, CPA collision geometry) with **effortless family-friendly tactile toy design**—and certainly none does so as a **100% free, ad-free, offline, open-source** gift to players.

---

## 2. Category-by-Category Competitor Teardown

### 2.1 Line-Drawing Maritime & Aviation Games
* **Key Titles:** *Harbor Master* (Imangi Studios), *Flight Control* (Firemint/EA), *Trains / Conduct THIS!* (Northplay).
* **What They Do Brilliantly:**
  * Zero-explanation touch affordance: touch a moving vessel, drag a path to a color-matched pier, watch it steer smoothly along your finger's spline.
  * Immediate spatial tension when docking bays fill up (*Harbor Master*'s cargo-unloading dwell time forces players to draw temporary holding loops in open water).
* **Where They Fall Short:**
  * **Flat, Lifeless Environments:** Reviews of *Harbor Master* explicitly criticized static, non-reactive 2D water images that felt like a tabletop sticker rather than living sea.
  * **Binary Permadeath Frustration:** One minor hull graze after 12 minutes immediately ends the session with a harsh buzzer, alienating 5- to 8-year-olds and casual adults seeking relaxation.
  * **Zero Educational or Mechanical Depth Beyond Speed:** Difficulty scales almost exclusively by spawning *more* boats faster until screen clutter exceeds human cognitive tracking limits (~7–8 vessels), rather than introducing fog, wind currents, tugboat rescues, or radar mysteries.
  * **Modern Availability Decay:** Many 2009–2013 path-drawing classics are either delisted, locked behind subscriptions, or stuffed with interstitial ad SDKs.

### 2.2 Mobile Maritime Simulators & Real AIS/AR Utilities
* **Key Titles:** *Ship Sim 2019* (Ovidiu Pop), *Ship Mooring 3D*, *Naval Craft*, *Boat Beacon* / *MarineTraffic* (live AIS AR viewers).
* **What They Do Brilliantly:**
  * Capture the romance of vessel variety—container giants, harbor tugs, Coast Guard cutters, pilot launches, icebreakers, tall ships—and real nautical instrumentation (compasses, radar rings, horns, mooring lines).
* **Where They Fall Short:**
  * **Desktop UI Crammed onto Glass:** Tiny virtual steering wheels, telegraph throttle sliders, bow-thruster buttons, and dense numeric HUD tables (`SOG 11.4 KT | COG 243° | HDG 241°`) cover 40% of the screen.
  * **Unplayable at Home (for AIS Utilities):** Real AIS apps like *MarineTraffic* or *Boat Beacon* require live internet feeds and standing near an actual coastline to use AR camera overlays; inland or offline at home, they do nothing.
  * **Hostile Monetization:** Free ship sims on the App Store routinely interrupt docking maneuvers with unskippable 30-second ads and sell single ships for \$4.99–\$19.99.

### 2.3 Cozy Ecological & Spatial Maritime Adventures
* **Key Titles:** *Alba: A Wildlife Adventure* (ustwo Games), *Sea Hero Quest* (GLITCHERS), *Townscaper* (Oskar Stålberg), * Dredge* (Black Salt Games — mobile port).
* **What They Do Brilliantly:**
  * **Emotional Warmth & Cross-Age Magic:** *Alba* proves that scanning birds/dolphins into a tactile field guide and rescuing stranded wildlife captivates a 6-year-old and a 40-year-old parent sitting together.
  * **Tactile Water Delight:** *Townscaper* makes simply tapping open water feel musical and hypnotic.
  * **Bite-Sized Maritime Wayfinding:** *Sea Hero Quest* validated across 4.3 million players that reading a simple island chart and sighting buoys/flares in 3D water takes under 90 seconds to enjoy and exercises real human spatial cognition.
* **Where They Fall Short:**
  * *Townscaper* lacks living vessels, weather drama, or optional strategic goals once you build an island.
  * *Alba* uses 3rd-person character walking controls rather than harbor-wide strategic boat interaction.
  * *Dredge* leans into Lovecraftian horror, making it unsuitable for 5- to 8-year-olds.

### 2.4 Tactile Instrument & Tabletop AR Games
* **Key Titles:** *The Room* series (Fireproof Games), *LEGO Builder's Journey* (Light Brick), *Angry Birds AR: Isle of Pigs* (Resolution Games).
* **What They Do Brilliantly:**
  * *The Room*'s **Eyepiece Lens**—a physical brass monocle that swings over the screen to reveal an invisible spectral layer of reality—is one of the most memorable tactile mechanics in mobile gaming history.
  * *LEGO Builder's Journey* demonstrates how tilt-shift lighting and macro materials turn a small 3D footprint into a visual showcase on Apple Silicon.
* **Where AR Competitors Fall Short:**
  * AR-only titles (*Angry Birds AR*) require standing up and walking around a physical table to aim shots, leading to rapid physical fatigue after 5–8 minutes and zero playability on an airplane, in bed, or in dim rooms.

---

## 3. Feature & Experience Comparison Matrix

| Dimension | *Harbor Master* / *Flight Control* | Mobile Ship Sims (*Ship Sim*, etc.) | *Alba* / *Townscaper* | *The Room* / *Mini Motorways* | **Pelorus v0.1 Prototype** (Current Repo) | **Pelorus Target** (Phase 0 Recommendation) |
|---|---|---|---|---|---|---|
| **Time to First Fun Touch** | ~5s | 45–90s (menus + loading) | 2–10s | 3–8s | ~15–25s (Title overlay + mode cards) | **< 3 seconds** (Touch water/ship immediately) |
| **Primary Touch Mechanic** | Direct path-drawing spline | Clunky virtual helm/sliders | Tap to build / joystick walk | Direct drag / physical brass dial | Tap ship -> tap text button in bottom card | **Direct wake-drawing + tug towlines + brass Pelorus ring** |
| **Safe for Non-Reader (Age 5)** | Partial (instant crash game-over) | No (dense text/sliders) | Yes | Partial | Partial (`Kids Mode` toggle hidden in top bar) | **Native by default** (Zero required reading; soft bump in calm coves) |
| **Adult Strategic Mastery** | Moderate (speed reflexes only) | High tedium, low strategy | Low (toy/story only) | Very High | Moderate (CPA math exists under hood, weak UI) | **Very High** (Fog radar ghosts, tidal drift, CPA multi-ship choreography) |
| **Living Water & Atmosphere** | Static 2D image | Basic flat shaders | Charming stylized shaders | Crisp minimalist / rich PBR | Basic SceneKit plane (`HarborSceneController`) | **Interactive ripple field, glowing wake ribbons, golden-hour/storm lighting** |
| **Maritime Engineering Soul** | None | Shallow throttle physics | None | N/A | Strong (`AisCodec`, `HarborSimulation` CPA) | **Deeply Diegetic** (Brass Pelorus lens reveals AIS bearings & multipath ghosts!) |
| **AR Ergonomics** | None | None | None | None | Basic toggle (`ViewingPerspective`) | **Optional Seated Tabletop Diorama** (Zero walking/arm fatigue required) |
| **Monetization & Privacy** | Paid / legacy ads | Heavy Ads + VIP IAPs | Paid / Apple Arcade | Paid / Apple Arcade | Free, Offline, Zero Tracking, MIT | **Free, Offline, Zero Ads/Tracking, Open Source (MIT)** |

---

## 4. Candid Audit of Our Existing `pelorus-ios` v0.1 Prototype

Before designing forward, we must honestly critique the v0.1 Swift prototype currently in [`Packages/PelorusKit`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit) against the standards of Apple Design Award winners.

### What Is Worth Keeping in `PelorusCore`
* **Pure Offline Deterministic Simulation Foundation:** [`AisCodec.swift`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusCore/AisCodec.swift) (genuine ITU-R M.1371 6-bit `!AIVDM` encoding/decoding), [`DeterministicRNG.swift`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusCore/DeterministicRNG.swift), [`VesselCatalog.swift`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusCore/VesselCatalog.swift) (30 offline vessels), [`MarineWildlife.swift`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusCore/MarineWildlife.swift), and [`ProfileStore.swift`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusCore/ProfileStore.swift) (local JSON persistence with zero network imports) are clean, fast, zero-dependency Swift foundations.

### Critical UX & Game Design Flaws in v0.1 That Must Be Rebuilt
1. **Violation #1 — Menu Chrome Over the Toy ([`PelorusRootView.swift`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusUI/PelorusRootView.swift#L52-L120)):**
   * `TitleOceanOverlay` places a profile pill, a 3-way perspective segmented bar, sound/kids toggles, a title block, a 4-card horizontal mode switcher, a primary CTA button, and a 4-button bottom bar over the ocean on cold launch. That is **14 interactive UI controls** competing for attention before the player touches a boat.
2. **Violation #2 — Database CRUD Routing Instead of Tactile Path Drawing ([`GameHUDView.swift`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusUI/GameHUDView.swift)):**
   * Routing a vessel currently asks the player to tap a ship, read a bottom glass card (`SelectedVesselCard`), and tap a text button like `"Pier A"` or `"Pier B"`. This severs the player's finger from the water, requires reading/matching abstract labels, and throws away 15 years of touchscreen magic proven by *Flight Control*, *Harbor Master*, and *Mini Motorways*.
3. **Violation #3 — Artificial 4-Mode Siloing (`Explorer` / `Coast Guard` / `Harbor Master` / `Command Center`):**
   * Splitting discovery, rescue, traffic routing, and radar signal inspection into 4 separate modes forces players to self-diagnose what kind of fun they want before playing, and makes each individual mode thinner than the whole. Great games (*Alto's Odyssey*, *Alba*, *Super Mario Odyssey*) put **one rich physical world** on screen where simple verbs (poke ships, blow horns, spot whales) and deep verbs (draw efficient wakes, tow distressed boats, sweep the Pelorus radar lens through fog) coexist seamlessly!
4. **Violation #4 — Visual Dashboard Aesthetic Over Handcrafted Diorama:**
   * Translucent dark cards (`PelorusTheme.panelGlass`), capsule pills, and monospaced HUD readouts feel like a developer telemetry utility—not an enchanting coastal world that makes someone say, *"Wow, this is a beautiful game."*

---

## 5. Strategic Market Whitespace for Pelorus

By shedding dashboard chrome and uniting **tactile wake-drawing**, **expressive miniature vessels & marine wildlife**, and a **diegetic brass Pelorus sighting lens** (which lets players peer through sea fog to distinguish real vessels from cliff-reflected radar ghosts—the exact maritime engineering inspiration behind the original 2018 AIS-to-AR project!), *Pelorus by Cyclebyte* claims a completely unique niche on the App Store:

* **For a 5-year-old:** A sunlit wooden-and-ceramic toy harbor where tapping boats honks authentic horns, whales breach under your finger, and dragging a sparkling line in the water guides a colorful ferry home with zero failure screens.
* **For a teenager or commuter:** A crisp, one-thumb 3-minute harbor conductor & Coast Guard rescue game with tactile Core Haptics, seeded *Daily Tides*, and 3-star efficiency mastery.
* **For a strategy gamer or maritime enthusiast:** An atmospheric seamanship puzzle where squalls, tidal currents, heavy-tanker momentum, and fog-shrouded radar multipath reflections reward genuine spatial foresight.
