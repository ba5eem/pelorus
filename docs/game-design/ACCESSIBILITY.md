# Phase 0 Inclusivity Specification — Accessibility Across Ages & Abilities

**Project:** Pelorus by Cyclebyte  
**Document:** `ACCESSIBILITY.md`  
**Status:** Phase 0 Complete (Pre-Production Gate)  
**Benchmark:** Apple Design Award *Inclusivity* Pillar & Apple Human Interface Guidelines (*Accessibility*)

---

## 1. Core Inclusivity Philosophy: Accessible by Default, Not Hidden in Submenus

In our v0.1 prototype, child accessibility relied on toggling a separate `Kids Mode` switch in the top bar. Phase 0 research into *Monument Valley*, *Mini Metro*, *Threes!*, and *Hidden Folks* shows a far stronger principle: **when core visual, touch, and audio affordances are designed cleanly from day one, 85% of accessibility works natively for everyone without toggling special modes.**

---

## 2. Pre-Literate & Multilingual Playability (Ages 5–8 & Global Players)

* **Zero Required Reading in Core Gameplay:**
  * Launch, wake drawing, pier matching (`○`, `△`, `□`, `✚`), double-tap yield horn, tugboat towing, Brass Pelorus fog sighting, Peaceful Tide bell, 5-second pocket-watch rewind, and archipelago progression require **zero literacy**.
* **Read-Aloud Illustrated Logbook (`AVSpeechSynthesizer` Offline TTS):**
  * Inside the Illustrated Harbor Logbook, a friendly **Speaker Icon** beside every vessel and marine animal reads its name and fun seaside story aloud using Apple's on-device neural voices (`AVSpeechSynthesizer`—100% offline, zero cloud APIs!) so curious 5- to 7-year-olds can explore marine facts independently.

---

## 3. Color-Vision Deficiency (Deuteranopia, Protanopia, Tritanopia, Monochromacy)

Roughly 1 in 12 males and 1 in 200 females experience color-vision deficiency. *Pelorus* enforces **Triple-Redundant Visual Encoding** so color is *never* the sole carrier of gameplay meaning:

| Berth / Ship Class | 1. Okabe-Ito-Safe Hue & Luminance | 2. High-Contrast Geometric Emblem | 3. Drawn Wake Ribbon Pattern | 4. Distinct Hull Architecture |
|---|---|---|---|---|
| **Passenger / Ferry** | Coral Vermilion (`#E8533F`) | **Solid Circle (`○`)** on deck & pier bollard | **Continuous solid** seafoam ribbon | Broad white passenger cabin + twin side windows |
| **Cargo / Freight** | Golden Marigold (`#F2B134`) | **Equilateral Triangle (`△`)** | **Long-dash (`— — —`)** seafoam ribbon | Stacked colored deck containers / forward mast |
| **Science / Tanker** | Electric Sky Cyan (`#4CC9F0`) | **Square / Diamond (`□`)** | **Crisp dotted (`• • • •`)** seafoam ribbon | Aft bridge tower + crane A-frame / spherical domes |
| **Coast Guard / Rescue** | Ivory White + Blaze Stripe (`#FFFDF7`) | **Bold Cross (`✚`)** | **Braided chevron (`» » »`)** tow wake | High flared bow + diagonal Coast Guard stripe |

* **High-Contrast Chart Mode (`UIAccessibility.isDarkerSystemColorsEnabled` / Toggle):** Boosts pier emblem outlines to `3pt` navy-on-ivory borders and deepens water contrast to `>10:1` luminance ratio.

---

## 4. Motor Accessibility & One-Handed Comfort

Continuous drag-drawing can challenge young children's developing fine motor control, older adults with mild tremor, or commuters on a bumpy bus:

1. **Generous `56×56pt` Vessel Grab-Halos & `48×48pt` Pier Snap Magnets:** You never need pixel-accurate touches on narrow boat hulls.
2. **Tremor-Forgiving Catmull-Rom Spline Smoothing:** High-frequency finger jitter on a moving bus or trembling hand is automatically low-pass filtered into a graceful nautical curve.
3. **Optional Two-Tap Assist Routing (Switch Control & AssistiveTouch Friendly):**
   * In addition to continuous drag-drawing, **Tap Ship -> Tap Pier** automatically plots a clean, island-avoiding nautical spline! This makes *Pelorus* 100% playable with **Apple Switch Control**, **AssistiveTouch**, **Voice Control**, or single-finger tap-only motor patterns without bringing back v0.1's cluttered bottom button cards (you tap the actual physical pier in the water!).
4. **Calm Tide Tempo (`0.65×` Simulation Speed):** Available anytime with zero content gating—giving players unhurried decision windows while keeping full 60fps animation smoothness.

---

## 5. Deaf & Hard-of-Hearing Accessibility (Visualized Maritime Acoustics)

Because *Pelorus* uses sound meaningfully (foghorns inside mist banks, CPA collision bells, ship greetings), every acoustic cue has a **1:1 diegetic visual counterpart**:
* **Foghorn Acoustic Rings:** Unseen vessels sounding a foghorn inside a mist bank emit soft expanding concentric silver sound-rings on the water surface showing approximate origin!
* **CPA Warning Tether & Bell Flash:** Near-miss warnings pair the audio bell with a rhythmic amber bow-to-bow tether line and flashing masthead strobe.
* **Horn Note Ripples:** Tapping a vessel or blowing a double-tap yield horn emits visible brass musical-ripple arcs from the ship's funnel alongside Core Haptics vibration.

---

## 6. Blind & Low-Vision Accessibility (VoiceOver Spatial Harbor Rotor)

While real-time 3D traffic games are traditionally opaque to screen readers, *Pelorus* integrates a custom **VoiceOver Harbor Radar Accessibility Tree** (`UIAccessibilityElement` + custom `UIAccessibilityCustomRotor`):
* **Custom VoiceOver Rotors (`Vessels`, `Piers`, `Hazards & Fog Contacts`, `Marine Wildlife`):**
  * Flicking through `Vessels` announces concise nautical bearings relative to harbor center: *"Coral Ferry, Circle class, Northwest channel, heading Southeast, clear water. Double-tap and hold to draw path, or swipe up/down for piers."*
* **VoiceOver Custom Actions (`UIAccessibilityCustomAction`):** Every vessel exposes instant rotor actions: *"Route to Circle Pier"*, *"Sound Half-Ahead Yield Horn"*, *"Dispatch Coast Guard Tug"*, and *"Sweep Pelorus Bearing Here"*—making every voyage genuinely playable via VoiceOver!
* **Dynamic Type Support:** All text inside the Illustrated Logbook, Settings, and Family Profiles scales cleanly across iOS Dynamic Type sizes (`xSmall` through `AX3`) without clipping.

---

## 7. Cognitive Load, Vestibular Safety & Reduced Motion

* **Respect `UIAccessibility.isReduceMotionEnabled`:** Automatically replaces sweeping cove-to-cove camera flyovers with gentle crossfades, dampens storm wave camera pitch to `0°`, and softens flashing lightning squalls into calm ambient twilight shifts (strictly zero `>3Hz` photosensitive flashes anywhere in the app).
* **Seated AR Without Physical Locomotion:** Tabletop AR supports full pinch-zoom and two-finger turntable rotation from a wheelchair, bed, or sofa.
