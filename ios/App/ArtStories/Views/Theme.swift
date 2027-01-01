import SwiftUI

extension Color {
    /// The Art Stories brand red (#DF0302), matching the web app.
    static let brand = Color(red: 0xDF / 255, green: 0x03 / 255, blue: 0x02 / 255)

    /// Build a color from a hex string like "#978b86" (used for poster
    /// placeholders derived from each artwork's dominant color).
    init?(hex: String?) {
        guard var hex else { return nil }
        hex = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        guard hex.count == 6, let value = UInt32(hex, radix: 16) else { return nil }
        self.init(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}
