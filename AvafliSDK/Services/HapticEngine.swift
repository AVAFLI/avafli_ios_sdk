//
//  HapticEngine.swift
//  AvafliSDK
//
//  Centralized haptic feedback for the SDK experience.
//
//  3.4.0: the v2 experience actually plays these (nothing called them before).
//  One switch — `AvafliConfiguration.hapticsEnabled` → `HapticEngine.isEnabled`
//  — turns every pattern off; one `sink` lets tests see which kind a UI event
//  asks for without touching UIKit.
//

import UIKit

enum HapticEngine {

    /// The physical patterns the engine can play.
    enum Kind: Equatable {
        case light
        case medium
        case heavy
        case selection
        case success
        case warning
        case error
        /// Heavy → medium → success, spread over ~0.25s.
        case celebrate
    }

    /// The moments in the experience that ask for feedback. Kept separate
    /// from `Kind` so the mapping (which pattern a moment gets) is one table
    /// and unit-testable.
    enum Event: CaseIterable, Equatable {
        /// A pill / CTA (VERIFY, CLAIM, GOT IT, NEXT, SUBMIT …).
        case pillTap
        /// An underlined text action (Send a new code, Paste code, legal
        /// links, the how-it-works link, back / cancel text).
        case textButtonTap
        /// A round icon button (close, ?, back chevron).
        case iconButtonTap
        /// A checkbox flips.
        case checkboxToggle
        /// The email form was accepted by the backend.
        case emailSubmitted
        /// A 6-digit code was accepted.
        case codeVerified
        /// Wrong code, failed submit, failed resend.
        case inputError
        /// Today's entries land on the dashboard (the daily claim reveal /
        /// dailyConfirmed).
        case dailyClaimCelebration
        /// The winner claim form was accepted.
        case claimFormSubmitted
        /// The streak dashboard appears with nothing to celebrate.
        case dashboardReveal

        var kind: Kind {
            switch self {
            case .pillTap, .textButtonTap, .iconButtonTap: return .light
            case .checkboxToggle: return .selection
            case .emailSubmitted, .codeVerified, .claimFormSubmitted: return .success
            case .inputError: return .error
            case .dailyClaimCelebration: return .celebrate
            case .dashboardReveal: return .medium
            }
        }
    }

    /// Mirrors `AvafliConfiguration.hapticsEnabled`; set by `Avafli.configure`.
    /// Default on. Off → every call below is a no-op.
    static var isEnabled = true

    /// Where a kind goes once it has passed the enabled gate. Default: the
    /// UIKit generators. Tests swap in a recorder.
    static var sink: (Kind) -> Void = HapticEngine.playWithUIKit

    /// The one entry point the UI uses: the event's kind, gated and sent.
    static func play(_ event: Event) {
        fire(event.kind)
    }

    static func fire(_ kind: Kind) {
        guard isEnabled else { return }
        sink(kind)
    }

    // MARK: - Direct kinds (kept for callers that know the pattern they want)

    /// Light tap — tile selections, minor interactions
    static func light() { fire(.light) }

    /// Medium tap — button presses
    static func medium() { fire(.medium) }

    /// Heavy thud — important actions (claim, confirm)
    static func heavy() { fire(.heavy) }

    /// Selection change — a checkbox or segmented pick
    static func selection() { fire(.selection) }

    /// Success — entry claimed, bonus confirmed
    static func success() { fire(.success) }

    /// Warning — streak about to break, already claimed
    static func warning() { fire(.warning) }

    /// Error — failed action
    static func error() { fire(.error) }

    /// Double-tap celebration pattern for big moments (daily claim, bonus confirm)
    static func celebrate() { fire(.celebrate) }

    // MARK: - UIKit

    /// The generators are harmless where there is no Taptic Engine (the
    /// simulator, iPad): they simply do nothing.
    private static func playWithUIKit(_ kind: Kind) {
        switch kind {
        case .light:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .medium:
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        case .heavy:
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        case .selection:
            UISelectionFeedbackGenerator().selectionChanged()
        case .success:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .warning:
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        case .error:
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        case .celebrate:
            let heavy = UIImpactFeedbackGenerator(style: .heavy)
            let medium = UIImpactFeedbackGenerator(style: .medium)
            heavy.prepare()
            medium.prepare()
            heavy.impactOccurred()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                medium.impactOccurred()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            }
        }
    }
}
