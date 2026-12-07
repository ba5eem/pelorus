# Pelorus by Cyclebyte

**The ocean is your playground.**

**Free · No ads · No tracking · 100% Offline · Open Source (MIT)**

[![Build & Test Pelorus (iOS & iPadOS)](https://github.com/ba5eem/pelorus/actions/workflows/ios-ci.yml/badge.svg)](https://github.com/ba5eem/pelorus/actions/workflows/ios-ci.yml)

`Pelorus` is a native **iPhone & iPad** maritime adventure, discovery, strategy, and telemetry game built in pure Swift, SwiftUI, SceneKit, ARKit, and procedural CoreAudio—growing directly out of Baseem Missaghi's original 2018 [`AIS-to-AR` (`logreader`)](https://github.com/ba5eem/aisToAR) hardware project in Honolulu, Hawaiʻi.

It is designed as *a game that happens to contain a sophisticated maritime simulation*—something a 5-year-old can explore joyfully in **Icon-Only Mode**, a teenager can compete on in **Harbor Master** and **Offline Daily Challenges**, and an engineer can master in **Command Center**.

---

## Core Pillars

### 1. Four Ways to Play (One Deterministic Engine)
- **Explorer:** Peaceful discovery of ships, whales, dolphins, sea turtles, and historic shipwrecks. Sound ship horns, unlock your 3D Maritime Encyclopedia, and play with zero timers or failure conditions.
- **Coast Guard:** Rescue disabled boats drifting toward rocky headlands in thunderstorms (*The Perfect Storm*) or reunite a lost baby humpback calf with its mother (*Finding Mama*).
- **Harbor Master:** *Mini Motorways* on water—route arriving container giants, fast ferries, tankers, and research vessels to matching piers while CPA/TCPA collision warnings keep busy channels flowing.
- **Command Center:** Authentic ITU-R M.1371 168-bit `!AIVDM` radio telemetry, `dAISy` checksum verification, 3-mile clutter filters, 14-shard ITU country lookup, and ghost-contact unmasking (*The Ghost Ship*).

### 2. Three Live Perspectives (AR Optional, Never Required)
- **Classic:** Elevated *Monument Valley* / *Townscaper* 3D diorama with touch orbit, pan, and zoom—works anywhere without camera permissions (including Xcode Simulator).
- **Tower 360°:** First-person lookout view from atop the harbor control tower.
- **Tabletop AR (`ARKit`):** Places the entire living 3D harbor onto your living-room floor or coffee table (`~1.05m` miniature world) so you and your family can walk around ships and follow rescues up close.

### 3. Six Worlds, 30 Collectible Ships & Endless Sandbox
- **6 Stylized Harbors:** Honolulu, Cebu, Rotterdam, Antarctica, Norway, and Singapore.
- **30-Vessel 3D Encyclopedia:** Common, Rare, Legendary, and Mystery vessels—each with a rotatable 3D turntable, authentic synthesized horn, kid-friendly summary, and maritime/AIS engineering notes.
- **20 Story Missions + Offline Daily Challenge:** Deterministic `SplitMix64` calendar-date seeding generates the exact same daily harbor challenge on every device worldwide with zero internet.
- **Endless Sandbox & Family Mode:** Local on-device profiles, **Kids Non-Reader Icon Mode**, and savable custom weather/traffic/wildlife scenarios.

---

## Project Structure

```text
pelorus-ios/
├── Pelorus.xcodeproj            # Universal iPhone & iPad Xcode 15/16+ project (iOS 17.0+)
├── PelorusApp/                  # App entry (@main), Info.plist, and 1024x1024 AppIcon
├── Packages/PelorusKit/         # Local Swift Package
│   ├── Sources/PelorusCore/     # Pure deterministic Swift simulation, Mercator/ENU/CPA math, !AIVDM codec, catalogs
│   ├── Sources/PelorusUI/       # SwiftUI views, 3D procedural SceneKit meshes, ARKit tabletop, procedural audio
│   └── Tests/PelorusCoreTests/  # XCTest suite for 2018 math parity, !AIVDM round-trip, CPA, and simulation ticks
├── LICENSE                      # MIT License
└── PRIVACY.md                   # Zero-tracking, zero-ads, 100% offline guarantee
```

---

## Running & Testing in Xcode on macOS

1. Open `Pelorus.xcodeproj` in **Xcode 15.4 or Xcode 16+**.
2. Select the **`Pelorus`** scheme and choose:
   - Any **iPhone** or **iPad Simulator** (no Apple Developer signing required—press **`⌘R`** to run immediately, or **`⌘U`** to run `PelorusCoreTests`!).
   - Your physical **iPhone** or **iPad** (in *Project → Pelorus target → Signing & Capabilities*, select your Team to test **Tabletop AR** on your living-room floor or coffee table!).

---

## Cyclebyte Open-Source Pledge

Like every project under **Cyclebyte**, Pelorus is **Free, Ad-Free, Zero-Tracking, 100% Offline, and Open Source** ([MIT License](./LICENSE)).
