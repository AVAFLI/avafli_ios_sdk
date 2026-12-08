//
//  AvafliV2CodeEntryTests.swift
//  AvafliSDKTests
//
//  3.4.0: the code screen's pure rules — what counts as a code on the
//  clipboard, how typed / pasted text becomes six digits, and which controls
//  are live while a check or a resend is in flight.
//

import XCTest
@testable import AvafliSDK

final class AvafliV2CodeEntryTests: XCTestCase {

    // MARK: - Clipboard extraction

    func testBareSixDigits() {
        XCTAssertEqual(AvafliV2CodeEntry.extractCode(from: "482913"), "482913")
    }

    func testSixDigitRunInsideText() {
        XCTAssertEqual(AvafliV2CodeEntry.extractCode(from: "Your Avafli code is 482913. It expires in 10 minutes."), "482913")
    }

    func testSpacedAndDashedGroups() {
        XCTAssertEqual(AvafliV2CodeEntry.extractCode(from: "482 913"), "482913")
        XCTAssertEqual(AvafliV2CodeEntry.extractCode(from: "482-913"), "482913")
        XCTAssertEqual(AvafliV2CodeEntry.extractCode(from: " 48 29 13 "), "482913")
    }

    func testSurroundingWhitespaceAndNewlines() {
        XCTAssertEqual(AvafliV2CodeEntry.extractCode(from: "\n482913\n"), "482913")
    }

    func testFirstSixDigitRunWins() {
        XCTAssertEqual(AvafliV2CodeEntry.extractCode(from: "code 111111 then 222222"), "111111")
    }

    func testSixDigitRunBeatsOtherNumbers() {
        // "10 minutes" and the year are not codes; the six-digit run is.
        XCTAssertEqual(AvafliV2CodeEntry.extractCode(from: "2026: 10 minutes to use 482913"), "482913")
    }

    func testPhoneNumberIsNotACode() {
        XCTAssertNil(AvafliV2CodeEntry.extractCode(from: "5551234567"))
        XCTAssertNil(AvafliV2CodeEntry.extractCode(from: "(555) 123-4567"))
    }

    func testTooFewDigitsIsNotACode() {
        XCTAssertNil(AvafliV2CodeEntry.extractCode(from: "48291"))
        XCTAssertNil(AvafliV2CodeEntry.extractCode(from: "12 34"))
    }

    func testNoDigitsIsNotACode() {
        XCTAssertNil(AvafliV2CodeEntry.extractCode(from: ""))
        XCTAssertNil(AvafliV2CodeEntry.extractCode(from: "hello there"))
    }

    func testSevenDigitsIsNotACode() {
        XCTAssertNil(AvafliV2CodeEntry.extractCode(from: "4829137"))
        XCTAssertNil(AvafliV2CodeEntry.extractCode(from: "482 9137"))
    }

    // MARK: - Typed / pasted into the field

    func testTypedDigitsPassThrough() {
        XCTAssertEqual(AvafliV2CodeEntry.normalizeTyped("482913"), "482913")
        XCTAssertEqual(AvafliV2CodeEntry.normalizeTyped("4829"), "4829")
    }

    func testPastedSpacedCodeBecomesSixDigits() {
        XCTAssertEqual(AvafliV2CodeEntry.normalizeTyped("123 456"), "123456")
        XCTAssertEqual(AvafliV2CodeEntry.normalizeTyped("123-456"), "123456")
    }

    func testTypedIsCappedAtSixDigits() {
        XCTAssertEqual(AvafliV2CodeEntry.normalizeTyped("1234567"), "123456")
    }

    func testNonDigitsAreDropped() {
        XCTAssertEqual(AvafliV2CodeEntry.normalizeTyped("a1b2c3"), "123")
        XCTAssertEqual(AvafliV2CodeEntry.normalizeTyped(""), "")
    }

    // MARK: - Busy state

    func testIdleEverythingIsLive() {
        let s = AvafliV2CodeEntry.BusyState.resolve(isVerifying: false, isResending: false)
        XCTAssertFalse(s.verifyBusy)
        XCTAssertTrue(s.fieldAcceptsInput)
        XCTAssertFalse(s.resendDisabled)
    }

    func testVerifyingDimsThePillHoldsTheFieldAndTheResend() {
        let s = AvafliV2CodeEntry.BusyState.resolve(isVerifying: true, isResending: false)
        XCTAssertTrue(s.verifyBusy)
        XCTAssertFalse(s.fieldAcceptsInput)
        XCTAssertTrue(s.resendDisabled)
    }

    func testResendingDimsOnlyTheResendLine() {
        let s = AvafliV2CodeEntry.BusyState.resolve(isVerifying: false, isResending: true)
        XCTAssertFalse(s.verifyBusy, "a resend must not put VERIFY into its busy state")
        XCTAssertTrue(s.fieldAcceptsInput, "the person can keep typing the fresh code")
        XCTAssertTrue(s.resendDisabled)
    }

    func testClipboardNoteIsBrief() {
        XCTAssertEqual(AvafliV2CodeEntryView.clipboardNoteDuration, 2.5, accuracy: 0.01)
    }

    // MARK: - Strings

    func testBusyPillCopy() {
        XCTAssertEqual(AvafliV2Strings.codeChecking, "CHECKING…")
        XCTAssertEqual(AvafliV2Strings.pasteCode, "Paste code")
        XCTAssertEqual(AvafliV2Strings.noCodeOnClipboard, "No code on the clipboard")
    }

    /// The pill dims to the same value the disabled pills elsewhere use.
    func testBusyPillDimsLikeADisabledPill() {
        XCTAssertEqual(AvafliV2PillButton.disabledOpacity, 0.5, accuracy: 0.001)
    }
}
