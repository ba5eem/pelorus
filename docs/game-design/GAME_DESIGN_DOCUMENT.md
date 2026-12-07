# Pelorus: Signal & Wake — Master Game Design Document (GDD)

**Title:** Pelorus *(by Cyclebyte)*  
**Tagline:** *The ocean is your playground.*  
**Platform:** Native iPhone & iPad (`iOS 17+` / `iPadOS 17+`, Pure Swift, SwiftUI, SceneKit/Metal, ARKit, Core Haptics, AVFAudio)  
**License & Ethos:** MIT Open Source · 100% Free · Zero Ads · Zero IAP/Subscriptions · Zero Tracking · 100% Offline  
**Document:** `GAME_DESIGN_DOCUMENT.md`  
**Status:** Phase 0 Proposal — Awaiting Approval Before Production Implementation

---

## 1. High-Concept Vision

*Pelorus* transforms real maritime navigation, Coast Guard search-and-rescue, and AIS/radar physics into a **sunlit, tactile coastal diorama game** playable with a single thumb in three seconds.

Instead of splitting players across four disconnected menus or overwhelming them with simulator gauges, *Pelorus: Signal & Wake* presents **one living pocket archipelago** with three seamlessly layered depths of play:
1. **Touch & Wonder (Ages 5+ & Zen Players):** Ripple reactive turquoise water, tap 30 authentic ships to hear their real baritone horns and bells, spot 12 breaching marine species for your Illustrated Logbook, and paint glowing seafoam wakes to guide vessels home in zero-fail *Peaceful Tide*.
2. **Conduct & Rescue (Commuters, Kids 9–12, & Teens):** Orchestrate bustling multi-pier harbors where container giants carve wide inertial arcs, crosswinds push drifting sailboats toward surf reefs, double-tapping blows half-ahead yield whistles, and slinging braided yellow towlines from your Coast Guard tugboat saves crews in distress.
3. **Sight & Master (Strategy Gamers & Maritime Enthusiasts):** Spin the machined **Brass Pelorus Sighting Ring** along the bottom thumb arc to project a golden radar/AIS sector through silver sea fog—separating real `!AIVDM`-transmitting vessels from cliff-bounced radar multipath ghosts while chasing 3-star Master Mariner ribbons and daily seeded voyages.

---

## 2. Core Gameplay Loop

```mermaid
flowchart TD
    A["Observe Horizon Bearing Pips & Weather Swell"] --> B["Touch & Paint Wake Ribbons to Shape-Matched Piers (○ △ □)"]
    B --> C{"Dynamic Sea Event?"}
    C -- "Calm Channel" --> D["Vessels Berth, Unload Cargo (Pop-Pop-Pop!), & Depart"]
    C -- "Fog Bank / Twin Blips" --> E["Sweep Brass Pelorus Ring -> Crystallize Real AIS Hull vs Multipath Ghost"]
    C -- "Engine Failure / Storm Drift" --> F["Drag Coast Guard Tugboat Towline -> Tow Vessel to Safe Pier"]
    E --> B
    F --> D
    D --> G["Spot Passing Wildlife / Rare Ships -> Stamp Illustrated Logbook"]
    G --> H["Complete Voyage -> Light Archipelago Lighthouse & Earn 1-3 Mariner Stars"]
```

---

## 3. Core Mechanics & Systems Specification

