//
//  AvafliV2DashboardSizingTests.swift
//  AvafliSDKTests
//
//  3.3.4: the dashboard is content-sized — header + card + rail + come-back bar
//  + pinned footer — and shrinks (scrolls) under a shorter cap, footer pinned.
//

import XCTest
import SwiftUI
@testable import AvafliSDK

final class AvafliV2DashboardSizingTests: XCTestCase {
    private func dashboard() -> some View {
        AvafliV2DashboardView(
            accent: .blue, logoUrl: nil, rulesUrl: nil, giveaway: nil,
            streakDay: 2, totalEntries: 1870, entriesToday: 20,
            ladder: [10, 20, 30, 40, 50, 60, 70], claimedToday: true,
            onInfo: {}, onClose: {}
        )
    }

    /// Ideal height of the dashboard when the drawer proposes `cap` (what the
    /// root's `.frame(maxHeight: cap)` does). No window: a pure layout query.
    @available(iOS 16.0, *)
    private func idealHeight(cap: CGFloat) -> CGFloat {
        let host = UIHostingController(rootView: AvafliV2CapHeight(cap: cap) { dashboard() })
        host.view.frame = CGRect(x: 0, y: 0, width: 393, height: cap)
        host.view.layoutIfNeeded()
        let h = host.view.sizeThatFits(CGSize(width: 393, height: cap)).height
        print("[sizing] cap=\(cap) ideal=\(h)")
        return h
    }

    func testTallScreenIsContentSizedNotTheCap() throws {
        guard #available(iOS 16.0, *) else { throw XCTSkip("content-sized drawer is iOS 16+") }
        let h = idealHeight(cap: 1200)
        XCTAssertLessThan(h, 1000, "content-sized, not the cap")
        XCTAssertGreaterThan(h, 500, "has real content")
    }

    func testShortScreenTakesTheCap() throws {
        guard #available(iOS 16.0, *) else { throw XCTSkip("content-sized drawer is iOS 16+") }
        let h = idealHeight(cap: 520)
        XCTAssertEqual(h, 520, accuracy: 1)
    }
}
