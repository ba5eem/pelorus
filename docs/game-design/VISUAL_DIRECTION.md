# Phase 0 Exploration — Visual Identity, Art Direction & Diegetic UI

**Project:** Pelorus by Cyclebyte  
**Document:** `VISUAL_DIRECTION.md`  
**Status:** Phase 0 Complete (Pre-Production Gate)  
**North Star Aesthetic Reaction:** *"Wow, this is a beautiful game."*

---

## 1. Visual Design Principles (Escaping the "Developer App" Trap)

Why did our v0.1 prototype look like a technical utility rather than an Apple Design Award contender? Because it wrapped a dark SceneKit canvas in translucent gray SwiftUI cards, segmented controls, and monospaced badges.

To evoke *"Wow, this is a beautiful game"* within 2 seconds of launch, *Pelorus* adheres to five visual laws distilled from *Monument Valley*, *Alto's Odyssey*, *Townscaper*, *LEGO Builder's Journey*, and *The Room*:

1. **The Ocean Is 92% of the Pixels:** No floating glass panels, no top toolbars full of pills, no bottom inspector drawers. Every square centimeter of the iPhone display belongs to sunlit water, sculpted headlands, expressive miniature vessels, and weather light.
2. **Diegetic Maritime Instruments Over App Chrome:** Every necessary control is crafted as a physical nautical object:
   * **The Brass Pelorus Arc:** An engraved satin-brass compass bezel resting gently at the bottom edge of the frame—turning smoothly with machined tick marks under your thumb.
   * **Pier Mooring Emblems:** Crisp geometric signal flags (`Circle ○`, `Triangle △`, `Diamond ◇`, `Cross ✚`) flying physically from wooden pier bollards and painted cleanly on ship foredecks—eliminating floating HUD labels!
   * **The Captain's Leather & Canvas Logbook:** Tucked as a small tactile brass-cornered field notebook icon at the bottom-left corner, opening with a warm parchment page-turn rather than a generic iOS `.sheet` list.
3. **Living, Reactive Water Surface:** Addressing *Harbor Master*'s #1 visual criticism (dead water), our ocean surface responds continuously to touch and physics:
   * Finger taps send concentric turquoise refraction rings outward.
   * Moving vessels carve persistent creamy white V-wakes that gently rock nearby buoys.
   * Shallow reefs glow translucent aquamarine (`depth < 4m`) ringed by animated white surf foam so danger is 100% visually self-explanatory without warning signs.
