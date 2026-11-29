import CoreGraphics
import Testing
@testable import qNOTESCore

@Suite struct MenuAnchorTests {
    /// Valeurs relevées le 29/11/2026 : icône affichée vers x = 2326, fenêtre restée à x = 3409.
    private let stale = CGRect(x: 3409, y: 1413, width: 24, height: 24)
    private let click = CGPoint(x: 2326, y: 1425)

    @Test func clickInsideKnownRectKeepsIt() {
        var anchor = MenuAnchor()
        #expect(anchor.resolve(known: stale, click: CGPoint(x: 3420, y: 1425), barBottom: 1410) == stale)
    }

    @Test func clickFarFromKnownRectFollowsPointer() {
        var anchor = MenuAnchor()
        #expect(anchor.resolve(known: stale, click: click, barBottom: 1410) == CGRect(x: 2314, y: 1410, width: 24, height: 24))
    }

    @Test func openingWithoutClickReusesLastCorrection() {
        var anchor = MenuAnchor()
        let real = anchor.resolve(known: stale, click: click, barBottom: 1410)
        #expect(anchor.resolve(known: stale, click: nil, barBottom: 1410) == real)
    }

    @Test func correctionIsDroppedWhenIconMovesAgain() {
        var anchor = MenuAnchor()
        _ = anchor.resolve(known: stale, click: click, barBottom: 1410)
        let moved = CGRect(x: 4000, y: 1700, width: 24, height: 24)
        #expect(anchor.resolve(known: moved, click: nil, barBottom: 1700) == moved)
    }
}
