//
//  HapticEngineTests.swift
//  AvafliSDKTests
//
//  3.4.0: which pattern each UI moment asks for, and the one switch
//  (`AvafliConfiguration.hapticsEnabled` → `HapticEngine.isEnabled`) that
//  silences all of them. The engine routes through an injectable sink so the
//  tests see the kind without touching UIKit.
//

import XCTest
@testable import AvafliSDK

final class HapticEngineTests: XCTestCase {

    private var fired: [HapticEngine.Kind] = []
    private var savedSink: ((HapticEngine.Kind) -> Void)!
    private var savedEnabled = true

    override func setUp() {
        super.setUp()
        savedSink = HapticEngine.sink
        savedEnabled = HapticEngine.isEnabled
        fired = []
        HapticEngine.sink = { [weak self] kind in self?.fired.append(kind) }
        HapticEngine.isEnabled = true
    }

    override func tearDown() {
        HapticEngine.sink = savedSink
        HapticEngine.isEnabled = savedEnabled
        super.tearDown()
    }

    // MARK: - Event → kind

    func testButtonTapsAreLight() {
        XCTAssertEqual(HapticEngine.Event.pillTap.kind, .light)
        XCTAssertEqual(HapticEngine.Event.textButtonTap.kind, .light)
        XCTAssertEqual(HapticEngine.Event.iconButtonTap.kind, .light)
    }

    func testCheckboxIsSelection() {
        XCTAssertEqual(HapticEngine.Event.checkboxToggle.kind, .selection)
    }

    func testAcceptedInputIsSuccess() {
        XCTAssertEqual(HapticEngine.Event.emailSubmitted.kind, .success)
        XCTAssertEqual(HapticEngine.Event.codeVerified.kind, .success)
        XCTAssertEqual(HapticEngine.Event.claimFormSubmitted.kind, .success)
    }

    func testWrongCodeOrFailedSubmitIsError() {
        XCTAssertEqual(HapticEngine.Event.inputError.kind, .error)
    }

    func testDailyClaimIsTheCelebrationPattern() {
        XCTAssertEqual(HapticEngine.Event.dailyClaimCelebration.kind, .celebrate)
    }

    func testDashboardRevealIsMedium() {
        XCTAssertEqual(HapticEngine.Event.dashboardReveal.kind, .medium)
    }

    // MARK: - Dashboard reveal: once per drawer open

    private typealias VM = AvafliExperienceViewModel

    func testDashboardRevealPlaysOnTheFirstMountWithNothingPending() {
        XCTAssertTrue(VM.playsDashboardRevealHaptic(alreadyPlayed: false, pendingReveal: false, revealed: false))
    }

    func testDashboardRevealIsSilentOnceItHasPlayedThisOpen() {
        // Back from how-it-works, the legal sheet or the claim flow.
        XCTAssertFalse(VM.playsDashboardRevealHaptic(alreadyPlayed: true, pendingReveal: false, revealed: false))
        XCTAssertFalse(VM.playsDashboardRevealHaptic(alreadyPlayed: true, pendingReveal: true, revealed: true))
    }

    func testDashboardRevealYieldsToAStagedCelebration() {
        XCTAssertFalse(VM.playsDashboardRevealHaptic(alreadyPlayed: false, pendingReveal: true, revealed: false))
    }

    func testDashboardRevealAfterARevealedCelebrationOnlyIfNotYetPlayed() {
        // revealClaim() marks the moment played, so this combination is only
        // reachable in theory; the rule still answers consistently.
        XCTAssertTrue(VM.playsDashboardRevealHaptic(alreadyPlayed: false, pendingReveal: true, revealed: true))
    }

    // MARK: - Routing

    func testPlaySendsTheEventsKindToTheSink() {
        HapticEngine.play(.pillTap)
        HapticEngine.play(.checkboxToggle)
        HapticEngine.play(.codeVerified)
        HapticEngine.play(.inputError)
        HapticEngine.play(.dailyClaimCelebration)
        XCTAssertEqual(fired, [.light, .selection, .success, .error, .celebrate])
    }

    func testDirectKindsRouteThroughTheSameSink() {
        HapticEngine.light()
        HapticEngine.medium()
        HapticEngine.heavy()
        HapticEngine.selection()
        HapticEngine.success()
        HapticEngine.warning()
        HapticEngine.error()
        HapticEngine.celebrate()
        XCTAssertEqual(fired, [.light, .medium, .heavy, .selection, .success, .warning, .error, .celebrate])
    }

    // MARK: - The switch

    func testDisabledSilencesEveryEvent() {
        HapticEngine.isEnabled = false
        for event in HapticEngine.Event.allCases {
            HapticEngine.play(event)
        }
        HapticEngine.celebrate()
        HapticEngine.light()
        XCTAssertTrue(fired.isEmpty, "hapticsEnabled == false must reach the sink with nothing")
    }

    func testReEnablingResumes() {
        HapticEngine.isEnabled = false
        HapticEngine.play(.pillTap)
        HapticEngine.isEnabled = true
        HapticEngine.play(.pillTap)
        XCTAssertEqual(fired, [.light])
    }

    func testConfigurationDefaultsHapticsOn() {
        let config = AvafliConfiguration(apiKey: "avafli_test_x", bundleId: "com.example.app", user: .guest)
        XCTAssertTrue(config.hapticsEnabled)
    }

    func testConfigurationCanTurnHapticsOff() {
        let config = AvafliConfiguration(
            apiKey: "avafli_test_x", bundleId: "com.example.app", user: .guest, hapticsEnabled: false
        )
        XCTAssertFalse(config.hapticsEnabled)
    }

    /// `Avafli.configure` copies the flag onto the engine. Both ways.
    func testConfigurePlumbsTheFlagOntoTheEngine() {
        Avafli.configure(AvafliConfiguration(
            apiKey: "avafli_test_x", bundleId: "com.example.app", user: .guest, hapticsEnabled: false
        ))
        XCTAssertFalse(HapticEngine.isEnabled)
        HapticEngine.play(.pillTap)
        XCTAssertTrue(fired.isEmpty)

        Avafli.configure(AvafliConfiguration(
            apiKey: "avafli_test_x", bundleId: "com.example.app", user: .guest
        ))
        XCTAssertTrue(HapticEngine.isEnabled)
        HapticEngine.play(.pillTap)
        XCTAssertEqual(fired, [.light])
    }
}
