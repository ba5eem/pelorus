# Phase 0 Research — Player Psychology & Intrinsic Motivation

**Project:** Pelorus by Cyclebyte  
**Document:** `PLAYER_PSYCHOLOGY.md`  
**Status:** Phase 0 Complete (Pre-Production Gate)

---

## 1. Foundational Psychological Frameworks

Because Cyclebyte forbids every extractive mobile retention crutch—**no ads, no daily login streaks that punish absence, no loot boxes, no energy timers, no paid currencies, no push-notification nagging**—*Pelorus* must earn player engagement 100% through **intrinsic human motivation**. Three peer-reviewed psychological models govern how we design that engagement:

### 1.1 Self-Determination Theory in Games (Ryan, Rigby, & Przybylski, 2006 / 2010)
Empirical studies of video game enjoyment (*Motivation and Emotion*, 2006; *Review of General Psychology*, 2010) demonstrate that sustained voluntary play and post-play well-being are driven by three innate psychological needs:

1. **Autonomy (Volitional Choice & Expressive Agency):**
   * *Definition:* Feeling that actions originate from one's own curiosity and creative intent rather than forced chore checklists.
   * *Application in Pelorus:* Every harbor channel can be solved multiple ways—carve a wide scenic outer-reef wake for a container ship, hold a nimble ferry in a sheltered cove loop, dispatch a tugboat to speed-turn a barge, or switch into Peaceful Harbor free-play at any moment to simply watch dolphins and honk ship horns.
2. **Competence (Clear Causality & Earned Mastery):**
   * *Definition:* Experiencing clear, immediate feedback that your growing skill produces graceful mastery over an understandable system.
   * *Application in Pelorus:* Every vessel's turning radius, stopping distance, and wake width visually reflect its displacement. When a player threads three ships cleanly into matching piers during a rain squall with zero near-miss warnings, they *feel* like a master harbor conductor.
3. **Relatedness (Warmth, Living Presence, & Shared Family Play):**
   * *Definition:* Feeling connected to responsive living beings inside the world and to family/friends sharing the screen—even in an offline single-player game!
   * *Application in Pelorus:* Vessels aren't cold radar triangles; little deck lights glow at dusk, tugboats toot grateful double-whistles when assisting a freighter, lighthouse keepers flash welcoming beams, rescued sailboat crews wave signal flares, and a parent + 6-year-old can co-play on iPad (one spotting whales and sweeping the lighthouse beam while the other draws ship wakes).

---

### 1.2 Csikszentmihalyi's Flow Channel & The iMOT Cognitive Ceiling
Mihaly Csikszentmihalyi's **Flow Theory** establishes that deep absorption occurs in the narrow channel where **perceived challenge matches perceived skill**—flanked by *Anxiety/Overwhelm* above and *Boredom* below.

In real-time spatial routing games, where does *Flow* break into *Overwhelm*? We do not need to guess:
* **Verified Empirical Benchmark (`PMC3911935`, 2014 — *Interactive Multiple Object Tracking*):** Cognitive scientists adapted *Flight Control* into a controlled laboratory experiment to measure human simultaneous tracking and collision-avoidance capacity. While passive visual attention tracks ~4 objects, active interactive trajectory management peaks around **6.6 to 8.4 simultaneous moving objects** (dropping sharply as object speed increases or trajectories cross).
* **Hard Engineering Constraint for Pelorus:**
  * **Ages 5–8 / Calm Cove Tier:** 1 to 3 active vessels moving at gentle speeds (`SOG` scaled comfortably).
  * **Core Commuter / Standard Voyages:** 3 to 6 active simultaneous vessels—right inside the sweet spot of tactical foresight without frantic finger-mashing.
  * **Veteran Storm / Harbor Rush Peaks:** Hard-capped at **7 to 8 simultaneous active vessels**, creating depth through **environmental physics** (fog banks requiring the Pelorus lens, tidal current ribbons, heavy-ship inertia, towing disabled vessels) rather than dumping 20 unreadable boats onto a 6-inch display.

