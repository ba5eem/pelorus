# Phase 0 Research — iPhone & iPad UX Guidelines and Apple Design Award Standards

**Project:** Pelorus by Cyclebyte  
**Document:** `IOS_UX_GUIDELINES.md`  
**Status:** Phase 0 Complete (Pre-Production Gate)

---

## 1. Designing for the Six Apple Design Award Pillars

Apple evaluates standout iOS games across six official Apple Design Award categories (`developer.apple.com/design/awards/`). Every UX decision in *Pelorus* maps explicitly to those six benchmarks:

| ADA Pillar | Apple's Criterion | Concrete *Pelorus* UX Commitment |
|---|---|---|
| **Delight and Fun** | Memorable, engaging, and satisfying experiences enhanced by Apple technologies. | Immediate tactile water ripples, expressive ship horns, rubber-fender micro-bounces, and Core Haptics engine rumbles within 3 seconds of launch. |
| **Interaction** | Intuitive interfaces and effortless controls tailored specifically to the platform. | Direct capacitive wake-drawing on water + thumb-reachable diegetic brass Pelorus bezel; zero virtual joysticks or modal dock-picker menus. |
| **Visuals and Graphics** | Stunning imagery, skillfully drawn interfaces, and high-quality animations. | Tilt-shift coastal diorama aesthetic with dynamic dawn/golden-hour/bioluminescent lighting, living foam wakes, and zero dashboard cards. |
| **Inclusivity** | Support for diverse ages, abilities, and languages. | Zero-text playability for 5-year-olds, triple-redundant colorblind encoding (shape + wake pattern + color), VoiceOver Spatial Radar Rotor, and Calm Tide speed assist. |
| **Innovation** | Novel use of Apple technologies that sets a new genre benchmark. | Turning genuine ITU-R `!AIVDM` AIS radio physics and cliff-bounced radar multipath reflections into a wordless tactile lens mechanic (`Pelorus Ring`). |
| **Social Impact** | Meaningfully improves lives and shines a light on crucial themes. | Marine wildlife stewardship, Coast Guard search-and-rescue empathy, 100% free/ad-free/tracker-free family digital safety, and MIT open-source education. |

---

## 2. Orientation Strategy: Adaptive Portrait-First on iPhone, Panoramic Canvas on iPad

