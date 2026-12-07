# Phase 0 Validation Protocol — Privacy-First Playtesting Plan

**Project:** Pelorus by Cyclebyte  
**Document:** `PLAYTEST_PLAN.md`  
**Status:** Phase 0 Complete (Pre-Production Gate)  
**Privacy Constraint:** **Zero embedded analytics SDKs, zero network telemetry, zero background screen recording.** All playtesting uses live human observation, opt-in local Mac/Xcode sessions, and voluntary written/verbal player feedback.

---

## 1. Core Onboarding Hypotheses & Quantitative Pass/Fail Gates

Remember our epistemic discipline: the timing benchmarks below are **falsifiable design targets**, not assumed facts. During Phase 5 Xcode device testing on iPhone and iPad, a build must pass all five observational gates before `v1.0` release:

| Time Gate | Target Player Behavior (Zero Verbal Coaching Allowed!) | Pass Threshold Across Testers | Action If Gate Fails |
|---|---|---|---|
| **5 Seconds** | Tester touches the water, ferry, or glowing pier without asking *"What do I press?"* | **≥ 90%** of testers touch an in-world element within `5.0s` of cold launch | Increase initial ferry bow-ripple contrast & delay wordmark fade-out reduction. |
| **15 Seconds** | Tester performs a meaningful causal action (honks ship horn, ripples water, or initiates wake drag). | **≥ 90%** within `15.0s` | Widen ship grab-halo from `56pt` to `68pt` on Voyage 1 and strengthen bow-to-pier water shimmer cue. |
| **30 Seconds** | Tester completes **first successful ship docking** at Pier `○` with visible smile / recognition. | **≥ 85%** (including ages 5–8!) within `30.0s` | Enlarge Pier `○` snap-magnet radius to `54pt` and enable two-tap fallback automatically if first drag drops short. |
| **60 Seconds** | Tester routes two distinct ship classes (`○` and `△`) around the surf islet to matching piers. | **≥ 85%** within `60.0s` | Increase shape-flag scale on piers/foredecks by `25%` and sharpen surf-foam rock contrast. |
| **5 Minutes** | Tester discovers the **Brass Pelorus fog beam** in Voyage 3 without text instructions AND answers *"Yes"* when offered either *"Stop here"* or *"Play one more cove."* | **≥ 80%** voluntary continuation at `5m` mark | Add a gentle brass glint + muffled foghorn pulse drawing the eye from the mist bank to the Brass Pelorus ring after `4s` of fog entry. |

---

## 2. Four Target Playtest Cohorts (Minimum `N = 12–16` Total In-Person Sessions)

To test *Pelorus*'s cross-generational promise honestly, sessions must span four distinct cohorts:

1. **Cohort A — Young Explorers (Ages 5–8, `3–4 testers`, accompanied by parent):**
   * *Focus:* Can a non-reader launch, draw wakes, poke dolphins, ring the Peaceful Tide bell, and enjoy the Logbook horn buttons with **zero** adult reading help and **zero** frustration tears?
2. **Cohort B — Tweens & Teenagers (Ages 9–17, `3–4 testers`):**
   * *Focus:* Does wake-drawing + tugboat slinging feel responsive ("juicy"), or sluggish? Do *Daily Tide* high scores and `2×` Tide Flow spark competitive energy?
3. **Cohort C — Casual Adults & Commuters (Ages 25–55, `3–4 testers`, tested strictly ONE-HANDED standing up):**
   * *Focus:* Can they play comfortably with one thumb on an iPhone in portrait while holding a bag/cup in the other hand? Does an incoming simulated phone-call interruption resume seamlessly?
4. **Cohort D — Strategy Gamers & Older Adults (Ages 30–70+, `3–4 testers`):**
   * *Focus:* Does the Brass Pelorus `!AIVDM` vs. multipath-ghost mechanic deliver a genuine intellectual *"Aha!"*? Are pier shapes, evening lighting contrast, and Seated Tabletop AR comfortable over 20 minutes?

---

## 3. Facilitator Protocol ("The Silent Stopwatch Method")

Inspired by Fireproof Games' (*The Room*) and Adriaan de Jongh's (*Hidden Folks*) whitebox testing rules:

1. **No Pre-Explanation:** Hand the unlocked iPhone/iPad to the tester on the Home Screen icon and say only: *"This is an early build of a game called Pelorus. Play however you feel like—there's no wrong way, and if anything feels confusing, that's the game's fault, not yours."*
2. **Silence for the First 5 Minutes:** The observer **may not point, explain piers, or rescue a stuck tester** during the first 5 minutes. Every hesitation >4 seconds is logged with timestamp and screen state.
3. **Simulated Interruption Test (At Minute 6):** Lock the screen or background the app for 15 seconds, then hand it back to verify `<50ms` state preservation and calm paused-harbor resume clarity.
4. **Seated Tabletop AR Ergonomics Check (Minutes 10–15):** Ask the tester to tap the Tabletop AR prism while remaining seated on a couch/chair at a coffee table. Observe wrist angle, whether they feel forced to stand up (fail if yes!), and device chassis warmth.

---

## 4. Structured Facilitator Observation Sheet (Copy-Paste Template)

```markdown
### Pelorus Playtest Session Log (Local Offline Notes — Zero PII)
- **Build Commit:** `_______` | **Device:** `iPhone ___ / iPad ___` | **Orientation Chosen Naturally:** `Portrait / Landscape`
- **Cohort:** `[ ] 5-8  [ ] 9-17  [ ] Casual Adult (1-Hand)  [ ] Core/Older Adult`

#### Quantitative Stopwatch Gates
- [ ] First in-world touch time: `____ s` (Target <= 5s)
- [ ] First causal action (ripple/horn/wake grab): `____ s` (Target <= 15s)
- [ ] First successful ship docked: `____ s` (Target <= 30s)
- [ ] Two-class routing around surf islet understood: `____ s` (Target <= 60s)
- [ ] Brass Pelorus fog reveal discovered wordlessly: `Yes / Needed >10s shimmer cue / Stuck`
- [ ] Chose "One more voyage" at 5-minute mark: `Yes / No`

#### Friction & Ergonomics Checklist
- Mis-taps where finger missed a moving vessel hull: `___ count`
- Accidental wake drawn over island/rock due to thumb occlusion: `___ count`
- Accidental trigger of iOS Home Indicator swipe while rotating Brass Pelorus: `___ count`
- First spontaneous smile / laugh / "whoa" moment: `_______________________`
- Top frustration moment observed: `_______________________`
```