```mermaid
flowchart LR
    A["1-2 Ships: Toy Discovery (Ages 5-8 / Zen)"] --> B["3-5 Ships: Tactile Flow Sweet Spot"]
    B --> C["6-8 Ships + Fog/Tide: High Mastery Peak"]
    C -. "Hard Cap at 8 Active Vessels (iMOT Limit)" .-> D["9+ Unmanaged Ships: Cognitive Panic (PREVENTED)"]
```

---

### 1.3 Curiosity Loops, Information Gaps, & *Kishōtenketsu* Surprise
Behavioral economist George Loewenstein's **Information-Gap Theory of Curiosity** shows that curiosity peaks when a player perceives a *specific, tractable mystery* right before their eyes:
* *What is making that deep foghorn pulse inside the eastern mist bank?* -> Rotate the brass Pelorus sighting ring over the fog bank -> **Aha!** One blip has a crisp AIS hull signature (a stranded fishing trawler!), while the second blip shimmers and splits (a cliff-bounced radar ghost!).
* *What is that dark fin shadow circling near the kelp buoy?* -> Tap the water ripple -> A humpback whale breaches in golden spray and stamps an illustrated sketch into your Harbor Logbook!

---

## 2. Age-Cohort Psychological Profiles (Designing for Ages 5 to 75+)

A game that claims to be "for everyone" usually pleases no one unless it is explicitly architected around **Bushnell's Law** (*"Easy to learn, difficult to master"*) and age-specific cognitive/motor realities:

| Cohort | Cognitive & Motor Profile | What Delights Them | What Causes Frustration / Quit | How Pelorus Serves Them Naturally |
|---|---|---|---|---|
| **Young Children (Ages 5–8)** | Pre-literate or emergent readers; developing fine motor precision; high imaginative animism; sensitive to harsh failure buzzers. | Cause-and-effect magic ("I tapped the red tugboat and it tooted smoke!"); animals; bright distinct shapes; helping stuck boats. | Text tutorials; sudden `GAME OVER` buzzers; tiny `<36pt` buttons; timed countdown pressure. | **Zero required reading.** Every object reacts to touch with playful sound/motion. In *Sunlit Cove / Peaceful Tide*, colliding boats simply bump softly with a rubber-fender *boing* and wait for a new wake line—never a failure screen! |
| **Older Kids (Ages 9–12)** | Rapid pattern learners; love secret hunting, completionism (collecting 30/30 ships), and testing physics boundaries ("What happens if I draw a figure-eight wake in a whirlpool?"). | Unlocking rare ships (icebreakers, hovercraft, research submersibles), spotting elusive sea creatures, earning 3 gold stars. | Slow unskippable hand-holding; repetitive levels without new gadgets/twists. | Wordless *Kishōtenketsu* chapters introduce a new maritime toy every 2–3 voyages (tugboat towline, lighthouse beam, fog Pelorus, storm oil boom) + rich 30-vessel & wildlife Field Guide. |
| **Teenagers (Ages 13–17)** | High reflex speed; strong social/competitive drive ("Beat my 3-minute Storm Harbor score"); zero tolerance for cringe or patronizing UI. | Crisp 60/120fps responsiveness, skill expression, chaining multi-dock combos, seeded *Daily Tide* high-score runs they can compare offline with friends. | Sluggish animations, unskippable dialogs, fake mobile F2P manipulation. | Snappy wake drawing, fast-forward tide control (`2x` flow button when all wakes are queued cleanly!), combo harbor-efficiency multipliers, and deterministic shareable Daily Tide seeds. |
| **Casual Adults (Ages 18–55)** | Often playing one-handed on transit, waiting in line (90s–3m), or decompressing on the sofa at night (15–30m). Seek "productive calm." | Visual beauty (*Alto* / *Monument Valley* serenity), satisfying order out of chaos, tactile haptics, instant pause/resume without losing state. | Stressful timers during evening wind-down; losing a 10-minute run to an incoming phone call or text message. | **3-minute bite-sized voyages** + endless **Peaceful Harbor** zen mode + `<50ms` atomic autosave on every interruption. |
| **Experienced Strategy Gamers** | Crave systemic depth, deterministic fairness, risk/reward trade-offs, and high skill ceilings. | Mastering real vessel inertia (tanker stopping distance vs. pilot cutter), tidal drift vectors, CPA collision geometry, and radar multipath signal puzzles. | Hidden RNG cheap shots; shallow mechanics where optimal play is trivial. | Full **Master Mariner** mastery stars: zero near-miss alerts, fuel-optimal smooth wake curvature, simultaneous multi-tug rescues in Beaufort-8 squalls, and blind-fog Pelorus navigation. |
| **Older Adults (Ages 60+)** | Strong appreciation for nautical heritage, craftsmanship, and spatial puzzles (*Sea Hero Quest* data shows medium-paced wayfinding engages spatial memory deeply); may prefer larger contrast and unhurried tempo. | Brass & chart aesthetics, authentic maritime vessels and horn signals, thoughtful routing at a civilized pace. | Tiny low-contrast HUD text, frantic twitch-reflex speed spikes, mandatory standing AR. | High-contrast nautical silhouettes, optional **Calm Tide (0.65× speed)** with zero content penalties, Dynamic Type in the Logbook, and comfortable seated tabletop view. |

