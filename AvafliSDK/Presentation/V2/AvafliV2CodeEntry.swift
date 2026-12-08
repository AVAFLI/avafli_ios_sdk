//
//  AvafliV2CodeEntry.swift
//  AvafliSDK
//
//  3.4.0: the code screen's rules, kept pure so they are unit-testable —
//  what counts as a code on the clipboard, how typed / pasted text becomes
//  six digits, and which controls are live while a check or a resend is in
//  flight. The view (AvafliV2CodeEntryView) only calls these.
//

import UIKit

enum AvafliV2CodeEntry {
    static let codeLength = 6

    /// Digits only, capped at six — what the field keeps of whatever was
    /// typed or pasted into it ("123 456" → "123456", "1234567" → "123456").
    static func normalizeTyped(_ text: String) -> String {
        String(text.filter(\.isNumber).prefix(codeLength))
    }

    /// The six-digit code in a clipboard string, or nil. First choice: the
    /// first run of exactly six digits ("Your code is 482913." → "482913",
    /// also inside longer text). Fallback: the text with spaces and dashes
    /// removed, when that leaves exactly six digits ("482 913", "482-913").
    /// A longer run (a phone number) or fewer than six digits is not a code.
    static func extractCode(from text: String) -> String? {
        var run = ""
        var runs: [String] = []
        for ch in text {
            if ch.isNumber {
                run.append(ch)
            } else if !run.isEmpty {
                runs.append(run)
                run = ""
            }
        }
        if !run.isEmpty { runs.append(run) }
        if let exact = runs.first(where: { $0.count == codeLength }) {
            return exact
        }
        let joined = text.filter { !$0.isWhitespace && $0 != "-" && $0 != "–" }
        if joined.count == codeLength, joined.allSatisfy(\.isNumber) {
            return joined
        }
        return nil
    }

    /// Which controls are live while the screen is busy.
    struct BusyState: Equatable {
        /// VERIFY is dimmed, shows the spinner and "CHECKING…", ignores taps.
        let verifyBusy: Bool
        /// The field takes typing / pasting.
        let fieldAcceptsInput: Bool
        /// "Send a new code" is dimmed and ignores taps.
        let resendDisabled: Bool

        static func resolve(isVerifying: Bool, isResending: Bool) -> BusyState {
            BusyState(
                verifyBusy: isVerifying,
                fieldAcceptsInput: !isVerifying,
                resendDisabled: isVerifying || isResending
            )
        }
    }

    /// Whether the clipboard holds something worth offering as a code —
    /// WITHOUT reading it (reading triggers the system paste banner).
    /// `hasStrings` is free; `detectPatterns` answers "is there a number in
    /// it" without exposing the text. Completion on the main queue.
    static func clipboardMayHoldCode(
        _ pasteboard: UIPasteboard = .general,
        completion: @escaping (Bool) -> Void
    ) {
        guard pasteboard.hasStrings else {
            completion(false)
            return
        }
        pasteboard.detectPatterns(for: [\.number]) { result in
            let found: Bool
            if case let .success(patterns) = result {
                found = patterns.contains(\.number)
            } else {
                found = false
            }
            DispatchQueue.main.async { completion(found) }
        }
    }
}
