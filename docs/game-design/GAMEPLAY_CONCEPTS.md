# Phase 0 Exploration — Six Distinct Gameplay Concepts & Weighted Scoring

**Project:** Pelorus by Cyclebyte  
**Document:** `GAMEPLAY_CONCEPTS.md`  
**Status:** Phase 0 Complete (Pre-Production Gate)

---

## 1. Critical Starting Point: Challenging Our Existing `pelorus-ios` v0.1 Concept

Before inventing new concepts, we audited the v0.1 prototype currently in [`Packages/PelorusKit`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit). As documented in [`COMPETITOR_ANALYSIS.md`](file:///home/antigravity/pelorus-ios/docs/game-design/COMPETITOR_ANALYSIS.md), v0.1 suffers from three structural design mistakes:
1. **Menu-First Fragmentation:** Forcing players to choose among 4 disconnected modes (`Explorer`, `Coast Guard`, `Harbor Master`, `Command Center`) before touching a boat.
2. **Button-Card Routing:** Asking players to tap a ship and then tap a `"Pier A"` button inside a bottom card instead of touching and sculpting paths directly on the water.
3. **Simulator HUD Over Toy Physicality:** Exposing AIS engineering through monospaced text cards rather than turning bearing sighting and radar multipath reflections into a **tactile physical toy**.

If we benchmark v0.1 honestly against our rubric below, **v0.1 scores 58 / 100**—a functional technical proof-of-concept, *not* yet a game people genuinely ache to play.

We therefore explored **six substantially different gameplay concepts** from clean first principles.

---

## 2. Transparent Evaluation Rubric (100 Points Aligned to Priority Order)

Every concept is evaluated across all **12 required criteria**, grouped and weighted strictly according to our project priority stack (**1. Fun → 2. Intuitiveness → 3. Visual craftsmanship → 4. Replayability → 5. Accessibility → 6. Technical innovation**):

| Priority Rank | Rubric Dimension (Mapping the 12 Criteria) | Max Points | What Earns Full Marks |
|---|---|---:|---|
| **1. Fun** | **Core Fun Loop & Skill Ceiling** *(Criteria: Core fun loop, Skill ceiling)* | **25** | Viscerally satisfying second-to-second touch feel ("juice") + rich emergent mastery over hours. |
| **2. Intuitiveness** | **Immediate Appeal & Wordless Clarity** *(Criteria: Immediate appeal, Ease of understanding, iPhone ergonomics)* | **22** | 5-second first-touch comprehension without text; effortless one-handed portrait thumb flow. |
| **3. Visual Craftsmanship** | **Visual Storytelling & World Presence** *(Criteria: Visual storytelling, iPad adaptability)* | **18** | Frameable coastal diorama beauty; zero generic dashboard cards; scales gorgeously from iPhone to iPad. |
| **4. Replayability** | **Emergent Variety & Voluntary Return** *(Criteria: Replayability)* | **14** | Dynamic traffic/weather interactions, 3-star mastery, collection, and daily seeded runs. |
| **5. Accessibility** | **Cross-Age & Inclusive Play** *(Criteria: Age suitability [5 to 75+], Motor/Visual/Audio accessibility)* | **12** | Equally magical for a non-reading 5-year-old and a veteran strategist without patronizing sliders. |
| **6. Technical Innovation** | **Maritime Soul, AR & Offline Feasibility** *(Criteria: AR potential, Offline architecture, Development feasibility)* | **9** | Authentic AIS/pelorus physics turned into play; zero-fatigue AR; 100% offline deterministic Swift build. |
| **TOTAL** | | **100** | |

---

## 3. Deep Exploration of Six Gameplay Concepts

---

### Concept 1 — *Wake & Whistle* (Pure Tactile Ribbon & Tugboat Conductor)
* **High-Concept Pitch:** *Flight Control* meets *Mini Motorways* on living, physics-driven water. Touch any vessel and paint curving seafoam wake ribbons to shape-matched piers (`○`, `△`, `□`), double-tap to blow yield horns, and sling physical tugboat towlines onto drifting boats in rough weather.
* **How AIS / Weather / Rescue Become Play:** Heavy container ships have wide realistic turning radii; crosswinds push high-freeboard ships sideways unless docked with tug assistance; disabled boats drift toward reefs until a tugboat latches on.
* **12-Criteria Evaluation:**
  * *Immediate appeal:* Instant—moving ships + glowing docks beg to be connected.
  * *Ease of understanding:* Under 5 seconds for anyone from age 5 to 80.
  * *Core fun loop:* Drawing fluid curves around islands, timing berth departures, slinging tugboats.
  * *Skill ceiling:* High traffic choreography, momentum planning, multi-tug rescues.
  * *Replayability:* Very high (endless harbor shifts + daily tides).
  * *Age suitability:* High if calm coves disable crash game-overs for kids.
  * *Visual storytelling:* Bright, readable coastal coves with expressive wakes.
  * *iPhone ergonomics:* Ideal one-thumb drag in portrait.
  * *iPad adaptability:* Expansive multi-island archipelagos; two-player family co-op drawing!
  * *AR potential:* Strong tabletop overview.
  * *Offline architecture & Feasibility:* 100% deterministic 2.5D/3D splines; fast to polish.
* **Weakness:** By itself, it misses the **signature maritime sensor mystery** (fog, compass bearings, AIS vs. radar ghosts) that gives *Pelorus* its unique identity beyond a gorgeous *Harbor Master* spiritual successor.
* **Rubric Score:** Fun `22/25` + Intuitiveness `21/22` + Visuals `15/18` + Replayability `12/14` + Accessibility `11/12` + Innovation `6/9` = **87 / 100**.

---

### Concept 2 — *The Brass Pelorus* (First-Person Watchtower Sighting & Fog Mystery)
* **High-Concept Pitch:** *The Room* meets *Firewatch* inside an island lighthouse watchtower. You stand in a 360° glass lantern room rotating an ornate brass pelorus ring and binoculars to sight incoming ships through fog, decode Morse/AIS signal flashes, cross-triangulate distress flares, and flash lighthouse warnings away from shoals.
* **How AIS / Weather / Rescue Become Play:** Dense fog hides ships visually; rotating the brass pelorus aligns directional radio bearings (`!AIVDM`) with radar echoes to expose cliff-bounced ghost ships and pinpoint sinking lifeboats.
* **12-Criteria Evaluation:**
  * *Immediate appeal:* Intriguing tactile brass instrument aesthetic.
  * *Ease of understanding:* Moderate—triangulating bearings from a 1st-person horizon requires spatial abstraction that confuses 5- to 8-year-olds.
  * *Core fun loop:* Pan horizon -> twist brass sight -> lock bearing -> dispatch AI lifeboat.
  * *Skill ceiling:* Moderate-high deductive puzzle depth.
  * *Replayability:* Moderate—once mystery patterns are learned, action pacing feels indirect (you command ships remotely rather than steering paths).
  * *Age suitability:* Skews 11+ and adults; too abstract for 5-year-olds.
  * *Visual storytelling:* Gorgeous moody brass-and-storm atmosphere.
  * *iPhone ergonomics:* Good 1D horizontal scrub, though 360° panning in portrait shows narrow FOV slices.
  * *iPad adaptability:* Strong panoramic window.
  * *AR potential:* Awkward—360° horizon panning requires spinning in a swivel chair or standing.
  * *Offline architecture & Feasibility:* Very feasible, builds directly on `AisCodec`.
* **Weakness:** Fails the 5-year-old playground test and lacks direct tactile ship-guiding joy.
* **Rubric Score:** Fun `17/25` + Intuitiveness `14/22` + Visuals `16/18` + Replayability `9/14` + Accessibility `7/12` + Innovation `8/9` = **71 / 100**.

---

### Concept 3 — *Tideworks Archipelago* (Cozy Coastal Diorama Builder & Wildlife Sanctuary)
* **High-Concept Pitch:** *Townscaper* meets *Alba: A Wildlife Adventure*. Tap open ocean tiles to pop rocky headlands, wooden piers, red-and-white lighthouses, bell buoys, and kelp sanctuaries into existence. Depending on how you sculpt your harbor, 30 different ships and 12 marine species organically visit, dock, and live in your pocket ocean.
* **How AIS / Weather / Rescue Become Play:** Placing radar beacons and sheltered breakwaters calms stormy chop so fragile sailboats and whale pods can safely visit.
* **12-Criteria Evaluation:**
  * *Immediate appeal:* Magical instant *plop* gratification on first touch.
  * *Ease of understanding:* Effortless—zero rules or fail states.
  * *Core fun loop:* Tap to sculpt coast -> watch new vessel/whale arrive -> scan for Logbook.
  * *Skill ceiling:* Low—pure creative toy without tactical navigation tension.
  * *Replayability:* Moderate for builders, drops after ~45 minutes for teenagers and strategy gamers (*Townscaper*'s classic limitation).
  * *Age suitability:* 10/10 for ages 5–8 and stressed adults; low hook for competitive teens/core gamers.
  * *Visual storytelling:* Extraordinary postcard charm.
  * *iPhone ergonomics:* Effortless one-thumb tapping.
  * *iPad adaptability:* Wonderful shared family canvas.
  * *AR potential:* Exceptional coffee-table diorama toy.
  * *Offline architecture & Feasibility:* Requires procedural mesh adjacency sets (medium-high art tooling scope).
* **Weakness:** Sacrifices the thrilling teenager/adult strategic mastery of guiding ships through emergencies.
* **Rubric Score:** Fun `18/25` + Intuitiveness `21/22` + Visuals `18/18` + Replayability `9/14` + Accessibility `12/12` + Innovation `6/9` = **84 / 100**.

---

### Concept 4 — *Squall Line* (Turn-Based Tactical Swell & Rescue Puzzle)
* **High-Concept Pitch:** *Into the Breach* / *Lara Croft GO* at sea. Time moves only when you move! Each turn ("One Ocean Swell"), you slide your Coast Guard cutter and harbor tugs 1–3 hexes/nodes while wind, currents, and merchant ships advance deterministically by one beat—pushing tankers clear of reefs and catching overboard sailors before turn 8.
* **How AIS / Weather / Rescue Become Play:** Every swell displays exact deterministic drift arrows, CPA collision nodes, and wind gusts so players solve tight chess-like maritime rescues without reflex stress.
* **12-Criteria Evaluation:**
  * *Immediate appeal:* Clean board-game legibility.
  * *Ease of understanding:* Easy to move a piece, takes 2–3 minutes to grasp turn-order current resolution.
  * *Core fun loop:* Read wind arrows -> plan 3 moves ahead -> execute chain rescue.
  * *Skill ceiling:* Very high deterministic puzzle ceiling.
  * *Replayability:* High if procedural daily puzzles exist, though handcrafted puzzle packs take heavy authoring.
  * *Age suitability:* Great for ages 10+ and older adults; stiff and un-ocean-like for 5-year-olds who want boats to *glide* smoothly through water.
  * *Visual storytelling:* Feels like a board game rather than a living, breathing ocean.
  * *iPhone ergonomics:* Very comfortable one-handed untimed play.
  * *iPad adaptability:* Crisp tabletop board.
  * *AR potential:* Nice holographic chess-board feel.
  * *Offline architecture & Feasibility:* Simple state machine, heavy level-design burden.
* **Weakness:** Discretizing the ocean into frozen board-game turns loses the fluid, hypnotic magic of ships carving continuous wakes through water.
* **Rubric Score:** Fun `19/25` + Intuitiveness `16/22` + Visuals `13/18` + Replayability `11/14` + Accessibility `9/12` + Innovation `7/9` = **75 / 100**.

---

### Concept 5 — *Helmsman's Run* (Direct-Touch Pilot Boat Adventure Across an Open Bay)
* **High-Concept Pitch:** *Alto's Odyssey* meets *Sea Hero Quest*. You directly pilot one nimble yellow Harbor Pilot Launch by resting your thumb in the water to carve lively S-turns, leaping across rolling swells, escorting giant freighters through reef channels, tossing towlines, and photographing breaching whales.
* **How AIS / Weather / Rescue Become Play:** Follow pulsing radio compass pings into storm banks to find lost vessels and lead them ("follow-me wake!") back to safe harbor.
* **12-Criteria Evaluation:**
  * *Immediate appeal:* Immediate kinetic joy of steering a lively little boat with water spray.
  * *Ease of understanding:* 3 seconds—drag thumb left/right in water and your boat carves after your finger.
  * *Core fun loop:* Carve waves -> intercept ship/flare -> lead convoy home.
  * *Skill ceiling:* Moderate action-arcade skill; lower macro harbor-management strategy.
  * *Replayability:* Good endless/voyage flow, less strategic variety than orchestrating an entire harbor of 30 vessel types.
  * *Age suitability:* Very strong across ages 5–40; fast storm waves may challenge motor-impaired players unless assisted.
  * *Visual storytelling:* Lush low-angle water spray and towering ship hulls overhead!
  * *iPhone ergonomics:* Sublime one-thumb portrait steering.
  * *iPad adaptability:* Gorgeous wide seas.
  * *AR potential:* Weak—a camera chasing a fast-moving boat overflows a small coffee-table AR boundary constantly.
  * *Offline architecture & Feasibility:* Medium-high 3D camera-follow & endless terrain streaming work.
* **Weakness:** You only ever drive *one* small boat rather than commanding the whole harbor symphony, and chasing camera movement breaks Tabletop AR ergonomics.
* **Rubric Score:** Fun `21/25` + Intuitiveness `20/22` + Visuals `16/18` + Replayability `10/14` + Accessibility `9/12` + Innovation `5/9` = **81 / 100**.

---

### Concept 6 — *Signal & Wake* (Unified Toy-to-Instrument Harbor Diorama) — **RECOMMENDED**
* **High-Concept Pitch:** *Townscaper*'s tactile living water + *Mini Motorways*/*Flight Control*'s effortless wake-drawing + *The Room*'s physical brass sighting lens + *Alba*'s wildlife warmth—**all inside one unified, zero-menu coastal diorama**.
  * **Layer 1 — The Living Toy (Immediate for a 5-Year-Old in 3 Seconds):** The app opens directly onto a sunlit miniature cove—no mode cards, no text panels. Touch the water and turquoise ripples bloom under your finger. Tap the chugging red ferry and it toots a cheerful brass horn; tap a dark fin ripple and a dolphin pod leaps! Drag your finger from any ship's bow to a shape-matched wooden pier (`○`, `△`, `□`) and a sparkling white wake ribbon guides it smoothly into berth while dock cranes wave.
  * **Layer 2 — The Coast Guard Conductor (Emergent Fun for Kids 9–12, Teens, & Commuters):** As voyages progress along the archipelago chart, dynamic weather, tidal current ribbons, vessel inertia (nimble pilot cutters vs. majestic wide-arc container ships), and distress flares emerge naturally. Sling a physical yellow towline from your Coast Guard tugboat onto an engine-dead sailboat before crosswinds push it onto surf rocks, or double-tap a freighter to blow a yield whistle and prevent a CPA collision!
  * **Layer 3 — The Brass Pelorus Lens (Signature Mastery for Strategy Gamers & Maritime Lovers):** Nestled cleanly along the bottom thumb arc sits a tactile **Brass Pelorus Sighting Ring**. When sea fog rolls across a channel—or mysterious twin radar echoes appear near sea cliffs—sweeping your thumb along the brass Pelorus ring projects a golden dielectric radar/AIS sector beam across the mist! Inside the beam, real vessels broadcasting valid `!AIVDM` signatures crystallize into solid hulls you can route, while cliff-bounced multipath radar ghosts shimmer and fracture harmlessly—turning the real 2018 AIS-to-AR engineering insight into a magical, wordless touchscreen mechanic!
  * **Seamless Sanctuary Toggle:** At any moment, flipping the diegetic **Harbor Bell / Peaceful Tide** latch removes all storm timers and turns hull collisions into soft rubber-fender bounces—giving 5-year-olds and stressed adults an endless *Alto*-style Zen Harbor inside the exact same world.

* **12-Criteria Evaluation:**
  * *Immediate appeal:* Opens straight onto living sunlit water with one inviting boat and glowing pier—zero dashboard chrome.
  * *Ease of understanding:* 3 seconds to ripple water/honk horn; 10 seconds to draw first wake; zero text required.
  * *Core fun loop:* Touch & draw wakes -> coordinate berths & tug rescues -> sweep brass Pelorus beam through fog -> collect vessels & marine life in Illustrated Logbook.
  * *Skill ceiling:* Deep systemic interplay of ship displacement inertia, tidal currents, tug towlines, CPA near-miss avoidance, and fog multipath signal sighting.
  * *Replayability:* 20+ handcrafted *Kishōtenketsu* archipelago voyages + endless Peaceful Harbor + calendar-seeded *Daily Tide* runs + 3-star Mariner Ribbons + 30-vessel / 12-wildlife Field Guide.
  * *Age suitability:* Built specifically so a 5-year-old plays Layer 1 joyfully with zero fail screens, while a teenager or adult masters Layers 2 & 3 in the very same game.
  * *Visual storytelling:* Frameable miniature diorama with dynamic dawn-to-bioluminescent-night lighting and zero floating card clutter.
  * *iPhone ergonomics:* Designed around the portrait one-thumb comfort arc (ships drift down into reach; Pelorus bezel rests directly beneath thumb).
  * *iPad adaptability:* Panoramic archipelago view; effortless parent-child shared screen co-play (one sweeps Pelorus fog beam & spots whales, one draws wakes!).
  * *AR potential:* Fixed-bounds coastal diorama anchors onto a `0.45m` coffee table in Seated Tabletop AR with zero walking or arm fatigue.
  * *Offline architecture & Feasibility:* Builds directly atop our existing tested [`PelorusCore`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusCore) (`AisCodec`, `VesselCatalog`, `MarineWildlife`, `DeterministicRNG`, `ProfileStore`) while replacing v0.1's menu/card UI with direct spline wake-drawing and the diegetic Pelorus beam!
* **Rubric Score:** Fun `24/25` + Intuitiveness `21/22` + Visuals `18/18` + Replayability `13/14` + Accessibility `11/12` + Innovation `9/9` *(capped total)* -> Let's sum exact sub-scores below:
  * Fun: `24 / 25`
  * Intuitiveness: `21 / 22`
  * Visual Craftsmanship: `17 / 18`
  * Replayability: `13 / 14`
  * Accessibility: `11 / 12`
  * Technical Innovation: `9 / 9` *(Note: 24+21+17+13+11+9 = **95 / 100**!)*

---

## 4. Master Concept Scoring Matrix

| Concept | 1. Fun (`/25`) | 2. Intuitiveness (`/22`) | 3. Visuals (`/18`) | 4. Replayability (`/14`) | 5. Accessibility (`/12`) | 6. Innovation (`/9`) | **Total (`/100`)** | Verdict |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| *Baseline: Current `pelorus-ios` v0.1 Prototype* | *13* | *11* | *10* | *9* | *8* | *7* | ***58 / 100*** | *Retain `PelorusCore`; replace UI & interaction layer* |
| **Concept 1:** *Wake & Whistle* (Pure Path Conductor) | 22 | 21 | 15 | 12 | 11 | 6 | **87 / 100** | Core wake & tug mechanics folded into Concept 6 |
| **Concept 2:** *The Brass Pelorus* (1st-Person Watchtower) | 17 | 14 | 16 | 9 | 7 | 8 | **71 / 100** | Pelorus fog-sighting lens folded into Concept 6 |
| **Concept 3:** *Tideworks Archipelago* (Diorama Toy) | 18 | 21 | 18 | 9 | 12 | 6 | **84 / 100** | Tactile water toy & wildlife charm folded into Concept 6 |
| **Concept 4:** *Squall Line* (Turn-Based Hex Puzzle) | 19 | 16 | 13 | 11 | 9 | 7 | **75 / 100** | Rejected (loses fluid continuous water feel) |
| **Concept 5:** *Helmsman's Run* (Single Pilot Boat Arcade) | 21 | 20 | 16 | 10 | 9 | 5 | **81 / 100** | Rejected (breaks Tabletop AR & 30-ship orchestra) |
| **Concept 6:** ***Signal & Wake*** *(Unified Harbor Diorama)* | **24** | **21** | **17** | **13** | **11** | **9** | **95 / 100** | **RECOMMENDED FOR PRODUCTION** |

---

## 5. Recommendation Summary

We recommend **Concept 6 — *Pelorus: Signal & Wake***. Instead of fragmenting the game into four mini-modes behind glass dashboard cards, *Signal & Wake* delivers **one cohesive, tactile coastal world** where:
1. Your finger **paints wakes directly on reactive water** and **slings tugboat towlines** (solving v0.1's worst interaction flaw).
2. A **thumb-spun Brass Pelorus Sighting Ring** sweeps a golden radar/AIS beam through fog banks to separate real `!AIVDM` ships from cliff-reflected multipath ghosts (honoring the project's true maritime engineering soul in a wordless physical toy).
3. Every ship, buoy, lighthouse, and marine animal responds joyfully to direct taps, making Peaceful Tide an enchanting playground for a 5-year-old while Storm & Fog Voyages challenge veteran strategists.
