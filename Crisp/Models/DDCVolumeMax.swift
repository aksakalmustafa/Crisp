import Foundation

/// The speaker volume maximum DDC writes scale by: only the low byte of a VCP 0x62 reply. Some
/// firmware fills the high byte wrongly, which would put every level past the top (#162).
enum DDCVolumeMax {
    static func from(_ reported: UInt16) -> UInt16 {
        let low = reported & 0xFF
        // A low byte of 0 would scale every write to mute; 100 is the safe fallback.
        return low == 0 ? 100 : low
    }
}

/// Speaker volume is written as an integer DDC level (0...max, usually 0...100). Fine steps move
/// one raw level, so a 0...100 monitor advances 9 -> 10 -> 11 instead of rounding the brightness
/// quarter-stop grid (1.5625%) to integers and skipping 10 and 12.
enum VolumeSteps {
    /// Fine step from a displayed percentage, clamped to 0...100.
    static func fineNextPercent(from percent: Double, max maximum: UInt16, up: Bool) -> Double {
        let scale = maximum == 0 ? 100.0 : Double(maximum)
        let clamped = min(100.0, max(0.0, percent.isFinite ? percent : 0.0))
        let current = (clamped / 100.0 * scale).rounded()
        let target = min(scale, max(0.0, current + (up ? 1 : -1)))
        return target / scale * 100.0
    }
}
