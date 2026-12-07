# Phase 0 UX Architecture — Complete Player Journey & Onboarding Wireframes

**Project:** Pelorus by Cyclebyte  
**Document:** `PLAYER_JOURNEY.md`  
**Status:** Phase 0 Complete (Pre-Production Gate)

---

## 1. Onboarding Targets (Studio Design Hypotheses to Validate in Playtesting)

* **Within 5 seconds:** Player understands *where* to touch without reading a single word.
* **Within 15 seconds:** Player performs their first meaningful, delightful maritime action (rippling water / honking a ship's horn / grabbing a bow wake).
* **Within 30 seconds:** Player achieves their **first successful docking** with audio-haptic celebration.
* **Within 60 seconds:** Player understands the core harbor loop (matching vessel emblems to piers, carving wakes around islands, poking wildlife).
* **Within 5 minutes:** Player experiences their first *Kishōtenketsu* twist (tugboat rescue or sweeping the Brass Pelorus through a fog wisp) and actively wants to play "one more voyage."

---

## 2. Second-by-Second & Month-by-Month Journey Map

| Milestone | What the Player SEES | What the Player DOES | What the Player LEARNS | What the Player FEELS |
|---|---|---|---|---|
| **First Launch (`0.0s – 1.5s`)** | No splash-screen spinner or modal menu. A sunlit turquoise cove (*Gull's Roost Cove*) opens immediately. Clean *PELORUS* wordmark floats subtly over the upper sky and dissolves gently on first touch. | Eyes lock onto the single chugging coral-red ferry (`○`) gliding down into the center of the cove and the gently pulsing coral pier (`○`) below right. | "This isn't a cluttered app—I'm already inside a living miniature ocean." | Wonder, calm curiosity (*"Wow, look at the water"*). |
| **First 5 Seconds (`1.5s – 5s`)** | A soft concentric seafoam ring breathes once around the red ferry's bow, with a subtle water shimmer curving toward the `○` pier's pulsing mooring ring. Zero text boxes. | Touches the water or taps/touches the red ferry. | Water ripples under the finger; the ferry bobs buoyantly and gives a friendly brass *toot!* | Tactile delight and immediate psychological safety. |
| **First 15 Seconds (`5s – 15s`)** | Touching the ferry illuminates a creamy white wake-preview ribbon attached to the player's fingertip. As the finger nears the `○` pier, the pier's circular flag pops up cheerfully. | Drags thumb from the ferry across the open cove water onto the `○` pier. | "My finger paints paths directly on the sea, and matching shapes want to connect!" | Effortless agency (*Autonomy*). |
| **First 30 Seconds (`15s – 30s`)** | The ferry carves smoothly along the player's drawn wake, slides snugly alongside the wooden pier, mooring lines snap taut with a warm *clink-thump* haptic, crates hop ashore (`pop-pop-pop!`), and a dolphin breaches nearby! | Releases finger, watches the docking animation, and instinctively taps the splashing dolphin. | Docking ships completes deliveries; tapping marine life stamps an illustrated sketch into the corner Logbook! | Instant *Competence* + playful surprise. |
| **First 1 Minute (`30s – 60s`)** | Two ships now enter from staggered upper bearings—a coral ferry (`○`) and a golden cargo coaster (`△`)—with a small rocky islet between them ringed in white surf foam. | Draws two non-intersecting curving wakes around opposite sides of the surf islet to Pier `○` and Pier `△`. | Curves steer around white-foam rocks, and two ships can glide in harmony simultaneously. | Beginning of *Flow* ("I'm conducting the harbor!"). |
| **First Successful Mission (`~1m 45s`)** | As the 4th vessel docks, the lighthouse flashes a celebratory warm golden sweep, 3 brass Mariner Stars chime softly at the top of the cove, and the Archipelago Chart scrolls smoothly 1 cove northward—no hard cut to a menu! | Taps the next sunlit island cove marker (or stays to poke gulls and boats). | Voyages are brisk, rewarding 2- to 3-minute chapters linked along a continuous living coastline. | Pride and momentum. |
| **First Near-Miss / Failure (`~3m 30s`)** | Two hulls converge too closely (`CPA < safe radius`). An amber tether hums between their bows with two gentle harbor-bell haptic taps. *(In Peaceful Tide: hulls simply bounce off rubber fenders with a friendly *boing*. In Standard Voyage: ships auto-stop at idle after a fender bump, losing the 3rd "Flawless Seamanship" star—or if grounded on sharp storm rocks without tug rescue, a 1-tap **"Rewind 5 Seconds"** brass pocket-watch button appears!)* | Double-taps one vessel to blow a half-ahead yield horn—or taps **"Rewind 5 Seconds"** after a rock grounding instead of losing the whole 3-minute voyage! | Mistakes are fair, readable 4 seconds in advance, and recoverable via seamanship or 5-second rewind (inspired by *Good Sudoku* / *Forza* rewind, eliminating *Flight Control*'s rage-quit flaw!). | Relief, fairness, determination to nail all 3 stars. |
| **First 5 Minutes** | Voyage 3 (*Mist Over Heron Point*): A silver fog bank drifts across the outer channel; a muffled foghorn sounds inside it. At the bottom thumb arc, the **Brass Pelorus Ring** gleams gently. | Sweeps thumb across the Brass Pelorus Ring (`5°` brass detent haptics!). A golden radar/AIS beam parts the mist, revealing a real freighter on the left and a shimmering cliff-echo ghost on the right! | "Spinning the brass Pelorus lets me see real ships through fog and ignore radar ghosts!" | Genuine *"Aha!"* magic—discovering the signature mechanic wordlessly. |
| **First 30 Minutes** | Unlocks Chapter 2 (*Squall & Tow*), commands the nimble Coast Guard Tugboat to sling yellow towlines onto disabled sailboats, discovers 9 vessel classes and 4 marine animals in the Illustrated Logbook, and tests Seated Tabletop AR on the living-room table. | Alternates between focused 3-star rescues, listening to ship horns in the Logbook, and showing Tabletop AR to a family member. | Different hulls have distinct momentum; tugs rescue drifting craft; AR turns the table into a miniature harbor tray. | Deep immersion and desire to share ("Look at this on the coffee table!"). |
| **First 1 Hour** | Night falls gently in Chapter 3 (*Bioluminescent Sound*): drawn wakes glow electric-teal in dark water while lighthouse beams sweep rain squalls. | Masters multi-ship holding loops, yield-horn timing, and simultaneous tug + Pelorus fog routing. | High-level harbor conducting blends foresight, rhythm, and calm spatial triage. | Full Csikszentmihalyi *Flow*. |
| **Next Day (Day 2)** | Opens app on morning commute (offline on subway). The cove greets them instantly in current local time-of-day light; a small brass compass badge highlights **Today's Daily Tide** (`Seed #2026-12-08`). | Plays the 3-minute *Daily Tide* one-handed with one thumb, earning 3 stars, then closes phone as train arrives—state saved atomically. | Every day brings a fresh, fair harbor challenge playable in 180 seconds offline with zero ads or login nags. | Respect for their time; effortless daily ritual. |
| **One Week Later** | 18/30 vessels and 8/12 marine species sketched in the Logbook; Chapters 1–4 cleared; chasing elusive 3-star Master Mariner ribbons on Storm Chapters and sharing iPad Peaceful Harbor with a younger niece/child. | Hunts rare visiting vessels (Research Submersible, Tall Ship *Barkentine*, Polar Icebreaker) that appear in specific weather conditions. | Weather and clean-harbor rescues attract rare vessels and marine megafauna organically. | Warm ownership over their flourishing archipelago. |
| **One Month Later** | Archipelago lighthouses all restored and shining; 30/30 Logbook nearly complete; enjoys *Peaceful Harbor* twilight mode to unwind before sleep and *Daily Tide* for brisk tactical mastery. | Voluntarily returns 3–4 times a week for calm ocean atmosphere or high-skill storm choreography. | *Pelorus* is an enduring, trustworthy pocket sanctuary—never asking for money, data, or attention tricks. | Lasting affection for Pelorus & Cyclebyte. |

---

## 3. Low-Fidelity Screen Wireframes & Wordless FTUE Flow

### 3.1 Screen 1 — Cold Launch (`0s – 15s`, Zero Menu Chrome)
```
+-------------------------------------------+
|              P E L O R U S                |  <- Dissolves softly on first touch
|               by Cyclebyte                |
|                                           |
|        ~~~                    ~~~         |
|                 .---.                     |
|                |  ○  |  <- Coral Ferry    |
|                '-----'     gliding down   |
|                   :        with gentle    |
|                   :        bow ripple     |
|                    '.                     |
|                      '.   (subtle water   |
|            ~~~         '.  shimmer cue)   |
|                          v                |
|                       .======.            |
|      [Kelp Buoy]      || ○  || <- Glowing |
|          ( )          '======'    Pier    |
|                                           |
|  [📖]                              [🕊️/⏸] |  <- Minimal corner Logbook & Calm/Pause
+-------------------------------------------+
```

### 3.2 Screen 2 — Active Harbor Voyage (`5m+`, With Brass Pelorus Ring Unlocked)
```
+-------------------------------------------+
|   ▽(○ 8s)                     ▽(△ 14s)    |  <- Horizon Next-Ship Bearing Pips
|~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~|
|    ( ( (  SILVER SEA FOG BANK  ) ) )      |
|       \      [Real △]     [Ghost ≈] /     |  <- Golden Pelorus sector pierces fog!
|        \             \             /      |
|         \   [Surf     \           /       |
|          \  Islet]     '._       /        |
|  [Tug ✚]  \               '-.   /         |
|    \       \                 v /          |
|     '===> [Drifting ⛵]    .======.       |  <- Braided yellow towline latched!
|                            || △  ||       |
|   .======.                 '======'       |
|   || ○  ||                                |
|   '======'       .-------.                |
|             _.-'  035° ▲  '-._            |
|  [📖 14]  .'  | | | | | | | | '.  [⏸/AR]  |  <- Thumb-Spun Brass Pelorus Bezel
+-------------------------------------------+
```

### 3.3 Wordless *Kishōtenketsu* Onboarding State Machine
```mermaid
stateDiagram-v2
    [*] --> Ki_SafeTouch: Cold Launch (<1.5s)
    Ki_SafeTouch --> Sho_TwoShips: First Ferry Docked (<30s)
    Sho_TwoShips --> DolphinStamp: Player Taps Breaching Dolphin
    DolphinStamp --> Sho_TwoShips: Logbook Stamp Saved
    Sho_TwoShips --> Ten_FogPelorus: Voyage 3 Fog Rolls In
    Ten_FogPelorus --> Ketsu_TugAndFog: Pelorus Beam Reveals Ship vs Ghost
    Ketsu_TugAndFog --> ArchipelagoFreeChoice: Chapter 1 Lighthouse Lit (5m)
```

---

## 4. Friction & Abandonment Risk Audit (And Built-In Mitigations)

| Potential Abandonment Trigger | Root Cause in Competitor Games | Built-In *Pelorus* Mitigation |
|---|---|---|
| **"My finger missed the moving ship when trying to draw a path."** | Hitboxes tight to narrow 3D boat meshes (*Mini Metro* / *Flight Control* edge complaint). | **56×56pt dynamic touch grab-halo** + smart nearest-hull intent resolution when no water toy lies closer. |
| **"I accidentally drew a wake over a rock because my thumb blocked my view."** | Finger occlusion directly under capacitive touch point. | **+22pt forward wake-tip visual lead** + soft elastic spline repulsion around static island colliders unless deliberately dragged onto land, plus crisp red-foam tick warning! |
| **"One tiny bump ruined my 4-minute run and made my 6-year-old cry."** | Binary instant permadeath (*Flight Control*, *Harbor Master*). | **Peaceful Tide** uses soft rubber-fender bounces (`zero` fail state); **Standard Voyages** offer instant **5-Second Pocket-Watch Rewind** on rock groundings rather than forced full restarts! |
| **"Two ships spawned right on top of each other at the screen edge."** | Pure unguarded RNG edge spawning (*Harbor Master* IGN review complaint). | **Deterministic bearing-clearance scheduler** in `HarborSimulation` + **Horizon Bearing Forecast Pips** (`8s` early warning, inspired by *Threes!* next-tile preview). |
| **"I got a phone call mid-storm and lost my progress."** | Volatile in-memory scene state. | **`<50ms` atomic JSON snapshot** on `scenePhase` transition, resuming into a calm paused tilt-shift harbor. |
