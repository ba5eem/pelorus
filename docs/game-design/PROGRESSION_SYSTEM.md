# Phase 0 Systems Design — Emergent Progression & Cross-Age Depth

**Project:** Pelorus by Cyclebyte  
**Document:** `PROGRESSION_SYSTEM.md`  
**Status:** Phase 0 Complete (Pre-Production Gate)

---

## 1. Design Philosophy: One Ocean, Emergent Complexity (Not Patronizing Sliders)

A crude "Easy / Medium / Hard" popup at first launch insults older children, intimidates casual adults, and baffles non-reading 5-year-olds. Following Nintendo's *Super Mario* star design and *Alto's Odyssey*'s dual Zen/Goal architecture, *Pelorus* scales across ages and skill levels through **three organic mechanisms**:

1. **Layered Optional Mastery Inside Every Voyage (1-Star Clear vs. 3-Star Master Mariner)**
2. **The Diegetic *Peaceful Tide* Harbor Bell (Zero-Fail Toy Sanctuary Anytime)**
3. **Curiosity-Driven World & Logbook Restoration (Intrinsic Unlocks Without Currency)**

---

## 2. How Each Age & Skill Cohort Experiences Progression

| Cohort | Natural Path Through *Pelorus* | Why It Never Feels Boring or Punishing |
|---|---|---|
| **Ages 5–8 (Young Explorers)** | Play *Gull's Roost Sound* or ring the **Peaceful Tide Bell** on any unlocked cove. Draw simple wakes, watch boats bounce off soft rubber fenders if paths cross, tap whales/seals, and press horn buttons in the Illustrated Logbook. | **1-Star Voyage Clear** only requires guiding the target ships home—no timers, no rock-sink game-overs in Peaceful Tide, and **any cove can be skipped/opened in Peaceful Tide** so a child is never locked out of seeing penguins, icebreakers, or bioluminescent night water! |
| **Ages 9–12 (Adventurers & Collectors)** | Progress north through all 5 Archipelago Biomes (25 Voyages), hunting all **30 Vessels** and **12 Marine Species** by triggering weather- and rescue-specific sightings. | Every 2–3 voyages introduces a new physical toy (Brass Pelorus fog beam, Coast Guard tug towline, oil-skimmer boom, night lighthouse). |
| **Teenagers & Commuters** | Push for fast, stylish multi-ship choreography, use the `2×` Tide Flow fast-forward button once wakes are cleanly queued, and compete on daily seeded **Daily Tide** runs (`3-minute` high-efficiency scoring). | Zero waiting; deterministic seed codes (`TIDE-1208`) let friends compare exact scores fairly offline. |
| **Experienced Gamers & Adults** | Chase all **75 Master Mariner Stars** (`25 Voyages × 3 Stars`) + **Golden Pelorus Ribbons** requiring zero CPA near-miss bells, tug-assisted heavy tanker turns, and blind-fog multipath triage without using the 5-second rewind. | High systemic skill ceiling built on real vessel inertia, crosswind drift, tidal currents, and CPA geometry. |

---

## 3. The 3-Star Mariner Ribbon Structure (Per Voyage)

Every 3-minute Archipelago Voyage awards up to three brass Mariner Stars cleanly and transparently (shown via simple universal icons, no fine-print math required):

* **★ Star 1 — Safe Harbor (Completion):** Guide the voyage's incoming vessels safely to their matching berths. *(Achievable by casual players and children; unlocks the next cove along the coast.)*
* **★★ Star 2 — Shipshape Seamanship (Zero Collisions / Rescues Saved):** Complete the voyage with zero hull bumps and every distress flare / wildlife slick rescued.
* **★★★ Star 3 — Master Mariner (Zero Near-Misses & Unassisted Flow):** Complete the voyage with **zero CPA collision-warning bells** and **zero 5-second rewinds** within par tide time.

---

## 4. Intrinsic Collection & Living Archipelago Progression (Zero Coins, Zero Grind)

Instead of meaningless XP bars or virtual gold coins:

### 4.1 Living Archipelago Restoration
* Completing voyages in each of the 5 regions physically **lights that region's historic coastal lighthouse** and restores marine habitats on the continuous archipelago map.
* Restored coves visibly teem with more life—kelp beds sway, sea otters float near piers, and rare heritage ships (*Tall Ship Barkentine*, *Oceanographic Submersible Tender*) add your harbor to their sailing routes!

### 4.2 The Captain's Illustrated Harbor Logbook (`30 Vessels + 12 Marine Species`)
* Every vessel class you successfully berth or rescue—and every marine animal you spot and tap—stamps a hand-styled blueprint/sketch entry into your tactile canvas **Logbook**:
  * **Interactive Toy Inside the Book:** Tap any discovered ship's brass pull-cord in the Logbook to blow its authentic horn/bell (`deep container foghorn`, `crisp twin tug whistle`, `schooner ship's bell`)—a massive hit with 5- to 10-year-olds!
  * **Real Maritime & Marine Science Notes:** Concise, engaging curiosity cards explaining *why* bulbous bows cut wave drag, *how* `!AIVDM` radio transponders prevent collisions in fog, or *how* humpback whales navigate coastal trenches.

### 4.3 Unlockable Wake Aesthetics & Brass Instrument Finishes (100% Earned In-Game)
* Lighting regional lighthouses and completing Logbook sets unlocks optional, tasteful visual flourishes—such as **Bioluminescent Plankton Wakes**, **Nautical Chart Ink Wakes**, or **burnished Copper / Naval Chrome Pelorus Bezels**—rewarding mastery purely through craftsmanship.

---

## 5. Offline *Daily Tide* & Endless Harbor Shift

* **Daily Tide (`~3 Minutes`):** Uses the device calendar date (`YYYYMMDD`) hashed through [`DeterministicRNG.swift`](file:///home/antigravity/pelorus-ios/Packages/PelorusKit/Sources/PelorusCore/DeterministicRNG.swift) to curate a daily biome, weather front, fog density, and 12-ship arrival schedule. Stores personal best stars & efficiency history locally on device—no servers, no accounts, no FOMO streak resets if you skip a week.
* **Endless Harbor Shift:** For players who love *Mini Metro* / *Flight Control* endurance flow, each of the 5 biomes offers an Endless Shift where tides transition seamlessly from dawn → golden hour → fog → bioluminescent night while tracking your longest continuous safe-berthing streak.
