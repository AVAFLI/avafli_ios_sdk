//
//  AvafliV2DrawerSizingTests.swift
//  AvafliSDKTests
//
//  3.3.11: ONE drawer height rule for every screen — content-sized up to the
//  cap — with the winner claim flow and the legal sheet as the two fixed
//  exceptions; the layout key the height glide animates on; and the screens
//  that newly report their natural height (skeleton, email form, code screen).
//

import XCTest
import SwiftUI
@testable import AvafliSDK

final class AvafliV2DrawerSizingTests: XCTestCase {

    private typealias State = AvafliExperienceViewModel.State

    private func claimBlock() throws -> PrizeClaimBlock {
        let json = """
        {"status": "pending", "giveawayId": "gw_1", "prizeDescription": "Cash Prize", "prizeValue": 1000}
        """.data(using: .utf8)!
        return try JSONDecoder().decode(PrizeClaimBlock.self, from: json)
    }

    private var streak: State {
        .streak(StreakState(currentDay: 2, totalEntriesEarned: 30), 20, [10, 20, 30])
    }

    // MARK: - The rule

    func testEveryOrdinaryScreenIsContentSized() {
        let screens: [State] = [
            .loading, .noActiveGiveaway, .emailCapture, .codeEntry(email: "a@b.co"),
            .emailVerification, .adoptionReentry, streak, .howItWorks,
            .error(.geoBlocked), .error(.authenticationRequired),
            .error(.network(URLError(.notConnectedToInternet))), .error(.serviceUnavailable),
        ]
        for state in screens {
            XCTAssertTrue(
                AvafliV2DrawerSizing.isContentSized(state: state, legalSheetPresented: false),
                "\(AvafliV2DrawerSizing.layoutKey(state: state, legalSheetPresented: false)) should be content-sized"
            )
        }
    }

    func testWinnerClaimFlowKeepsTheFixedDrawer() throws {
        let state = State.winnerClaim(try claimBlock())
        XCTAssertFalse(AvafliV2DrawerSizing.isContentSized(state: state, legalSheetPresented: false))
    }

    func testLegalSheetOverTheDrawerKeepsTheFixedDrawer() {
        for state in [State.emailCapture, streak, .howItWorks, .codeEntry(email: "a@b.co")] {
            XCTAssertFalse(AvafliV2DrawerSizing.isContentSized(state: state, legalSheetPresented: true))
        }
    }

    func testStatusFloorIsACredibleDrawer() {
        XCTAssertEqual(AvafliV2DrawerSizing.statusFloor, 300)
    }

    // MARK: - The layout key the height glide animates on

    func testLayoutKeyChangesBetweenScreens() {
        let keys = [
            State.loading, .noActiveGiveaway, .emailCapture, .codeEntry(email: "a@b.co"),
            .emailVerification, .adoptionReentry, streak, .howItWorks,
            .error(.geoBlocked), .error(.authenticationRequired),
            .error(.network(URLError(.notConnectedToInternet))), .error(.serviceUnavailable),
        ].map { AvafliV2DrawerSizing.layoutKey(state: $0, legalSheetPresented: false) }
        XCTAssertEqual(Set(keys).count, keys.count, "every screen gets its own key: \(keys)")
    }

    /// In-screen updates (the typed email, the streak numbers after the claim
    /// lands) must NOT re-trigger the glide: the key is by screen, not value.
    func testLayoutKeyIgnoresAssociatedValues() {
        XCTAssertEqual(
            AvafliV2DrawerSizing.layoutKey(state: .codeEntry(email: "a@b.co"), legalSheetPresented: false),
            AvafliV2DrawerSizing.layoutKey(state: .codeEntry(email: "x@y.io"), legalSheetPresented: false)
        )
        XCTAssertEqual(
            AvafliV2DrawerSizing.layoutKey(state: streak, legalSheetPresented: false),
            AvafliV2DrawerSizing.layoutKey(
                state: .streak(StreakState(currentDay: 9, totalEntriesEarned: 900), 70, [10]),
                legalSheetPresented: false
            )
        )
    }

    func testLayoutKeyTracksTheLegalSheet() {
        let down = AvafliV2DrawerSizing.layoutKey(state: .emailCapture, legalSheetPresented: false)
        let up = AvafliV2DrawerSizing.layoutKey(state: .emailCapture, legalSheetPresented: true)
        XCTAssertNotEqual(down, up)
    }

    // MARK: - Screens reporting their natural height

    /// Ideal height of `view` under the drawer's cap layout. No window: a pure
    /// layout query, the same probe AvafliV2DashboardSizingTests uses.
    @available(iOS 16.0, *)
    private func idealHeight<V: View>(cap: CGFloat, _ view: V) -> CGFloat {
        let host = UIHostingController(rootView: AvafliV2CapHeight(cap: cap) { view })
        host.view.frame = CGRect(x: 0, y: 0, width: 393, height: cap)
        host.view.layoutIfNeeded()
        return host.view.sizeThatFits(CGSize(width: 393, height: cap)).height
    }

    private var capture: some View {
        AvafliV2CaptureView(
            accent: .blue, logoUrl: nil, rulesUrl: nil, giveaway: nil, isSubmitting: false,
            marketingConsentText: nil, ageGateText: nil, ageGateMinAge: nil, prefilledEmail: nil,
            onSubmit: { _, _, _ in }, onInfo: {}, onClose: {}
        )
    }