---

## 3. Emotional Attachment Without Artificial Mascots

Why did players fall in love with *Cut the Rope*'s Om Nom, *Threes!*'s numbered tiles, and *Alba*'s Mediterranean wildlife? Because **responsive micro-behaviors trigger human empathy**.

In *Pelorus*, we build emotional attachment directly into the vessels and harbor without needing cartoon talking faces on ships:
* **Expressive Vessel Body Language:**
  * A small fishing boat caught in rough swell rolls noticeably and blinks an amber distress lantern with a rhythmic SOS pulse (`··· --- ···`).
  * When your Coast Guard tugboat latches a towline onto it, the fishing boat's lantern shifts to warm steady cabin light and both vessels sound a harmonized two-note relief whistle.
  * When a massive container ship slides smoothly into its berth along your drawn wake, dock cranes swivel affectionately to greet it and tiny mooring lines snap taut with a crisp wooden-pier haptic thud.
* **Living Harbor Continuity:**
  * As you complete voyages across an archipelago, your home harbor visibly flourishes—restored lighthouses shine at dusk, cleaned coves attract sea otters and dolphins, and vessels you've discovered occasionally cruise past the horizon of your peaceful harbor.

---

## 4. Ethical Voluntary Return: Why Players Come Back Without Dark Patterns

| Extractive F2P Dark Pattern (BANNED in Pelorus) | Psychological Harm | Cyclebyte Intrinsic Alternative in Pelorus |
|---|---|---|
| **Punitive Login Streaks** ("Miss Day 7 and reset to 0!") | Induces obligation, guilt, and eventual burnout churn once a streak breaks. | **Calendar-Seeded *Daily Tide*:** Every day offers a fresh, handcrafted-feeling deterministic harbor weather & traffic seed offline. Miss a week? Zero penalty—play today's tide purely because it's fun. |
| **Energy / Fuel Timers** ("Wait 4 hours or pay \$1.99 to sail") | Sabotages Autonomy right when the player is most engaged. | **Unlimited Play, Respectful Session Cadence:** Voyages last 2.5–4 minutes, offering natural, satisfying stopping points ("One quick voyage—or one more!"). |
| **Loot Boxes & Gacha Ship Crates** | Exploits variable-ratio gambling compulsions. | **Curiosity-Driven Discovery:** Spot and assist vessels in actual voyages to sketch them permanently into your Illustrated Harbor Logbook with real maritime facts and horn buttons. |
| **Push Notification Nagging** ("Captain, your port misses you!") | Erodes user trust. | **Zero Push Notifications. Zero Background Tracking.** Players open Pelorus when they want three minutes of ocean air in their pocket. |