### 3.1 Direct Wake-Spline Navigation & Authentic Vessel Inertia
* **Spline Authoring:** Touching any routable vessel (`56×56pt` grab-halo) and dragging across water samples control points every `16pt`, fitting a smooth **Catmull-Rom / cubic Bezier wake spline** that bends naturally around islands.
* **Displacement-Driven Helm Physics (No Generic Arcade Speeds):**
  * **Nimble Craft** (*Pilot Cutter, Rigid Inflatable, Harbor Ferry*): High turn rate (`45°/s`), quick deceleration, narrow crisp foam wake.
  * **Medium Working Vessels** (*Fishing Trawler, Research Vessel, Coastal Schooner*): Moderate turn rate (`24°/s`), noticeable wind-leeway drift in crosswinds.
  * **Heavy Displacement Giants** (*ULCV Container Ship, LNG Carrier, Bulk Freighter*): Majestic wide minimum turning radius (`10°/s`) and long stopping momentum—if you draw a hairpin turn at the last second, the wake spline visibly shows a **minimum-radius amber arc** teaching real ship inertia intuitively! (Pro move: attach a Harbor Tugboat to tighten a giant ship's turn into a snug inner berth!)
* **Berth Unloading & Departure Cycle:**
  * Matching a vessel's emblem (`○`, `△`, `□`) to an available pier initiates automatic mooring, a `4s–7s` rhythmic cargo-crane unload (`3` visual crate hops), and either clean harbour-completion clearance or an outbound sea-channel departure arrow on advanced multi-wave stages.

### 3.2 Double-Tap Yield Horn & CPA Near-Miss System
* Our existing math in [`HarborSimulation.swift`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusCore/HarborSimulation.swift) computes exact **Closest Point of Approach (`DCPA` & `TCPA`)** between every vessel pair.
* When two vessels project `TCPA < 6.0s` and `DCPA < safeSeparation`, a subtle **amber trajectory tether** connects their predicted meeting point with two gentle harbor-bell chimes.
* **Player Counterplay:** Redraw one ship's wake curve *or* **double-tap** the give-way vessel to sound two short horn blasts (`··`) and drop its engine to half-ahead for `4 seconds`—effortlessly teaching real COLREGs give-way seamanship!

### 3.3 Coast Guard Tugboat & Physical Towlines
* Selectable green/orange **Harbor & Coast Guard Tugs (`✚`)** rest ready at the rescue slipway.
* Dragging from a tugboat directly onto a distressed vessel (blinking SOS lantern, smoking engine, or stuck in storm drift) routes the tug at flank speed and casts a **physical spring-damped yellow hawser towline**.
* Once latched, drawing a wake from the tug pulls both vessels in tandem to the repair/rescue pier (`✚`), or dragging a tug onto a wildlife oil/debris slick deploys a containment skimmer boom that restores murky water back to clear turquoise (*Terra Nil* restoration satisfaction).

### 3.4 The Diegetic Brass Pelorus Sighting Ring (AIS vs. Multipath Ghosts)
* **Why This Mechanic Exists:** In the original 2018 maritime engineering project behind Cyclebyte's portfolio, coastal radar suffered from false multipath echoes bouncing off cliffs and bridges, solved by fusing directional bearing optics with decoded ITU-R M.1371 `!AIVDM` AIS bitstreams.
* **How It Plays as a Pure Tactile Toy:**
  * Inside fog banks or storm squalls, mystery contacts appear only as pulsing acoustic rings (`?`).
  * Rotating the **Brass Pelorus Ring** at the bottom of the screen sweeps a `32°` golden optical-AIS sector beam across the harbor (`000°–359°`).
  * When the beam crosses a **Real Vessel**, [`AisCodec.swift`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusCore/AisCodec.swift) decodes its live offline `!AIVDM` payload—crystallizing the hull out of the fog for `10 seconds` (and displaying its real callsign & MMSI flag along the brass rim if desired!) so you can draw its wake!
  * When the beam crosses a **Multipath Radar Ghost** near sea cliffs, the false echo shimmers with chromatic interference lines and dissolves with a soft glass chime—freeing your attention from decoy clutter!

### 3.5 Peaceful Tide vs. Voyage & Daily Tide Modes (Inside One World)
* **Archipelago Voyages (Campaign):** 25 handcrafted 3-minute voyages across 5 coastal biomes structured via wordless *Kishōtenketsu* pacing, each awarding 1 to 3 Mariner Stars.
* **Peaceful Tide (Toggleable Anytime via the Harbor Bell):** Zero failure conditions, rubber-fender soft bounces, gentle tide speed, frequent visiting rare ships and marine wildlife—safe for a 5-year-old solo or an adult winding down before sleep.
* **Daily Tide (Offline Deterministic Challenge):** Uses `YYYY-MM-DD` seeded into [`DeterministicRNG.swift`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusCore/DeterministicRNG.swift) to generate the exact same 3-minute weather, traffic, and fog puzzle on every iPhone/iPad worldwide with zero internet connection.

---

## 4. Five Handcrafted Archipelago Biomes (World Structure)

| Region | Biome Visual Mood | Mechanics Introduced (*Kishōtenketsu*) | Signature Vessels & Wildlife |
|---|---|---|---|
| **1. Gull's Roost Sound** | Sunlit turquoise coves, pine islets, white wooden piers | Wake drawing (`○`, `△`), surf rocks, double-tap yield horn | Island Ferry, Gaff Schooner, Harbor Tug · Bottlenose Dolphins, Harbor Seals |
| **2. Copperhead Fjord** | Dramatic granite sea cliffs, silver morning fog banks | **Brass Pelorus Sighting Ring**, fog piercing, cliff multipath ghosts | Coastal Freighter, Pilot Cutter, Hydrofoil · Humpback Whales, Puffins |
| **3. Gale Point Outer Shoals** | Rolling emerald swells, crosswind streaks, revolving red-white lighthouse | **Coast Guard Towline Rescues**, engine-dead drift, 5-second pocket-watch rewind | USCG Cutter, Lifeboat, Fishing Trawler · Sea Otters, Basking Sharks |
| **4. Port Meridian Narrows** | Golden-hour industrial heritage port, gantry cranes, tidal current ribbons | **Heavy Displacement Tanker/ULCV Inertia**, tug-assisted tight berthing, 3-class piers (`○ △ □`) | ULCV Container Giant, LNG Carrier, Crane Barge · Manta Rays, Pelicans |
| **5. Starlight Atoll** | Starlit indigo sea, **bioluminescent teal wakes**, night thunderstorm squalls | Full symphony: night running lights, lighthouse beams, Pelorus fog + multi-tug storm rescues | Research Submersible, Tall Ship *Barkentine*, Polar Icebreaker · Orcas, Glowing Jellyfish Blooms |

---

## 5. Viewing Perspectives & Low-Fatigue Tabletop AR

Instead of jarring mode switches, a subtle **Optical Prism button** lets players view any harbor in three harmonious camera framings:
1. **Harbor Diorama View (Default — Portrait & Landscape):** `52°` elevated tilt-shift miniature angle optimized for effortless one-thumb wake drawing and full basin visibility.
2. **Lighthouse Watch View:** Low sweeping panoramic angle from the harbor lighthouse balcony—spectacular for admiring ships gliding past at dusk or watching whales breach up close.
3. **Seated Tabletop AR (`ARKit` Optional Enhancement):** Anchors the harbor as a crisp `0.45m × 0.45m` miniature wooden-rimmed diorama tray right on a coffee table or desk, supporting two-finger turntable rotation and pinch-scaling so players never have to stand up or suffer arm fatigue.

---

## 6. Technical Architecture Mapping Onto `PelorusCore`

We preserve and extend our zero-dependency offline Swift package architecture in [`Packages/PelorusKit`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit):

```
Pelorus.xcodeproj
 ├── PelorusApp (iOS/iPadOS App Target, Zero Network Permissions, Info.plist)
 └── Packages/PelorusKit
      ├── Sources/PelorusCore (100% Pure Deterministic Swift — Unit Tested)
      │    ├── WakeSplineEngine.swift       [NEW: Catmull-Rom fitting, minimum turn-radius clamping, island avoidance]
      │    ├── PelorusBeamResolver.swift    [NEW: Brass Pelorus sector cone, !AIVDM fog reveal vs. multipath ghost decay]
      │    ├── TugTowlinePhysics.swift      [NEW: Spring-damped hawser coupling & tug-assist turn boost]
      │    ├── RewindRingBuffer.swift       [NEW: Zero-alloc 5-second deterministic state snapshot ring buffer]
      │    ├── HarborSimulation.swift       [REFACTOR: Unified world loop replacing 4 fragmented modes; <=8 iMOT ship cap]
      │    ├── AisCodec.swift               [KEEP: Genuine ITU-R M.1371 6-bit !AIVDM encoder/decoder]
      │    ├── VesselCatalog.swift          [ENHANCE: Displacement inertia profiles + acoustic horn signatures for 30 ships]
      │    ├── MarineWildlife.swift         [KEEP/ENHANCE: Biome-linked surfacing behaviors for 12 species]
      │    ├── MissionCatalog.swift         [REFACTOR: 25 Kishotenketsu voyages across 5 biomes + Daily Tide calendar seed]
      │    ├── DeterministicRNG.swift       [KEEP: SplitMix64 reproducible simulation & Daily Tide seeds]
      │    └── ProfileStore.swift           [ENHANCE: <50ms atomic scenePhase autosave + Logbook stamps]
      │
      ├── Sources/PelorusUI (Tactile Diorama Renderer, Audio, Core Haptics & Diegetic Controls)
      │    ├── HarborDioramaScene.swift     [NEW/UPGRADE: Living ripple/wake Metal/SceneKit shaders, surf foam, 4 lighting moods]
      │    ├── TouchWakeGestureLayer.swift  [NEW: 56pt grab-halos, direct wake-ribbon drawing, double-tap horn, pinch-zoom]
      │    ├── BrassPelorusControl.swift    [NEW: Bottom thumb-arc machined brass compass bezel with 5° haptic detents]
      │    ├── MaritimeAudioHaptics.swift   [NEW: Procedural marimba/horn AVAudioEngine synth + CHHapticEngine causal grammar]
      │    ├── IllustratedLogbookView.swift [UPGRADE: Warm parchment field guide with horn audition & wildlife sketches]
      │    └── ArchipelagoTransition.swift  [NEW: Seamless camera pan between coves; zero dashboard mode cards]
      │
      └── Tests/PelorusCoreTests (Wired into BOTH SwiftPM & Xcode Scheme CI!)
```

---

## 7. Proposed Post-Approval Implementation Roadmap (Phases 1–5)

> **STOP-GATE REMINDER:** No production Swift code will be modified until you review Phase 0 and approve this direction and roadmap.

* **Phase 1 — Unified Core Simulation, Wake Splines & CI Test Wiring:**
  * Implement `WakeSplineEngine`, displacement turning-radius physics, `TugTowlinePhysics`, `PelorusBeamResolver`, `RewindRingBuffer`, and `<50ms` interruption autosave in `PelorusCore`.
  * Wire `PelorusCoreTests` directly into `Pelorus.xcodeproj`'s shared `Pelorus` test scheme so GitHub Actions macOS Xcode CI runs both `build` and `test` green on every push.
* **Phase 2 — Tactile Water Diorama, Gesture Layer & Diegetic Brass Pelorus:**
  * Strip out v0.1's 14-control `TitleOceanOverlay` and `SelectedVesselCard` dock-button drawer.
  * Build direct capacitive wake-ribbon drawing on living reactive water, `○ △ □ ✚` physical pier flags, tugboat towline slinging, and the bottom-arc `BrassPelorusControl`.
* **Phase 3 — Visual Craftsmanship, 5 Biomes & 25 *Kishōtenketsu* Voyages:**
  * Craft the 4 dynamic lighting moods (Morning Breeze, Golden Hour, Silver Sea Fog, Bioluminescent Night), surf-ringed islands, expressive 3D miniature hulls, smooth cove-to-cove archipelago camera transitions, and the parchment Illustrated Logbook.
* **Phase 4 — Audio-Haptic Polish, Accessibility & Seated Tabletop AR:**
  * Implement `CHHapticEngine` causal patterns, procedural ship horns/bells/marimba docking triads, VoiceOver Spatial Radar Rotor, triple-redundant colorblind wake patterns, Calm Tide speed assist, and turntable Seated Tabletop AR.
* **Phase 5 — Device Playtesting on Your Mac/iPhone/iPad & Tuning:**
  * Execute [`PLAYTEST_PLAN.md`](file:///home/antigravity/pelorus-ios/docs/game-design/PLAYTEST_PLAN.md) benchmarks (`5s / 15s / 30s / 60s / 5m` gates), tune touch hit-halos and frame-pacing thermals, and tag `v1.0.0` Open Source release.
