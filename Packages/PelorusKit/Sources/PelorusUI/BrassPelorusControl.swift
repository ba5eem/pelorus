import SwiftUI
import PelorusCore

/// Machined satin-brass diegetic Pelorus sighting bezel nestled in the one-handed portrait thumb arc.
/// Scrubbing left/right rotates the golden optical-AIS beam across sea fog with 5° Core Haptics detents.
public struct BrassPelorusControl: View {
    @ObservedObject var model: PelorusAppModel
    @State private var dragStartBearing: Double?

    public init(model: PelorusAppModel) {
        self.model = model
    }

    private var kidsMode: Bool {
        model.activeProfile.kidsIconOnlyMode
    }

    public var body: some View {
        VStack(spacing: 4) {
            // Subtle engraved AIS lock indicator when the golden beam catches a contact in fog
            if let callsign = model.pelorus.lockedVesselCallsign, !kidsMode {
                HStack(spacing: 6) {
                    Image(systemName: model.pelorus.lockedSignalIsGhost ? "waveform.slash" : "dot.radiowaves.right")
                        .font(.caption2.weight(.bold))
                    Text(model.pelorus.lockedSignalIsGhost ? "MULTIPATH GHOST (*FF)" : "\(callsign) · AIS OK")
                        .font(.system(.caption2, design: .monospaced).weight(.bold))
                }
                .foregroundStyle(model.pelorus.lockedSignalIsGhost ? PelorusTheme.signalVermilion : PelorusTheme.warmSand)
                .padding(.horizontal, 10)
                .padding(.vertical, 3)
                .background(PelorusTheme.abyssInk.opacity(0.82), in: Capsule())
                .transition(.opacity)
            }

            ZStack {
                // Brushed brass housing capsule
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.24, green: 0.19, blue: 0.11).opacity(0.92),
                                Color(red: 0.12, green: 0.10, blue: 0.07).opacity(0.95)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        Capsule()
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        PelorusTheme.signalBrass.opacity(0.95),
                                        Color(red: 0.48, green: 0.35, blue: 0.14).opacity(0.85)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 1.8
                            )
                    )

                // Engraved compass degree dial
                Canvas { context, size in
                    let midX = size.width * 0.5
                    let bearing = model.pelorus.bearingDegrees
                    let pixelsPerDegree: CGFloat = 2.5

                    // Draw ticks within +-45° of current Pelorus sight bearing
                    let centerDeg = Int(bearing.rounded())
                    for offset in -46...46 {
                        let deg = ((centerDeg + offset) % 360 + 360) % 360
                        guard deg % 5 == 0 else { continue }
                        let delta = Double(centerDeg + offset) - bearing
                        let x = midX + CGFloat(delta) * pixelsPerDegree
                        guard x > 14 && x < size.width - 14 else { continue }

                        let edgeFade = max(0.15, 1.0 - abs(x - midX) / (size.width * 0.48))
                        let isCardinal = (deg % 90 == 0)
                        let isMajor = (deg % 15 == 0)
                        let tickH: CGFloat = isCardinal ? 15.0 : (isMajor ? 10.5 : 6.0)
                        let yTop: CGFloat = size.height - tickH - 6.0

                        var path = Path()
                        path.move(to: CGPoint(x: x, y: yTop))
                        path.addLine(to: CGPoint(x: x, y: yTop + tickH))
                        context.stroke(
                            path,
                            with: .color(PelorusTheme.signalBrass.opacity(edgeFade * (isMajor ? 0.95 : 0.55))),
                            lineWidth: isCardinal ? 2.0 : 1.1
                        )

                        if isCardinal {
                            let label: String
                            switch deg {
                            case 0: label = "N"
                            case 90: label = "E"
                            case 180: label = "S"
                            default: label = "W"
                            }
                            context.draw(
                                Text(label)
                                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                                    .foregroundStyle(PelorusTheme.warmSand.opacity(edgeFade)),
                                at: CGPoint(x: x, y: 12)
                            )
                        }
                    }

                    // Center Golden Lubber Sight Triangle
                    var lubber = Path()
                    lubber.move(to: CGPoint(x: midX, y: size.height - 4))
                    lubber.addLine(to: CGPoint(x: midX - 5, y: size.height - 12))
                    lubber.addLine(to: CGPoint(x: midX + 5, y: size.height - 12))
                    lubber.closeSubpath()
                    context.fill(lubber, with: .color(PelorusTheme.signalVermilion))
                }
                .clipShape(Capsule())

                // Center bearing degree engraving
                if !kidsMode {
                    HStack {
                        Image(systemName: "location.north.line.fill")
                            .font(.caption2)
                            .foregroundStyle(PelorusTheme.signalBrass.opacity(0.8))
                        Spacer()
                        Text(String(format: "%03d°", Int(model.pelorus.bearingDegrees.rounded()) % 360))
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(PelorusTheme.signalBrass)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(Color.black.opacity(0.38), in: Capsule())
                    }
                    .padding(.horizontal, 12)
                    .offset(y: -9)
                }
            }
            .frame(width: 204, height: 48)
            .contentShape(Capsule())
            .gesture(
                DragGesture(minimumDistance: 1)
                    .onChanged { value in
                        if dragStartBearing == nil {
                            dragStartBearing = model.pelorus.bearingDegrees
                        }
                        let base = dragStartBearing ?? model.pelorus.bearingDegrees
                        // Natural direct-dial feel: dragging thumb right sweeps Pelorus beam clockwise!
                        let deltaDeg = Double(value.translation.width) * 0.48
                        model.scrubBrassPelorus(toBearingDegrees: base + deltaDeg, activelySweeping: true)
                    }
                    .onEnded { _ in
                        dragStartBearing = nil
                        model.scrubBrassPelorus(toBearingDegrees: model.pelorus.bearingDegrees, activelySweeping: false)
                    }
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Brass Pelorus Fog Sighting Ring")
            .accessibilityValue("\(Int(model.pelorus.bearingDegrees.rounded())) degrees")
            .accessibilityAdjustableAction { direction in
                let step = direction == .increment ? 15.0 : -15.0
                model.scrubBrassPelorus(toBearingDegrees: model.pelorus.bearingDegrees + step, activelySweeping: true)
            }
        }
    }
}