4. **Atmospheric Lighting Storytelling (*Alto's Odyssey* Principle):** Each harbor chapter and time-of-day shifts the entire emotional mood through directional sun angle, sky gradient, water fresnel reflection, and warm cabin lights—while strictly guaranteeing **high foreground silhouette contrast** even at night via self-illuminated deck lanterns, glowing wake bioluminescence, and lighthouse beams.

---

## 2. Three Distinct Creative Directions Explored

---

### Creative Direction A — *Sunlit Baltic Wooden Toy & Ceramic Sea*
* **Inspiration:** Scandinavian Brio/Kay Bojesen turned-beechwood boat toys, *LEGO Builder's Journey* macro tilt-shift lighting, and *Townscaper*'s Mediterranean pastel architecture.
* **Materiality & Palette:**
  * Vessels look crafted from satin-painted birchwood and warm brass fittings floating on a glossy, translucent sea-glass ocean.
  * **Palette:** Warm Birch Cream (`#F5EFE2`), Tugboat Vermilion (`#E24E3B`), Baltic Teal (`#1A7F8E`), Reef Mint (`#6ED3CF`), Satin Brass (`#D6A84F`), Pine Headland (`#2F5D50`).
* **Strengths:** Irresistibly tactile; parents and 5-year-olds immediately want to reach into the screen and pick up the boats; zero intimidation factor; looks extraordinary in Tabletop AR on a real wooden coffee table!
* **Risks:** Pure toy-wood textures can slightly soften the dramatic tension of late-game Beaufort-8 storm rescues if everything feels made of nursery blocks.

---

### Creative Direction B — *Living Hydrographic Brass & Ukiyo-e Ink Chart*
* **Inspiration:** 19th-century British Admiralty copperplate nautical charts, Hokusai wave woodblocks, *Mini Metro*'s graphic purity, and *The Room*'s antique brass instruments.
* **Materiality & Palette:**
  * Water resembles richly textured indigo-and-celadon watercolor paper with animated Hokusai cresting foam lines, bathymetric contour rings, and gilded brass ship silhouettes casting crisp paper-cut shadows.
  * **Palette:** Parchment Ivory (`#F3ECD8`), Prussian Chart Ink (`#10253B`), Celadon Shallows (`#7BB5A3`), Signal Cinnabar (`#D94330`), Engraved Gold (`#C89B3C`).
* **Strengths:** Strikingly original art-house identity; razor-sharp graphic legibility at every zoom level; deeply authentic to the historical *pelorus* navigational instrument.
* **Risks:** Paper-chart abstraction is slightly cooler and more cerebral for 5- to 8-year-olds compared to colorful 3D miniature boats and splashing dolphins.

---

### Creative Direction C — *Painted Coastal Storybook Diorama (Tactile Miniature Realism)* — **RECOMMENDED**
* **Inspiration:** *Monument Valley* × *Alto's Odyssey* × *Alba: A Wildlife Adventure* × Studio Ghibli's *Ponyo* / *Porco Rosso* Adriatic harbors.
* **Materiality & Synthesis (Taking the Best of A & B):**
  * **3D Miniature Sculptural Clarity (from Direction A):** Handcrafted, chunky-proportioned 3D vessels with crisp sunlit planes, expressive silhouettes (stubby puffing harbor tugs, colourful stacked container ships, red-and-white Coast Guard cutters, ochre-sailed schooners), warm glowing portholes at dusk, and tilt-shift depth-of-field warmth.
  * **Nautical Chart Precision Integrated into the Water (from Direction B):** When your thumb touches the **Brass Pelorus Ring**, subtle golden hydrographic bearing lines, compass degree ticks, and bathymetric contour rings project *directly onto the surface of the water* like light cast through a precision optical lens—giving us cozy storybook beauty by default and razor-sharp nautical engineering overlay on demand!

---

## 3. Master Color System & Perceptual Contrast Architecture (Direction C)

Designed simultaneously for emotional warmth and **Okabe-Ito color-vision deficiency (CVD) safety** (never pairing confusable red/green without strong luminance + geometric emblem separation):

| Semantic Role | Swatch Name | Hex | Usage & Contrast Logic |
|---|---|---|---|
| **Deep Channel Water** | Ultramarine Sound | `#0E3958` | Calm, low-frequency deep safe navigation water; lets white wakes and bright hulls pop at `>7:1` contrast. |
| **Mid Harbor Basin** | Cerulean Swell | `#19647E` | Primary harbor playfield water with subtle sunlit caustic shimmer. |
| **Shallow Shoal / Reef Warning** | Translucent Aquamarine | `#5BC8AF` | Immediate intuitive "shallow water!" depth cue ringed by `#FFFFFF` animated surf foam around `#232A34` basalt rocks. |
| **Drawn Wake Ribbon** | Seafoam Biolume | `#F4FBFF` | Crisp creamy seafoam spline tinted subtly by the vessel's berth accent + geometric dash cadence. |
| **Berth Class 1 (`Circle ○`)** | Ferry Coral Vermilion | `#E8533F` | Warm high-visibility coral-red paired with **Solid Circle (`○`)** flag & solid wake ribbon. |
| **Berth Class 2 (`Triangle △`)** | Cargo Amber Marigold | `#F2B134` | High-luminance golden-marigold paired with **Triangle (`△`)** flag & long-dash wake ribbon. |
| **Berth Class 3 (`Square □`)** | Research Sky Cyan | `#4CC9F0` | Bright electric sky-cyan paired with **Square (`□`)** flag & dotted wake ribbon. |
| **Coast Guard & Rescue (`Cross ✚`)** | Lifesaver Ivory & Blaze | `#FFFDF7` / `#FF6B35` | Unmistakable white-hull / diagonal racing-stripe Coast Guard livery + **Cross (`✚`)** emblem. |
| **Diegetic Pelorus Instrument** | Brushed Nautical Brass | `#D4A64A` | Engraved brass sighting arc &golden radar sector light (`rgba(212, 166, 74, 0.24)`). |
| **Logbook Parchment Surface** | Salt-Worn Canvas | `#F7F2E7` | Warm editorial paper background inside the Field Logbook with deep navy ink `#122334` (`13.8:1` AAA contrast). |

---

## 4. Typography & Iconography Specification

* **Zero In-World Floating Text During Active Play:** The harbor viewport uses **pure geometric & maritime iconography** so pre-literate children and international players never face text clutter.
* **System-Native Apple Typography (Zero External Webfont Bloat):**
  * **Display & Voyage Chapter Titles:** `SF Pro Rounded` (`Bold` / `Semibold`) — warm, approachable, humanist geometry that feels friendly to a 6-year-old and refined to an adult.
  * **Illustrated Harbor Logbook Prose:** `New York` (Apple's optical serif) for vessel stories and marine biology field notes—evoking a classic printed seaside naturalist's handbook.
  * **Pelorus Compass Bearings & Optional AIS Telemetry Drawer:** `SF Mono` (`Medium`, tabular lining numerals: `BRG 045° · RNG 0.8 NM`) engraved cleanly along the brass Pelorus rim.

---

## 5. Dynamic Lighting & Weather Mood Progression

Each archipelago region and continuous harbor shift cycles smoothly through four signature lighting states:

1. **Morning Harbor Breeze (Sunlit Clarity):** Crisp `35°` warm sun angle, sparkling turquoise shallows, fluffy gull shadows gliding across piers—used for first launch and discovery coves.
2. **Golden Hour Swell (Warmth & Long Shadows):** Apricot horizon reflection across the water, lighthouse Fresnel lenses warming up, tugboat brass gleaming.
3. **Silver Sea Fog (The Pelorus Mystery State):** Soft pearlescent volumetric mist drifts across outer channels; ship foghorns echo; sweeping the **Brass Pelorus Ring** parts the mist along a glowing golden bearing cone to reveal hidden vessels and shimmering multipath ghosts!
4. **Starlit Bioluminescent Night & Squall:** Deep indigo water where **every drawn wake glows with soft electric-teal marine bioluminescence**, ships illuminate cozy warm cabin portholes + red/green port-starboard running lights, and revolving lighthouse beams sweep dramatically across rain ripples.

---

## 6. Microinteractions & Audio-Visual Synchronization

* **Finger-Down Water Touch:** Instant concentric ripple shader ring + soft water droplet marimba harmonic within `<16ms`.
* **Ship Grab Halo:** Touching a ship expands a subtle buoyant water ring around its hull and raises its pitch slightly on the swell, confirming "I have the helm!" before the finger even moves.
* **Pier Snap Preview:** Dragging a wake ribbon within `36pt` of a matching pier causes the pier's geometric flag (`○` / `△` / `□`) to rise cheerfully and a warm mooring ring to pulse around the berth.
* **Docking Celebration:** Upon safe mooring, tiny wooden crane arms pivot toward the deck, cargo crates hop neatly ashore in 3 snappy beats (`pop-pop-pop!`), and a warm marimba triad resolves in key with the ambient ocean soundscape.
