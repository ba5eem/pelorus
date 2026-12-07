import SwiftUI
import UIKit
import PelorusCore

public enum PelorusTheme {
    // Creative Direction C: Painted Coastal Storybook Diorama (Okabe-Ito CVD-Safe Palette)
    public static let abyssInk = Color(red: 0.05, green: 0.14, blue: 0.23)
    public static let panelGlass = Color(red: 0.07, green: 0.17, blue: 0.27).opacity(0.82)
    public static let warmSand = Color(red: 0.97, green: 0.95, blue: 0.90)
    public static let mutedMist = Color(red: 0.72, green: 0.80, blue: 0.86)

    // Salt-Worn Canvas & Parchment Illustrated Logbook Palette (>13:1 AAA Contrast)
    public static let logbookParchment = Color(red: 0.969, green: 0.949, blue: 0.906)
    public static let logbookCardCream = Color(red: 0.945, green: 0.918, blue: 0.859)
    public static let logbookNavyInk = Color(red: 0.071, green: 0.137, blue: 0.204)
    public static let logbookMutedSlate = Color(red: 0.255, green: 0.337, blue: 0.412)

    // Semantic Berth & Nautical Instrument Accents
    public static let signalVermilion = Color(red: 0.910, green: 0.325, blue: 0.247) // ● Passenger Coral
    public static let signalBrass = Color(red: 0.831, green: 0.651, blue: 0.290)     // Brushed Nautical Brass
    public static let cargoMarigold = Color(red: 0.949, green: 0.694, blue: 0.204)   // ▲ Cargo Marigold
    public static let signalPelagic = Color(red: 0.298, green: 0.788, blue: 0.941)   // ■ Research Sky Cyan
    public static let signalSeafoam = Color(red: 0.357, green: 0.784, blue: 0.686)   // Reef Aquamarine
    public static let rescueBlaze = Color(red: 1.000, green: 0.420, blue: 0.208)     // ✚ Coast Guard Blaze
    public static let biolumeTeal = Color(red: 0.227, green: 0.949, blue: 0.851)     // Starlight Night Wake

    public static func color(for dock: DockCategory) -> Color {
        switch dock {
        case .passenger: return signalVermilion
        case .cargo: return cargoMarigold
        case .research: return signalPelagic
        case .service: return rescueBlaze
        }
    }

    public static func uiColor(for dock: DockCategory) -> UIColor {
        switch dock {
        case .passenger: return UIColor(red: 0.910, green: 0.325, blue: 0.247, alpha: 1.0)
        case .cargo: return UIColor(red: 0.949, green: 0.694, blue: 0.204, alpha: 1.0)
        case .research: return UIColor(red: 0.298, green: 0.788, blue: 0.941, alpha: 1.0)
        case .service: return UIColor(red: 1.000, green: 0.420, blue: 0.208, alpha: 1.0)
        }
    }

    public static func color(for rarity: VesselRarity) -> Color {
        switch rarity {
        case .common: return Color(red: 0.14, green: 0.48, blue: 0.66)
        case .rare: return Color(red: 0.13, green: 0.56, blue: 0.44)
        case .legendary: return Color(red: 0.74, green: 0.50, blue: 0.12)
        case .mystery: return signalVermilion
        }
    }

    public static func uiColor(_ rgb: RGBColorTriplet, alpha: CGFloat = 1.0) -> UIColor {
        UIColor(red: CGFloat(rgb.r), green: CGFloat(rgb.g), blue: CGFloat(rgb.b), alpha: alpha)
    }
}