    private var codeEntry: some View {
        AvafliV2CodeEntryView(
            accent: .blue, logoUrl: nil, rulesUrl: nil, email: "a@b.co",
            isVerifying: false, errorText: nil,
            onSubmit: { _ in }, onResend: {}, onInfo: {}, onClose: {}
        )
    }

    /// 3.4.0: the "Paste code" line under the field.
    private var codeEntryWithPaste: some View {
        AvafliV2CodeEntryView(
            accent: .blue, logoUrl: nil, rulesUrl: nil, email: "a@b.co",
            isVerifying: false, errorText: nil,
            onSubmit: { _ in }, onResend: {}, onInfo: {}, onClose: {},
            forcesPasteShortcut: true
        )
    }

    /// 3.4.0: the busy state (spinner + CHECKING…, dimmed resend line).
    private var codeEntryBusy: some View {
        AvafliV2CodeEntryView(
            accent: .blue, logoUrl: nil, rulesUrl: nil, email: "a@b.co",
            isVerifying: true, isResending: false, errorText: nil,
            onSubmit: { _ in }, onResend: {}, onInfo: {}, onClose: {}
        )
    }

    func testEmailCaptureIsContentSizedOnATallScreen() throws {
        guard #available(iOS 16.0, *) else { throw XCTSkip("content-sized drawer is iOS 16+") }
        let h = idealHeight(cap: 1200, capture)
        XCTAssertLessThan(h, 1000, "content-sized, not the cap")
        XCTAssertGreaterThan(h, 450, "header, titles, prize strip, form, pill and legal lines")
    }

    func testEmailCaptureTakesTheCapOnAShortScreen() throws {
        guard #available(iOS 16.0, *) else { throw XCTSkip("content-sized drawer is iOS 16+") }
        XCTAssertEqual(idealHeight(cap: 400, capture), 400, accuracy: 1)
    }

    func testCodeScreenIsContentSizedOnATallScreen() throws {
        guard #available(iOS 16.0, *) else { throw XCTSkip("content-sized drawer is iOS 16+") }
        let h = idealHeight(cap: 1200, codeEntry)
        XCTAssertLessThan(h, 900, "content-sized, not the cap — no void under Send a new code")
        XCTAssertGreaterThan(h, 350, "header, headline, field, VERIFY, resend and legal lines")
    }

    /// 3.4.0: the paste shortcut adds one small line and the screen stays
    /// content-sized (no void), a little taller than without it.
    func testCodeScreenWithPasteShortcutIsContentSized() throws {
        guard #available(iOS 16.0, *) else { throw XCTSkip("content-sized drawer is iOS 16+") }
        let plain = idealHeight(cap: 1200, codeEntry)
        let withPaste = idealHeight(cap: 1200, codeEntryWithPaste)
        XCTAssertLessThan(withPaste, 900, "content-sized, not the cap")
        XCTAssertGreaterThan(withPaste, plain, "the Paste code line takes room")
        XCTAssertLessThan(withPaste - plain, 60, "one small line, not a block")
    }

    /// 3.4.0: the busy pill (spinner + CHECKING…) keeps the pill's height.
    func testCodeScreenBusyKeepsItsHeight() throws {
        guard #available(iOS 16.0, *) else { throw XCTSkip("content-sized drawer is iOS 16+") }
        XCTAssertEqual(idealHeight(cap: 1200, codeEntryBusy), idealHeight(cap: 1200, codeEntry), accuracy: 1)
    }

    func testCodeScreenTakesTheCapOnAShortScreen() throws {
        guard #available(iOS 16.0, *) else { throw XCTSkip("content-sized drawer is iOS 16+") }
        XCTAssertEqual(idealHeight(cap: 300, codeEntry), 300, accuracy: 1)
    }

    func testLoadingSkeletonIsContentSized() throws {
        guard #available(iOS 16.0, *) else { throw XCTSkip("content-sized drawer is iOS 16+") }
        let h = idealHeight(cap: 1200, AvafliV2LoadingView())
        XCTAssertLessThan(h, 900, "content-sized, not the cap")
        XCTAssertGreaterThan(h, 450, "header, card, rail, come-back bar and pill blocks")
    }

    func testHowItWorksIsContentSized() throws {
        guard #available(iOS 16.0, *) else { throw XCTSkip("content-sized drawer is iOS 16+") }
        let view = AvafliV2HowItWorksView(accent: .blue, logoUrl: nil, day1Entries: 10, onDone: {}, onClose: {})
        let h = idealHeight(cap: 1200, view)
        XCTAssertLessThan(h, 1000)
        XCTAssertGreaterThan(h, 400)
        XCTAssertEqual(idealHeight(cap: 420, view), 420, accuracy: 1)
    }

    /// With the keyboard inset applied, the input screens grow towards the cap
    /// (so the field, checkboxes and pill clear the keys) and never past it.
    func testKeyboardInsetGrowsTheEmailFormTowardsTheCapOnly() throws {
        guard #available(iOS 16.0, *) else { throw XCTSkip("content-sized drawer is iOS 16+") }
        let rest = idealHeight(cap: 1200, capture)
        let withKeys = idealHeight(cap: 1200, capture.padding(.bottom, 336))
        XCTAssertEqual(withKeys, rest + 336, accuracy: 1)
        XCTAssertEqual(idealHeight(cap: rest + 100, capture.padding(.bottom, 336)), rest + 100, accuracy: 1)
    }
}
