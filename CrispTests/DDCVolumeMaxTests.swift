import XCTest

/// Headless tests for the speaker volume maximum from a VCP 0x62 reply. `DDCVolumeMax`
/// compiles directly into this test target, so no `@testable import Crisp` is needed.
final class DDCVolumeMaxTests: XCTestCase {

    /// The Dell S2725DSM replies 0xFF64 for a range of 0 to 100 (#162).
    func testFilledHighByteIsIgnored() {
        XCTAssertEqual(DDCVolumeMax.from(0xFF64), 100)
    }

    /// A plain reply is kept as it is, whatever range the monitor has.
    func testPlainMaximumIsKept() {
        XCTAssertEqual(DDCVolumeMax.from(100), 100)
        XCTAssertEqual(DDCVolumeMax.from(30), 30)
    }

    /// A low byte of 0 would scale every write to 0, which is mute.
    func testZeroLowByteFallsBackToOneHundred() {
        XCTAssertEqual(DDCVolumeMax.from(0xFF00), 100)
    }

    /// Fine volume moves one DDC level on a 0...100 monitor, not the 1.5625% quarter-stop grid.
    func testFineVolumeStepMovesOneDDCLevel() {
        var percent = 9.0
        for expected in [10.0, 11.0, 12.0, 13.0] {
            percent = VolumeSteps.fineNextPercent(from: percent, max: 100, up: true)
            XCTAssertEqual(percent, expected, accuracy: 0.0001)
        }
        XCTAssertEqual(VolumeSteps.fineNextPercent(from: 9.0, max: 100, up: false), 8.0, accuracy: 0.0001)
    }

    /// A rounded readback between two raw levels snaps to one and moves one level from there.
    func testFineVolumeStepSnapsRoundedReadback() {
        XCTAssertEqual(VolumeSteps.fineNextPercent(from: 9.375, max: 100, up: true), 10.0, accuracy: 0.0001)
        XCTAssertEqual(VolumeSteps.fineNextPercent(from: 9.375, max: 100, up: false), 8.0, accuracy: 0.0001)
    }

    /// Monitors with a larger DDC range still move one raw level per fine press.
    func testFineVolumeStepUsesRawRange() {
        let up = VolumeSteps.fineNextPercent(from: 50.0, max: 255, up: true)
        XCTAssertEqual(up, 129.0 / 255.0 * 100.0, accuracy: 0.0001)
        let down = VolumeSteps.fineNextPercent(from: 50.0, max: 255, up: false)
        XCTAssertEqual(down, 127.0 / 255.0 * 100.0, accuracy: 0.0001)
    }

    /// Fine steps clamp at mute and maximum.
    func testFineVolumeStepClampsAtEnds() {
        XCTAssertEqual(VolumeSteps.fineNextPercent(from: 0, max: 100, up: false), 0, accuracy: 0.0001)
        XCTAssertEqual(VolumeSteps.fineNextPercent(from: 100, max: 100, up: true), 100, accuracy: 0.0001)
    }
}
