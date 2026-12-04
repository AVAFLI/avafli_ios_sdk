//
//  AvafliV2PrizeArtLayoutTests.swift
//  AvafliSDKTests
//
//  Publisher prize art is shown WHOLE (mirrors web SDK 3.3.3): stats strip
//  above it, the art at 3:1 with nothing over it, the headline in a band below.
//  The bundled default art keeps the 200pt full-bleed overlay card.
//

import XCTest
import SwiftUI
@testable import AvafliSDK

final class AvafliV2PrizeArtLayoutTests: XCTestCase {
    private func height(_ url: String?, width: CGFloat = 331) -> CGFloat {
        let card = AvafliV2PrizeCard(
            accent: .blue, streakDay: 1, totalEntries: 1850,
            prizeImageUrl: url, prizeValue: 300, prizeDescription: "25,000 GEMS"
        )
        let host = UIHostingController(rootView: card.frame(width: width))
        return host.sizeThatFits(in: CGSize(width: width, height: 2000)).height
    }

    func testPublisherArtStacksStripArtAndHeadlineBand() {
        let h = height("https://example.com/prize.png")
        // 46 strip + 331/3 art + a headline band (8 top + title + value + 10 bottom).
        XCTAssertGreaterThan(h, 46 + 331.0 / 3 + 40)
        XCTAssertLessThan(h, 46 + 331.0 / 3 + 110)
    }

    func testDefaultArtKeepsTheFullBleedCard() {
        XCTAssertEqual(height(nil), 200, accuracy: 0.5)
    }
}
