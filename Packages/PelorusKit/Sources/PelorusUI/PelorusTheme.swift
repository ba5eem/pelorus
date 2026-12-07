import SwiftUI
import UIKit
import PelorusCore

public enum PelorusTheme {
    // Monument Valley × Alto's Odyssey × Cyclebyte Maritime Palette
    public static let abyssInk = Color(red: 0.04, green: 0.09, blue: 0.15)
    public static let panelGlass = Color(red: 0.06, green: 0.13, blue: 0.21).opacity(0.84)
    public static let warmSand = Color(red: 0.95, green: 0.93, blue: 0.88)
    public static let mutedMist = Color(red: 0.67, green: 0.75, blue: 0.82)

    public static let signalVermilion = Color(red: 0.88, green: 0.35, blue: 0.23)
    public static let signalBrass = Color(red: 0.82, green: 0.64, blue: 0.31)
    public static let signalPelagic = Color(red: 0.24, green: 0.64, blue: 0.84)
    public static let signalSeafoam = Color(red: 0.20, green: 0.76, blue: 0.56)

    public static func color(for dock: DockCategory) -> Color {
        switch dock {
        case .cargo: return signalBrass
        case .passenger: return signalPelagic
        case .service: return signalVermilion
        case .research: return signalSeafoam
        }
    }

    public static func uiColor(for dock: DockCategory) -> UIColor {
        switch dock {
        case .cargo: return UIColor(red: 0.86, green: 0.66, blue: 0.28, alpha: 1.0)
        case .passenger: return UIColor(red: 0.24, green: 0.66, blue: 0.88, alpha: 1.0)
        case .service: return UIColor(red: 0.90, green: 0.35, blue: 0.24, alpha: 1.0)
        case .research: return UIColor(red: 0.20, green: 0.78, blue: 0.56, alpha: 1.0)
        }
    }

    public static func color(for rarity: VesselRarity) -> Color {
        switch rarity {
        case .common: return signalPelagic
        case .rare: return signalSeafoam
        case .legendary: return signalBrass
        case .mystery: return signalVermilion
        }
    }

    public static func uiColor(_ rgb: RGBColorTriplet, alpha: CGFloat = 1.0) -> UIColor {
        UIColor(red: CGFloat(rgb.r), green: CGFloat(rgb.g), blue: CGFloat(rgb.b), alpha: alpha)
    }
}
