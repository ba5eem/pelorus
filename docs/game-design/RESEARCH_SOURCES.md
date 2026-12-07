# Phase 0 Bibliography — Verified Research Sources & Epistemic Classification

**Project:** Pelorus by Cyclebyte  
**Document:** `RESEARCH_SOURCES.md`  
**Status:** Phase 0 Complete (Pre-Production Gate)

---

## 1. Epistemic Integrity Statement

Every claim across our 13 Phase 0 documents falls into one of two explicitly separated categories:
* **`[VERIFIED EMPIRICAL / PUBLISHED FINDING]`**: Peer-reviewed cognitive/behavioral psychology papers, published developer postmortems, GDC Vault talks, official Apple Human Interface Guidelines / Apple Design Award documentation, and documented critical/player review consensus.
* **`[STUDIO DESIGN HYPOTHESIS — TO VALIDATE IN PLAYTESTING]`**: Our synthesized creative mechanics (*Pelorus: Signal & Wake* 95/100 concept score, target `5s / 15s / 30s / 60s / 5m` onboarding pass thresholds, and `0.65×` Calm Tide speed multiplier) which must be tested empirically using [`PLAYTEST_PLAN.md`](file:///home/antigravity/pelorus-ios/docs/game-design/PLAYTEST_PLAN.md).

---

## 2. Peer-Reviewed Academic & Cognitive Science Sources (`[VERIFIED]`)

1. **Ryan, R. M., Rigby, C. S., & Przybylski, A. K. (2006).** *"The Motivational Pull of Video Games: A Self-Determination Theory Approach."* *Motivation and Emotion*, 30(4), 344–360.  
   * **Finding Used:** Intrinsic game motivation and post-play vitality derive from **Autonomy**, **Competence**, and **Relatedness** rather than extrinsic reward schedules.
2. **Przybylski, A. K., Rigby, C. S., & Ryan, R. M. (2010).** *"A Motivational Model of Video Game Engagement."* *Review of General Psychology*, 14(2), 154–166.  
   * **Finding Used:** Extrinsic/coercive return mechanics undermine volitional enjoyment and accelerate player burnout.
3. **Thornton, I. M., Bülthoff, H. H., Horowitz, T. S., Rynning, A., & Lee, S.-W. (2014).** *"Interactive Multiple Object Tracking (iMOT)."* *PLOS ONE / PubMed Central (`PMC3911935`)*. https://pmc.ncbi.nlm.nih.gov/articles/PMC3911935/  
   * **Finding Used:** Using an interactive *Flight Control*-derived trajectory collision-avoidance paradigm, human active tracking/control capacity peaks around **~6.6 to 8.4 simultaneous moving objects** (decreasing as speed rises)—informing our hard `<= 8` simultaneous active vessel cap in `HarborSimulation`.
4. **Coutrot, A., Silva, R., Manley, E., et al. (2018 / 2019).** *"Virtual navigation tested on a mobile app is predictive of real-world wayfinding navigation performance"* (*Sea Hero Quest*, GLITCHERS / UCL / UEA). *PLOS ONE (`PMC6422266`)* & *Global Variability of Navigation Ability* (2.5M–4.3M player dataset). https://pmc.ncbi.nlm.nih.gov/articles/PMC6422266/  
   * **Finding Used:** Bite-sized 90-second maritime chart-to-3D landmark wayfinding and flare-bearing tasks on mobile touchscreens correlate significantly with real-world spatial navigation across ages 18–74 regardless of prior video-game familiarity, and task difficulty must adapt smoothly for older cohorts (*PubMed `39869655`*, 2025).
5. **Csikszentmihalyi, M. (1990).** *Flow: The Psychology of Optimal Experience.* Harper & Row.  
   * **Finding Used:** Balancing challenge against growing skill to prevent anxiety spikes or boredom plateaus.
6. **Loewenstein, G. (1994).** *"The Psychology of Curiosity: A Review and Reinterpretation."* *Psychological Bulletin*, 116(1), 75–98.  
   * **Finding Used:** Information-gap curiosity loops powering our foghorn + Brass Pelorus sighting reveal.

---

## 3. Apple Human Interface Guidelines & Apple Design Award Sources (`[VERIFIED]`)

7. **Apple Developer — Apple Design Awards Official Categories & Criteria.** https://developer.apple.com/design/awards/  
   * **Finding Used:** Six evaluation pillars (*Delight and Fun*, *Inclusivity*, *Innovation*, *Interaction*, *Social Impact*, *Visuals and Graphics*).
8. **Apple Developer — *Behind the Design: Gibbon: Beyond the Trees* (2022 ADA Winner, Felix Bohatsch & Catherine Unger, Broken Rules).** https://developer.apple.com/news/?id=0yia4yw7  
   * **Finding Used:** Hand-painted storybook abstraction over sterile simulation so *"the device sort of vanishes"*, pairing flow movement with authentic ecological empathy.
9. **Apple Human Interface Guidelines — *Playing Haptics*, *Gestures*, *Safe Areas*, & *Accessibility*.** https://developer.apple.com/design/human-interface-guidelines/playing-haptics  
   * **Finding Used:** Causal audio-visual-haptic synchronization, user optionality, **suppressing haptics while AR camera/gyroscope tracking is active**, `≥44×44pt` hit targets, and deferring bottom Home Indicator system gestures during active dragging.

---

## 4. Game Developer Postmortems, GDC Talks & Case Studies (`[VERIFIED]`)

10. **Monument Valley & Land's End (ustwo Games — Ken Wong & Peter Pashley).** GDC 2015 *"Designing Monument Valley: Less Game, More Experience"* & *Game Developer* / *Metropolis* interviews.  
    * **Finding Used:** Treating every screen as a self-contained architectural toy with zero wasted filler; Pashley's *Land's End* warning that overly broad open spaces without dense focal toys cause mobile players to get lost or bored.
11. **Mini Metro & Mini Motorways (Dinosaur Polo Club — Peter Curry, Robert Curry, Tana Tanoi, & Rich Vreeland / Disasterpeace).** *Game Developer* Postmortem (2016), GDC *"Expanding the Miniverse"*, & 2025 *Creative Mode* release notes.  
    * **Finding Used:** Universal geometric station shapes (`○ △ □`), Disasterpeace's procedural harmonic event audio, and addressing player review complaints regarding RNG edge spawns, off-screen failure alerts, and the demand for a relaxed Creative/Peaceful mode alongside survival.
12. **Alto's Adventure & Alto's Odyssey (Team Alto / Snowman — Harry Nesbitt & Ryan Cash).** *Game Developer* IGF Road Interview (2019), *The Sweet Setup* Q&A (2018), & Official Press Kit (`altosodyssey.com/press/`). https://www.gamedeveloper.com/business/road-to-the-igf-team-alto-s-i-alto-s-odyssey-i-  
    * **Finding Used:** Dynamic time-of-day/weather silhouette lighting, one-touch trick depth, and the therapeutic impact of a zero-score, zero-fail **Zen Mode**.
13. **The Room (Fireproof Games — Barry Meade & Chris Dodd).** *UX Magazine: "Player-Centric Design: The UX of The Room."* https://uxmag.com/articles/player-centric-design-the-ux-of-the-room  
    * **Finding Used:** Removing modal "Move vs. Interact" UI toggle buttons in favor of direct touch + pinch-zoom; tactile brass affordances; the Null Eyepiece spectral lens; and Dodd's candid admission that Level 2's unprecedented device-tilt puzzle broke user mental models.
14. **Cut the Rope & Cut the Rope: Magic (ZeptoLab — Semyon Voinov & Irina Shvetsova).** *Game Developer* Sequel Postmortem (2016) & *PocketGamer.biz* GDC Next talk. https://www.gamedeveloper.com/design/how-to-design-a-sequel-cut-the-rope-magic-post-mortem  
    * **Finding Used:** Expressive reactive character personality (Om Nom anticipating nearby candy), wordless 3-star trajectory teaching, and avoiding technical exception bloat.
15. **Crossy Road (Hipster Whale — Matt Hall & Andy Sum).** GDC 2015 *"Crossy Road: How Hipster Whale Reinvented Free-to-Play"* (*Thumbsticks* report). https://www.thumbsticks.com/crossy-road-how-hipster-whale-reinvented-free-to-play/  
    * **Finding Used:** Zero interstitial interruptions, generous collection joy where unlocks transform world aesthetics/sound, and instant-tap launch flow.
16. **Fruit Ninja (Halfbrick Studios — Luke Muscat).** GDC 2012 *"Iterating Design and Fighting Fires: Updating Fruit Ninja"* (`gdcvault.com/play/1015483/`). https://gdcvault.com/play/1015483/Iterating-Design-and-Fighting-Fires  
    * **Finding Used:** Capacitive swipe "juice" (blade ribbon + audio + physics feedback) and swipe-to-start menu friction elimination.
17. **Threes! (Sirvo — Asher Vollmer & Greg Wohlwend).** Public *"Threemails"* Development Archive & Apple Design Award 2014 profile.  
    * **Finding Used:** Radical subtraction to one gesture, giving abstract game pieces charming voices/personalities, and displaying a "next arrival" preview indicator to make randomness feel strategically fair.
18. **Townscaper (Oskar Stålberg).** Developer interviews (*Taylor Holmes*, *Genesis Temple*) & critical reviews (*Cubed3*).  
    * **Finding Used:** *"Games as childhood toys"*—tactile popping water/architecture audio-haptic delight on cold open, balanced against the critique that pure toys need optional goals/visiting life to sustain engagement past 30 minutes.
19. **Hidden Folks (Adriaan de Jongh & Sylvain Tegroeg).** *Game Developer: "Building thousands of tiny interactions into Hidden Folks"* (2017) & *Edge Magazine* Issue 327 Making-Of. https://www.gamedeveloper.com/design/building-thousands-of-tiny-interactions-into-i-hidden-folks-i-  
    * **Finding Used:** *"Allowing you as a player to take your time and tap everything with no penalty"*; using sound as spatial puzzle information mixed with intentional quiet breathing room.
20. **Good Sudoku (Zach Gage & Jack Schlesinger).** *MacStories* Review (2020) & Graham Marlow UX Case Study (2023). https://mgmarlow.com/words/2023-01-15-case-study-zach-gage/  
    * **Finding Used:** *"Subway legibility"*, unobtrusive just-in-time technique teaching instead of obstructive tutorials, and graceful mistake rewinding.
21. **LEGO Builder's Journey (Light Brick Studio — Karsten Lund).** *Nintendo World Report* Interview (2021) & Unity Spatial Computing Port Case Study (2024). https://unity.com/resources/light-brick-studio-visionos  
    * **Finding Used:** Tight macro diorama scale, warm tilt-shift rendering efficiency, and 360° tabletop spatial viewing optimization.
22. **Harbor Master (Imangi Studios) & Flight Control (Firemint).** Contemporary IGN, PocketGamer, & TouchArcade reviews (2009–2011).  
    * **Finding Used:** Direct wake/path drawing brilliance vs. documented player complaints about stationary flat water, overlapping edge boat spawns, bezel touch drops, and harsh single-crash game-overs after slow openings.
23. **Discontinued Mobile AR Postmortems — *Minecraft Earth* (Mojang, 2019–2021) & *Harry Potter: Wizards Unite* (Niantic, 2019–2022).** Post-shutdown industry & player analyses (*Stepico AR Retrospective*, *TAGN*, community postmortems).  
    * **Finding Used:** Why mandatory camera-up AR, high session setup friction, energy gates, and two-handed gesture demands kill mobile retention—directly shaping our optional Seated Tabletop AR design.

---

## 5. Studio Hypotheses Flagged for Empirical Validation (`[HYPOTHESIS]`)

1. **`[HYPOTHESIS H1 — Unified World Over 4 Modes]`:** Merging `Explorer`, `Coast Guard`, `Harbor Master`, and `Command Center` into *Pelorus: Signal & Wake* (with an anytime *Peaceful Tide* bell) will increase both 5-year-old joy and adult strategic retention compared to v0.1's 4-card mode picker.
2. **`[HYPOTHESIS H2 — Onboarding Stopwatch Gates]`:** ≥90% of uncoached testers will touch an active harbor element within `5s`, ≥85% will dock their first ship within `30s`, and ≥80% will discover the Brass Pelorus fog beam wordlessly in Voyage 3 within `5m`.
3. **`[HYPOTHESIS H3 — 5-Second Pocket-Watch Rewind]`:** Offering a 1-tap 5-second rewind on storm groundings (while reserving Star 3 for unassisted runs) will eliminate *Flight Control*-style rage-quits without lowering the Master Mariner skill ceiling.