Many desktop-minded developers lock games to landscape on iPhone. Research into mobile ergonomics (Steven Hoober's mobile grip studies; *Threes!*, *Monument Valley*, *Crossy Road*, *Subway Surfers*) reveals why **Portrait-First Adaptive Orientation** is critical on iPhone:

### 2.1 Why Portrait Must Be First-Class on iPhone
1. **One-Handed Commuter & Parent Reality:** Over 70% of casual iPhone interactions occur one-handed in portrait while standing on transit, holding a child's hand, or lounging. Forcing landscape requires a two-handed grip (remember *Harry Potter: Wizards Unite*'s #1 commuter complaint).
2. **Natural Fjord & Channel Framing:** A vertical 19.5:9 iPhone viewport frames a coastal harbor entrance dramatically—open sea horizon at the top, lighthouse headlands along the flanks, sheltered piers and your brass Pelorus arc right inside the **bottom thumb comfort zone**!

### 2.2 Seamless Rotation to Landscape & iPad Split-View
* Rotating an iPhone to landscape or playing on an **iPad (4:3 / 16:11)** dynamically widens the camera frustum rather than stretching UI—revealing wider archipelago coves and placing the brass Pelorus sighting ring neatly at the lower-right/lower-left thumb corner (respecting left/right-handedness).
* Full support for iPad multitasking (`Stage Manager` and resizable windows) using relative SwiftUI `GeometryReader` / SceneKit camera FOV adaptation—never hardcoded pixel coordinates.

---

## 3. One-Handed Thumb Reachability & Safe-Area Architecture

```
+---------------------------------------+
|  [Dynamic Island / Top Safe Area]     | <-- NO interactive controls above y=64pt!
|    Horizon Forecast Strip (Passive)   |     Only passive next-ship bearing pips & sky.
|~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~|
|                                       |
|        UPPER HARBOR APPROACH          | <-- Occasional reach: incoming ships enter
|     (Ships glide down into reach)     |     slowly so they drift INTO thumb zone!
|                                       |
|           [Lighthouse Island]         |
|                                       |
|       CORE TACTILE PLAY BASIN         | <-- PRIMARY ONE-THUMB COMFORT ARC
|    Draw wakes, tap ships/whales,      |     (Middle-to-lower 65% of screen)
|     tow boats, berth at piers         |
|                                       |
|   [Pier ○]     [Pier △]    [Pier □]   |
|         .-===================.        |
|      .-'   BRASS PELORUS ARC  '-.     | <-- EFFORTLESS THUMB SWEEP ZONE
|  [Logbook]   ( Twist Lens )   [Pause] |     (Above Home Indicator safe inset +20pt)
+---------------------------------------+
|        [==== Home Indicator ====]     | <-- Protected 34pt bottom gesture guard
+---------------------------------------+
```

### Key Ergonomic Rules
1. **Ships Come to the Thumb:** Incoming vessels enter from the upper sea horizon with generous sightlines and cruise toward the central harbor basin, naturally entering the effortless thumb arc before requiring precision wake routing.
2. **System Gesture Guardrails (Apple HIG — *Gestures* & *Safe Areas*):**
   * Never place draggable wake targets or buttons within **34pt of the bottom Home Indicator** or **20pt of the top Dynamic Island / Status Bar**. Use `.defersSystemGestures(on: .bottom)` during active wake-drawing so an accidental low swipe doesn't minimize the game mid-rescue.
   * All discrete tap targets (Pause, Logbook, Tugboat Whistle, Perspective Lens) maintain at least **48×48pt** touch hitboxes (`≥44×44pt` Apple HIG minimum, boosted to `56×56pt` for ship grab-halos so 5-year-old fingers never miss a moving hull).

---

## 4. Natural Touch Gesture Vocabulary

Following Fireproof Games' *The Room* lesson (**never hide actions behind modal tool-toggle buttons**), every gesture in *Pelorus* is direct, physical, and conflict-free:

| Player Intent | Natural Touch Gesture | Immediate Visual + Audio + Haptic Response (<16ms) |
|---|---|---|
| **Greet ship / Spot whale / Poke buoy** | **Single Tap** on vessel, animal, or buoy | Hull bobs gently; authentic horn/bell/whale-spout plays; discovery stamp flies softly into Logbook corner if new. |
| **Guide vessel to pier or holding loop** | **Touch ship & Drag finger across water** | Glowing seafoam wake ribbon unrolls smoothly beneath fingertip with subtle water-parting sound and soft rhythmic spline ticks; releasing on a matching pier snaps a welcoming mooring ring! |
| **Dispatch Coast Guard Tugboat** | **Drag from Tugboat onto distressed vessel** | Braided yellow towline casts through the air and latches with a crisp brass shackle *clink* haptic. |
| **Peer through fog / Inspect AIS vs. Ghost** | **Thumb-drag the Brass Pelorus Arc** at bottom edge | Tactile compass-detent ticks (`CHHapticEvent` sharpness `0.75`) sweep a golden dielectric radar sector across the harbor, revealing hidden hulls in fog and causing multipath ghosts to shimmer/split. |
| **Inspect miniature details / Pull back** | **Two-Finger Pinch Zoom** | Smooth spring-damped tilt-shift zoom from macro deck-level toy view out to full harbor chart view. |
| **Emergency Half-Ahead / Yield Horn** | **Double-Tap a moving ship** | Ship blasts two short horn toots (`··`), drops engine to slow idle for 4 seconds to let a crossing ship clear! |

---

## 5. Core Haptics Causal Grammar (`CHHapticEngine`)

Per Apple's Human Interface Guidelines (*Playing Haptics*), haptics must be **causally synchronized with visual/audio physics, restrained (never buzzing continuously), optional (user toggle + system Haptics setting respected), and automatically muted whenever AR camera tracking is active** so vibration never blurs the camera sensor:

| Maritime Event | `CHHapticPattern` Specification | Perceived Tactile Sensation |
|---|---|---|
| **Drawing Wake Ribbon** | Micro-transients every `28pt` of finger travel (`intensity: 0.22`, `sharpness: 0.35`) | Silky fingertip ripple across water tension |
| **Mooring Line Snaps onto Pier** | Dual transient (`0ms`: `intensity 0.65, sharpness 0.80`; `+55ms`: `intensity 0.45, sharpness 0.30`) | Crisp hawser latch + warm wooden pier thud |
| **Brass Pelorus Ring Rotation** | Angular ticks every `5°` (`intensity: 0.35`, `sharpness: 0.90`) | Precision machined brass compass detents |
| **Container Ship Baritone Horn** | `350ms` continuous low-frequency envelope (`intensity: 0.50`, `sharpness: 0.12`) | Deep resonant air-horn vibration in the palm |
| **CPA Near-Miss Warning** | Two gentle warning pulses (`intensity: 0.55`, `sharpness: 0.60`, `180ms` apart) | Alert harbor bell tap—urgent without panic |
| **Calm Cove Fender Bump** | Soft elastic transient (`intensity: 0.40`, `sharpness: 0.15`) | Friendly rubber tugboat fender bounce |

---

## 6. Frame Rate, Battery Efficiency, and Thermal Budget

Nothing ruins an iPhone commuter session faster than a scorching-hot chassis draining 15% battery in ten minutes:
1. **Adaptive Frame Pacing (`60fps` Active / `30fps` Idle Calm):** Run at locked 60fps (or ProMotion 120Hz during active touch gestures on supported devices, throttling cleanly to 60fps steady simulation and 30fps when paused) and respect `ProcessInfo.processInfo.isLowPowerModeEnabled` by disabling secondary bloom/particle spray automatically in Low Power Mode.
2. **Vertex/Shader Discipline Over Brute-Force Polygons:** Just like *Monument Valley* and *Alto's Odyssey*, achieve beauty through **baked ambient occlusion palettes, analytical vertex-wave displacement, and stylized fresnel water gradients**—keeping total scene draw calls `< 60` and GPU frame time `< 6ms` on an iPhone 12+.

---

## 7. Interruptions, Instant Autosave, & Session Flexibility

Mobile life is full of interruptions—incoming calls, FaceTime, train stops, a child asking a question:
* **Atomic `<50ms` State Snapshot on `scenePhase != .active`:** The exact deterministic simulation state (vessel positions, velocities, active spline curves, Pelorus bearing angle, elapsed voyage clock, RNG state) serializes immediately to local flash storage whenever the app backgrounds or locks.
* **Gentle Resume Cushion:** Returning 30 seconds or 3 days later restores the harbor **paused in a soft tilt-shift freeze** with a single tactile tap-water-to-resume ripple, giving the player 2 seconds to re-orient all ship headings before motion resumes.
* **Dual Session Cadence:**
  * **90-Second to 3-Minute Micro-Session:** Complete one handcrafted Voyage chapter or today's *Daily Tide* while waiting for coffee.
  * **30- to 45-Minute Deep Session:** Chain archipelago chapters, hunt rare squall rescues for 3-star ribbons, or unwind in endless *Peaceful Harbor* twilight mode.

---

## 8. Low-Fatigue Seated Tabletop AR Guidelines

Learning directly from *Minecraft Earth*'s "gorilla arm" failure and academic AR ergonomics studies:
1. **Optional One-Tap Lens, Never Mandatory:** Tabletop AR is an enhancement button (`Tabletop View`) available on any harbor, never a barrier to progress.
2. **Seated Coffee-Table Calibration:** Defaults to a compact **`0.45m × 0.45m` miniature harbor tray** designed to sit comfortably on a coffee table, desk, or lap tray while the player remains **seated** looking down at a relaxed `30°–45°` wrist angle.
3. **Pinch-Scale & Two-Finger Turntable Rotation in AR:** Players NEVER have to stand up and walk around their furniture to see behind an island—two-finger twist rotates the virtual harbor tray right on the table!
4. **Automatic Haptic Suppression & Thermal Guard:** Disables continuous haptics while `ARSession` runs (per Apple HIG) and offers a seamless 1-tap return to 3D Diorama view if room lighting drops or `ProcessInfo.thermalState` reaches `.serious`.
