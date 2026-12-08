//
//  AvafliV2Screens.swift
//  AvafliSDK
//
//  The V2 experience screens, matched to Joe's Figma flows (Solitaire / GLI /
//  Slice examples): new-user capture, the dashboard (whose mount IS the daily
//  celebration — Day 1 and Day 2+ alike), and how-it-works. Publisher can
//  customize ONLY: logo, prize image, primary color. Everything else is
//  hardcoded to the design or derived from the prize.
//

import SwiftUI

// MARK: - Root router

struct AvafliV2ExperienceRoot: View {
    @ObservedObject var viewModel: AvafliExperienceViewModel

    private var accent: Color {
        AvafliV2Accent(hex: viewModel.sdkConfig?.branding?.primaryColor).color
    }
    private var logoUrl: String? {
        viewModel.sdkConfig?.branding?.logoUrl
    }
    private var rulesUrl: String? {
        viewModel.activeGiveawayConfig?.rulesUrl ?? viewModel.sdkConfig?.rulesUrl
    }

    @State private var drawerAppeared = false
    @State private var showWinnerModal = false
    /// The in-app legal webview (2.9.4): every Official Rules / Privacy
    /// Policy link in the experience presents here instead of Safari.
    @State private var legalSheet: AvafliV2LegalSheet?
    /// 3.3.11: the drawer's height glide between screens is off here.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                // Dimmed host app behind the drawer.
                Color.black.opacity(drawerAppeared ? 0.45 : 0)
                    .ignoresSafeArea()
                // 3.3.11: ONE sizing rule for every screen — the drawer is
                // exactly as tall as its content, capped at 90% of the screen
                // (min(content, cap); see AvafliV2CapHeight). A tall phone
                // gets a shorter drawer with no void under the legal lines; a
                // short one gets the cap and the body scrolls. The dashboard
                // (3.3.4) and how-it-works (3.3.9) got there first; the
                // skeleton, the email form, the code screen and the status
                // screens follow. The winner claim flow and the drawer under
                // the legal webview sheet keep the fixed 90% they are designed
                // around (AvafliV2DrawerSizing). A height change between two
                // screens glides (0.32s ease-out, like the web SDK) instead of
                // snapping; the slide-in spring below is untouched because its
                // key (drawerAppeared) changes only once.
                drawerContent
                    .frame(maxWidth: .infinity)
                    .modifier(AvafliV2DrawerHeight(cap: geo.size.height * 0.90, contentSized: drawerContentSized))
                    .background(AvafliV2Color.gunmetal)
                    .clipShape(AvafliV2TopRoundedShape(radius: 30))
                    .animation(reduceMotion ? nil : AvafliV2DrawerSizing.heightAnimation, value: drawerLayoutKey)
                    .offset(y: drawerAppeared ? 0 : geo.size.height)

                if showWinnerModal, let winner = viewModel.activeGiveawayConfig?.latestWinner {
                    AvafliV2WinnerModal(accent: accent, winner: winner) {
                        showWinnerModal = false
                    }
                    .transition(.opacity)
                }

                // Delete-my-data destructive confirmation. Mounted at the
                // ROOT (2.9.4) so the privacy webview's winr://delete bridge
                // can raise it from any screen; renders nothing while idle.
                AvafliV2OptOutDialog(optOut: viewModel.optOutCoordinator)
            }
            .animation(.spring(response: 0.45, dampingFraction: 0.9), value: drawerAppeared)
        }
        .ignoresSafeArea()
        // 2.9.4: EVERY legal link in the experience — the capture sentence's
        // AttributedString links, the OFFICIAL RULES • PRIVACY POLICY rows,
        // and the how-it-works privacy entry point — funnels through this
        // handler and opens IN-APP in the legal webview sheet instead of
        // Safari. Non-legal URLs keep the system behavior.
        .environment(\.openURL, OpenURLAction { url in
            if let sheet = AvafliV2LegalRouting.sheet(for: url, rulesUrl: rulesUrl) {
                legalSheet = sheet
                return .handled
            }
            return .systemAction
        })
        .sheet(item: $legalSheet) { sheet in
            AvafliV2LegalWebView(
                sheet: sheet,
                accent: accent,
                onClose: { legalSheet = nil },
                onDeleteRequested: {
                    // The privacy page's delete section navigated to
                    // winr://delete: drop the sheet and raise the EXISTING
                    // destructive confirmation (rendered at this root, so it
                    // survives the sheet dismissing beneath it).
                    legalSheet = nil
                    viewModel.optOutCoordinator.begin()
                }
            )
        }
        .onAppear {
            drawerAppeared = true
            // Decode the confetti-burst GIF off-main NOW so mounting it at the
            // reveal beat (dashboard mount) is instant.
            AvafliV2GifAsset.prewarm("confetti-burst")
            // Same idea for the publisher's remote art: normally already warm
            // (the SDK warms it at registration/refresh), but a drawer opened
            // before that landed gets one more chance to have it decoded before
            // the prize card paints.
            AvafliV2ImageWarmer.prewarm(viewModel.activeGiveawayConfig?.prizeImageUrl)
            AvafliV2ImageWarmer.prewarm(logoUrl)
        }
    }

    /// Content-sized drawer (every screen) vs the fixed cap (winner claim
    /// flow, legal sheet up) — the rule lives in AvafliV2DrawerSizing so it is
    /// unit-testable. The full-bleed colour inside the ZStack below is only
    /// mounted in the fixed case; it would otherwise force the proposed height.
    private var drawerContentSized: Bool {
        AvafliV2DrawerSizing.isContentSized(state: viewModel.state, legalSheetPresented: legalSheet != nil)
    }

    /// Changes exactly when the drawer may want a different height: a new
    /// screen, or the legal sheet coming and going. Associated values (the
    /// streak numbers, the typed email) are left out so in-screen updates
    /// keep snapping the way they always did.
    private var drawerLayoutKey: String {
        AvafliV2DrawerSizing.layoutKey(state: viewModel.state, legalSheetPresented: legalSheet != nil)
    }

    @ViewBuilder private var drawerContent: some View {
        ZStack {
            if !drawerContentSized { AvafliV2Color.gunmetal }

            // 3.3.11: screens swap instantly (no cross-fade) while the drawer
            // around them glides to the new height — the web SDK's behaviour.
            // Without the identity transition the height animation above
            // would fade the old screen out and the new one in.
            Group { screen }.transition(.identity)
        }
        .overlay(alignment: .top) {
            // Transient dashboard notice (duplicate same-day entry, claim
            // transport failure). Non-blocking: floats over the dashboard,
            // which stays fully interactive beneath it.
            if let notice = viewModel.dashboardNotice, case .streak = viewModel.state {
                AvafliV2NoticeBanner(
                    message: notice.message,
                    retryTitle: notice.showsRetry ? AvafliV2Strings.retryAction : nil,
                    onRetry: { viewModel.retryDailyClaim() },
                    onDismiss: { viewModel.dismissDashboardNotice() }
                )
                .padding(.horizontal, 20)
                .padding(.top, 68)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: viewModel.dashboardNotice)
    }

    @ViewBuilder private var screen: some View {
            switch viewModel.state {
            case .loading:
                AvafliV2LoadingView()
            case .noActiveGiveaway:
                // Nothing to pitch (or opted out) — quiet empty state.
                emptyState
            case let .error(error):
                // Geo-block and dead-session get DEDICATED states (Master
                // Field List "User Message (UI)"); every other error keeps the
                // friendly empty state — raw AvafliError/backend text is never
                // rendered to users.
                switch error {
                case .geoBlocked:
                    geoBlockedState
                case .authenticationRequired:
                    sessionExpiredState
                case .network:
                    // A pending prize claim that could not be loaded.
                    connectionRetryState
                default:
                    emptyState
                }
            case let .codeEntry(email):
                AvafliV2CodeEntryView(
                    accent: accent,
                    logoUrl: logoUrl,
                    rulesUrl: rulesUrl,
                    email: email,
                    isVerifying: viewModel.isVerifyingCode,
                    isResending: viewModel.isResendingCode,
                    errorText: viewModel.codeError,
                    onSubmit: { viewModel.submitVerificationCode($0) },
                    onResend: { viewModel.resendVerificationCode() },
                    onInfo: { viewModel.showHowItWorks() },
                    onClose: { viewModel.requestDismiss() }
                )
            case .emailVerification:
                // Soft email verification: SAME code-entry screen as adoption,
                // but with verify copy, the confirm/resend callables, and a
                // Cancel (onClose) that returns to the dashboard — this flow is
                // dismissible and never gates play.
                AvafliV2CodeEntryView(
                    accent: accent,
                    logoUrl: logoUrl,
                    rulesUrl: rulesUrl,
                    email: "",
                    headline: AvafliV2Strings.verifyEmailHeader.uppercased(),
                    subtitle: AvafliV2Strings.verifyEmailSubtitle,
                    isVerifying: viewModel.isVerifyingCode,
                    isResending: viewModel.isResendingCode,
                    errorText: viewModel.codeError,
                    onSubmit: { viewModel.confirmEmailVerification($0) },
                    onResend: { viewModel.resendEmailVerification() },
                    onInfo: { viewModel.showHowItWorks() },
                    onClose: { viewModel.hideEmailVerification() }
                )
            case .adoptionReentry:
                // Abandoned adoption re-entry (2.9): the backend re-sent a
                // fresh code via restageAdoption — same code-entry screen,
                // "pick up where you left off" copy. Verify path is identical
                // to the normal adoption gate.
                AvafliV2CodeEntryView(
                    accent: accent,
                    logoUrl: logoUrl,
                    rulesUrl: rulesUrl,
                    email: "",
                    subtitle: AvafliV2Strings.adoptionReentrySubtitle,
                    isVerifying: viewModel.isVerifyingCode,
                    isResending: viewModel.isResendingCode,
                    errorText: viewModel.codeError,
                    onSubmit: { viewModel.submitVerificationCode($0) },
                    onResend: { viewModel.resendRestagedAdoption() },
                    onInfo: { viewModel.showHowItWorks() },
                    onClose: { viewModel.requestDismiss() }
                )
            case .emailCapture:
                AvafliV2CaptureView(
                    accent: accent,
                    logoUrl: logoUrl,
                    rulesUrl: rulesUrl,
                    giveaway: viewModel.activeGiveawayConfig,
                    isSubmitting: viewModel.isSubmittingEmail,
                    // Nested publisher copy first, then the flat legacy field. The wire
                    // key stays `emailConsentText` for compatibility; its VALUE is the
                    // marketing-consent copy, publisher-named by the backend.
                    marketingConsentText: viewModel.sdkConfig?.copy?.emailCapture?.emailConsentText
                        ?? viewModel.sdkConfig?.copy?.emailConsentText,
                    // Nested per-screen age-gate copy first, then the flat legacy
                    // field; the fallback label is built from ageGateMinAge below.
                    ageGateText: viewModel.sdkConfig?.copy?.emailCapture?.ageGateText
                        ?? viewModel.sdkConfig?.copy?.ageGateText,
                    ageGateMinAge: viewModel.sdkConfig?.ageGateMinAge,
                    prefilledEmail: viewModel.prefilledEmail,
                    submitError: viewModel.emailSubmitError,
                    onSubmit: { email, ageConfirmed, marketingConsent in
                        viewModel.submitEmail(email, ageConfirmed: ageConfirmed, marketingConsent: marketingConsent)
                    },
                    onInfo: { viewModel.showHowItWorks() },
                    onClose: { viewModel.requestDismiss() }
                )
            case let .streak(streak, entriesToday, ladder):
                // Pinned from the FIRST frame: while today is unclaimed OR the reveal
                // hasn't played, show yesterday's numbers. Without the claimedToday
                // clause there's a flash of the raw post-claim server state during
                // the network round-trip, and elements flip at different times.
                let preReveal = !viewModel.claimRevealed
                    && (viewModel.pendingRevealGrant != nil || !viewModel.claimedToday)
                AvafliV2DashboardView(
                    accent: accent,
                    logoUrl: logoUrl,
                    rulesUrl: rulesUrl,
                    giveaway: viewModel.activeGiveawayConfig,
                    streakDay: streak.currentDay,
                    totalEntries: preReveal
                        ? (viewModel.preClaimTotalEntries ?? streak.totalEntriesEarned)
                        : viewModel.displayTotalEntries,
                    entriesToday: entriesToday,
                    ladder: ladder,
                    claimedToday: viewModel.claimedToday,
                    onInfo: { viewModel.showHowItWorks() },
                    onClose: { viewModel.requestDismiss() },
                    onWinnerTap: { showWinnerModal = true },
                    showWinnerBanner: viewModel.sdkConfig?.experience?.winnerBannerEnabled == true,
                    showVerifyEmailChip: viewModel.emailUnverified,
                    onVerifyEmailTap: { viewModel.showEmailVerification() },
                    pendingClaimEntries: viewModel.pendingRevealGrant.map { $0.baseEntries + $0.bonusEntries },
                    revealed: viewModel.claimRevealed
                )
                // Day 2+: the celebration IS the first visible frame — the
                // reveal flips one imperceptible beat after mount so SwiftUI
                // has a "before" frame for every transition to animate from.
                .onAppear {
                    viewModel.armCelebrationReveal()
                    viewModel.noteDashboardAppeared()
                }
            case let .dailyConfirmed(grant, totalEntries):
                // Legacy arrivals only (manual/offline claim paths) — the
                // celebration modal is GONE. Route to the already-celebrated
                // dashboard: claimed state, toast-first come-back bar, GOT IT
                // closes the experience.
                AvafliV2DashboardView(
                    accent: accent,
                    logoUrl: logoUrl,
                    rulesUrl: rulesUrl,
                    giveaway: viewModel.activeGiveawayConfig,
                    streakDay: viewModel.displayStreakDay,
                    totalEntries: totalEntries,
                    entriesToday: grant.baseEntries,
                    ladder: viewModel.displayLadder,
                    claimedToday: true,
                    onInfo: { viewModel.showHowItWorks() },
                    onClose: { viewModel.requestDismiss() },
                    pendingClaimEntries: grant.baseEntries + grant.bonusEntries,
                    revealed: true
                )
                // 3.4.0: the entries land already revealed — same pattern as
                // the staged reveal.
                .onAppear { HapticEngine.play(.dailyClaimCelebration) }
            case let .completed(grant):
                ZStack {
                    AvafliV2DashboardView(
                        accent: accent,
                        logoUrl: logoUrl,
                        rulesUrl: rulesUrl,
                        giveaway: viewModel.activeGiveawayConfig,
                        streakDay: viewModel.displayStreakDay,
                        totalEntries: viewModel.displayTotalEntries,
                        entriesToday: grant.baseEntries,
                        ladder: viewModel.displayLadder,
                        claimedToday: true,
                        onInfo: { viewModel.showHowItWorks() },
                        onClose: { viewModel.requestDismiss() }
                    )
                }
            case let .winnerClaim(claim):
                // This person is the drawn winner: splash → claim form →
                // confirmation, instead of the dashboard.
                AvafliV2WinnerClaimFlow(
                    viewModel: viewModel,
                    accent: accent,
                    logoUrl: logoUrl,
                    appName: viewModel.sdkConfig?.appName,
                    shareUrl: viewModel.sdkConfig?.shareUrl,
                    placesApiKey: viewModel.sdkConfig?.placesApiKey,
                    rulesUrl: rulesUrl,
                    claim: claim
                )
            case .milestoneCelebration:
                // Milestones are parked (backend never sends them); fall back to dashboard.
                Color.clear.onAppear { viewModel.showDashboardAfterCelebration() }
            case .howItWorks:
                AvafliV2HowItWorksView(
                    accent: accent,
                    logoUrl: logoUrl,
                    day1Entries: viewModel.displayLadder.first ?? 10,
                    visitMode: viewModel.activeGiveawayConfig?.streakMode == "visit",
                    onDone: { viewModel.hideHowItWorks() },
                    onClose: { viewModel.requestDismiss() }
                )
            }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Text(AvafliV2Strings.emptyHeadline)
                .font(AvafliV2Font.inter(20, .bold))
                .foregroundColor(.white)
            Text(AvafliV2Strings.emptyBody)
                .font(AvafliV2Font.inter(14))
                .foregroundColor(AvafliV2Color.textTertiary)
            AvafliV2PillButton(accent: accent, title: AvafliV2Strings.close) {
                viewModel.requestDismiss()
            }
            .frame(width: 220)
            .padding(.top, 12)
        }
        // 3.3.11: content-sized drawer — a floor keeps these short centred
        // states a credible drawer rather than a strip.
        .padding(.vertical, 30)
        .frame(maxWidth: .infinity, minHeight: AvafliV2DrawerSizing.statusFloor)
    }

    /// Backend geo-fence rejection — the person needs to know WHY there is
    /// nothing here, not a generic "check back soon".
    private var geoBlockedState: some View {
        VStack(spacing: 12) {
            Text(AvafliV2Strings.geoBlockedHeadline)
                .font(AvafliV2Font.inter(20, .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            Text(AvafliV2Strings.geoBlockedBody)
                .font(AvafliV2Font.inter(14))
                .foregroundColor(AvafliV2Color.textTertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 34)
            AvafliV2PillButton(accent: accent, title: AvafliV2Strings.close) {
                viewModel.requestDismiss()
            }
            .frame(width: 220)
            .padding(.top, 12)
        }
        // 3.3.11: content-sized drawer — a floor keeps these short centred
        // states a credible drawer rather than a strip.
        .padding(.vertical, 30)
        .frame(maxWidth: .infinity, minHeight: AvafliV2DrawerSizing.statusFloor)
    }

    /// The drawer opened for a pending prize claim and the server could not
    /// be reached. RETRY asks again; same layout as the session-expired state.
    private var connectionRetryState: some View {
        VStack(spacing: 12) {
            Text(AvafliV2Strings.claimCodeUnreachable)
                .font(AvafliV2Font.inter(20, .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 34)
            AvafliV2PillButton(accent: accent, title: AvafliV2Strings.sessionExpiredRetry) {
                viewModel.retryLoad()
            }
            .frame(width: 220)
            .padding(.top, 12)
            Button(action: { HapticEngine.play(.textButtonTap); viewModel.requestDismiss() }) {
                Text(AvafliV2Strings.closeLowercase)
                    .font(AvafliV2Font.inter(14))
                    .foregroundColor(AvafliV2Color.textTertiary)
                    .underline()
            }
            .buttonStyle(.plain)
        }
        // 3.3.11: content-sized drawer — a floor keeps these short centred
        // states a credible drawer rather than a strip.
        .padding(.vertical, 30)
        .frame(maxWidth: .infinity, minHeight: AvafliV2DrawerSizing.statusFloor)
    }

    /// Silent token refresh failed — a dead session, not an empty catalogue.
    /// RETRY re-runs the registration handshake and reloads.
    private var sessionExpiredState: some View {
        VStack(spacing: 12) {
            Text(AvafliV2Strings.sessionExpired)
                .font(AvafliV2Font.inter(20, .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 34)
            AvafliV2PillButton(accent: accent, title: AvafliV2Strings.sessionExpiredRetry) {
                viewModel.retryAfterSessionExpiry()
            }
            .frame(width: 220)
            .padding(.top, 12)
            Button(action: { HapticEngine.play(.textButtonTap); viewModel.requestDismiss() }) {
                Text(AvafliV2Strings.closeLowercase)
                    .font(AvafliV2Font.inter(14))
                    .foregroundColor(AvafliV2Color.textTertiary)
                    .underline()
            }
            .buttonStyle(.plain)
        }
        // 3.3.11: content-sized drawer — a floor keeps these short centred
        // states a credible drawer rather than a strip.
        .padding(.vertical, 30)
        .frame(maxWidth: .infinity, minHeight: AvafliV2DrawerSizing.statusFloor)
    }
}

// MARK: - Cold-start skeleton

/// Cold start (nothing cached to paint from): a SKELETON of the dashboard
/// rather than a centered spinner.
///
/// The drawer auto-opens ahead of its sequential network calls (registerDevice
/// → getActiveGiveaway → claim). A bare spinner made that wait read as "nothing
/// is here yet"; blocking out the real layout — header, prize card, streak
/// tiles, come-back bar, pill — in the drawer's own gunmetal reads as the
/// content arriving, at identical latency. The warm path never gets here at
/// all: a cached giveaway + streak paints the real dashboard immediately (see
/// `AvafliExperienceViewModel.hydrateFromCache`).
struct AvafliV2LoadingView: View {
    /// Half-period of the breath: 0.45 → 0.85 over ~900ms, then back.
    private static let pulseHalfPeriod: Double = 0.9

    var body: some View {
        // Self-driving pulse (the same clock the confetti runs on). An implicit
        // `repeatForever` animation freezes on its target value here — the
        // skeleton mounts inside the drawer's own slide-up transaction, which
        // swallows the repeat — so the opacity is computed from the timeline
        // instead. One shared value keeps every block in phase, so the screen
        // reads as one surface breathing, not a field of blinking rectangles.
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            skeleton.opacity(Self.pulseOpacity(at: timeline.date))
        }
    }

    /// A sine is its own ease-in-out autoreverse: 0.45 ↔ 0.85, one full breath
    /// every `2 * pulseHalfPeriod`.
    static func pulseOpacity(at date: Date) -> Double {
        let t = date.timeIntervalSinceReferenceDate
        let phase = (sin(t * .pi / pulseHalfPeriod - .pi / 2) + 1) / 2
        return 0.45 + 0.40 * phase
    }

    private var skeleton: some View {
        VStack(spacing: 15) {
            AvafliV2TabGrabber().padding(.top, 15)

            // Header: "?" circle • logo • "X" circle.
            HStack {
                block(36, 36, radius: 18)
                Spacer()
                block(140, 34)
                Spacer()
                block(36, 36, radius: 18)
            }
            .padding(.horizontal, 20)
            .padding(.top, 15)

            // Prize card.
            block(nil, 200, radius: 10)
                .padding(.horizontal, 22)
                .padding(.top, 15)

            // Streak rail: three tiles.
            HStack {
                block(106, 134, radius: 10)
                Spacer()
                block(106, 134, radius: 10)
                Spacer()
                block(106, 134, radius: 10)
            }
            .padding(.horizontal, 22)

            // Come-back bar (full-bleed, like the real one).
            block(nil, 71, radius: 0)

            // CTA pill.
            block(nil, 54, radius: 27)
                .padding(.horizontal, 30)
        }
        // 3.3.11: content-sized like the dashboard it stands in for (same
        // 24pt under the pill as the dashboard footer) — no Spacer filling
        // the drawer to the cap, so the skeleton and the dashboard that
        // replaces it are about the same height and the swap barely moves.
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity)
        .background(AvafliV2Color.gunmetal)
    }

    /// A blocked-out element: 8% white on the drawer's gunmetal.
    private func block(_ width: CGFloat?, _ height: CGFloat, radius: CGFloat = 6) -> some View {
        RoundedRectangle(cornerRadius: radius)
            .fill(Color.white.opacity(0.08))
            .frame(width: width, height: height)
            .frame(maxWidth: width == nil ? .infinity : nil)
    }
}

// MARK: - New-user capture ("VISIT. EARN. WIN.")

struct AvafliV2CaptureView: View {
    /// Offline fallback only. The backend normally ships a publisher-named string
    /// ("I agree to receive marketing emails from Acme") in
    /// `copy.emailCapture.emailConsentText`, and stores that same string as the
    /// audit record — so what we render and what we file away cannot disagree.
    /// This literal is what we show when no config has been fetched yet.
    static let defaultMarketingConsentText = "I agree to receive marketing emails from this app"

    let accent: Color
    let logoUrl: String?
    let rulesUrl: String?
    let giveaway: GiveawayConfig?
    let isSubmitting: Bool
    /// Server-driven marketing-consent copy; nil falls back to `defaultMarketingConsentText`.
    let marketingConsentText: String?
    /// Server-driven age-gate copy (publisher config). When present and non-empty
    /// it is rendered verbatim; otherwise the label is BUILT from `ageGateMinAge`.
    let ageGateText: String?
    /// Server-driven minimum age used to build the fallback age-gate label when
    /// `ageGateText` is absent. Nil → 18. NEVER hardcode 18 when config says otherwise.
    let ageGateMinAge: Int?
    /// Partner-authenticated email (AvafliUser.email). Non-nil AND well-formed →
    /// the field renders pre-filled and READ-ONLY: Avafli links accounts across
    /// devices by email, so a free-typed address lets a user attach themselves to
    /// someone else's record. Malformed or nil → the editable field, unchanged.
    let prefilledEmail: String?
    /// Inline submit-failure copy from the view model (a failed network submit
    /// keeps the user here with this error and lets them retry).
    var submitError: String? = nil
    /// (email, ageConfirmed, marketingConsent)
    let onSubmit: (String, Bool, Bool) -> Void
    let onInfo: () -> Void
    let onClose: () -> Void

    @State private var email = ""
    /// Set once editing has ended (or the keyboard's go/return was tapped) so
    /// the inline invalid-email error never fires while the user is typing
    /// their first characters.
    @State private var emailTouched = false
    @FocusState private var emailFocused: Bool
    /// Unchecked by default — the age gate requires an affirmative action.
    @State private var isAdult = false
    /// Marketing opt-in. This governs ONLY the publisher marketing to this
    /// person — it has nothing to do with contacting them if they win, which
    /// happens regardless. Declining does not block entry, so it is deliberately
    /// excluded from `canSubmit`. UNCHECKED by default (changed Aug 2026):
    /// pre-ticked consent boxes are invalid under GDPR and disfavored by US
    /// state regulators; consent must be an affirmative act.
    @State private var wantsMarketing = false

    /// Basic shape check only — the server revalidates. Its job here is to decide
    /// pre-fill vs editable, so a partner bug degrades to the normal typed flow
    /// instead of locking a garbage value into a read-only field.
    private var lockedEmail: String? {
        guard let e = prefilledEmail?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
              e.contains("@"), e.contains("."), e.count >= 6, e.count <= 254
        else { return nil }
        return e
    }

    private var day1Entries: Int { giveaway?.streakLadder.first ?? 10 }

    /// The age-gate checkbox label. Publisher-provided `ageGateText` wins when
    /// present and non-empty; otherwise the label is built from `ageGateMinAge`
    /// (default 18) — the 18 is never hardcoded when config says otherwise.
    private var ageGateLabel: String {
        if let text = ageGateText?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty {
            return text
        }
        let minAge = ageGateMinAge ?? 18
        return "I confirm I am \(minAge) years of age or older"
    }
    private var typedEmail: String {
        email.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    private var canSubmit: Bool {
        isAdult && (lockedEmail != nil || AvafliV2FieldValidation.isValidEmail(typedEmail))
    }

    /// The inline error under the email field: a failed submit's message wins;
    /// otherwise the invalid-email error, shown only once the field has been
    /// touched (editing ended with a non-empty value) — never while the user
    /// is typing their first characters.
    private var emailError: String? {
        if let submitError { return submitError }
        guard lockedEmail == nil else { return nil }
        if emailTouched, !typedEmail.isEmpty, !AvafliV2FieldValidation.isValidEmail(typedEmail) {
            return AvafliV2Strings.invalidEmail
        }
        return nil
    }

    /// Anchor id for the scroll-to-focused-email behavior.
    private static let emailAnchor = "avafli-capture-email"

    /// The legal sentence with "Official Rules" and "Privacy Policy" as
    /// underlined tappable links — the ONE legal surface on this screen since
    /// 2.9.2 (the separate links row is gone here). "Official Rules" opens
    /// `rulesUrl` (giveaway rulesUrl falling back to the sdkConfig one);
    /// "Privacy Policy" opens the actual privacy policy
    /// (`AvafliConstants.privacyURL` — no server field carries one). Since
    /// 2.9.4 both open IN-APP: the taps travel through the environment's
    /// OpenURLAction, which the experience root intercepts into the legal
    /// webview sheet. A missing rulesUrl leaves that phrase underlined but
    /// inert, matching the old row's no-op behavior.
    private var legalText: AttributedString {
        var text = AttributedString("Your email lets us contact you if you win. By entering you agree to the Official Rules & Privacy Policy")
        let destinations: [(phrase: String, url: URL?)] = [
            ("Official Rules", rulesUrl.flatMap { URL(string: $0) }),
            ("Privacy Policy", URL(string: AvafliConstants.privacyURL)),
        ]
        for (phrase, url) in destinations {
            guard let range = text.range(of: phrase) else { continue }
            text[range].underlineStyle = .single
            if let url {
                text[range].link = url
            }
        }
        return text
    }

    var body: some View {
            // 3.3.11: content-sized. The drawer's AvafliV2CapHeight asks this
            // ScrollView for its natural height (a ScrollView proposed no height
            // answers with its content's), so the drawer is header + titles +
            // prize strip + form + CLAIM pill + legal lines, capped at 90% of
            // the screen, where the page scrolls. ONE ScrollView whatever the
            // height — never a ViewThatFits swap here, which would re-create
            // the TextField and drop the keyboard mid-edit. Keyboard up: the
            // avoidance padding below grows the content, so the drawer grows
            // towards the cap (inside the keyboard's own 0.25s transaction)
            // and the field, checkboxes and CLAIM pill stay above the keys;
            // keyboard down: the padding and the drawer shrink back.
            ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    AvafliV2Header(logoUrl: logoUrl, onInfo: onInfo, onClose: onClose)
                        .padding(.top, 18)

                    VStack(spacing: 4) {
                        // 2.9.3: "EARN." (with its period) renders in the
                        // publisher's PRIMARY brand color; "VISIT." and
                        // "WIN." stay white (Joe's Figma). The segments
                        // without an explicit color inherit the VStack's
                        // white below.
                        (Text("VISIT. ") + Text("EARN.").foregroundColor(accent) + Text(" WIN."))
                            .font(AvafliV2Font.inter(40, .black))
                            .kerning(-1.2)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Text("VISIT DAILY.  EARN ENTRIES.  WIN BIG!")
                            .font(AvafliV2Font.inter(15, .bold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 22)

                    prizeStrip

                    VStack(spacing: 14) {
                        VStack(alignment: .leading, spacing: 6) {
                            emailField
                                .id(Self.emailAnchor)
                            if let emailError {
                                Text(emailError)
                                    .font(AvafliV2Font.inter(13))
                                    .foregroundColor(AvafliV2Color.errorRed)
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .padding(.leading, 4)
                                    .transition(.opacity)
                            }
                        }

                        checkbox(ageGateLabel, isOn: isAdult) {
                            isAdult.toggle()
                        }

                        checkbox(marketingConsentText ?? Self.defaultMarketingConsentText, isOn: wantsMarketing) {
                            wantsMarketing.toggle()
                        }

                        AvafliV2PillButton(
                            accent: accent,
                            title: "CLAIM MY \(day1Entries) ENTRIES",
                            isLoading: isSubmitting
                        ) {
                            onSubmit(lockedEmail ?? email.trimmingCharacters(in: .whitespacesAndNewlines), isAdult, wantsMarketing)
                        }
                        .opacity(canSubmit ? 1 : 0.5)
                        .disabled(!canSubmit || isSubmitting)
                    }
                    .padding(.horizontal, 22)

                    // 3.3.11: the legal block sits directly under the CLAIM
                    // pill (the stack's own 18pt gap) instead of being pushed
                    // to the bottom of a fixed-height drawer by a Spacer.
                    VStack(spacing: 3) {
                        // 2.9.2: ONE legal surface on this screen — the sentence
                        // itself carries the tappable Official Rules / Privacy
                        // Policy links; the separate OFFICIAL RULES • PRIVACY
                        // POLICY row is gone (capture screen only — every other
                        // screen keeps its AvafliV2LegalLinks row).
                        Text(legalText)
                            .font(AvafliV2Font.inter(12))
                            .foregroundColor(AvafliV2Color.textTertiary)
                            .tint(AvafliV2Color.textTertiary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 30)
                        Text(AvafliV2Strings.poweredBy)
                            .font(AvafliV2Font.inter(12))
                            .foregroundColor(AvafliV2Color.textTertiary)
                    }
                    .padding(.bottom, 24)
                }
                // Keyboard-aware: the whole page (fields + CLAIM pill) stays
                // scrollable and reachable with the keyboard up.
                .avafliKeyboardAvoiding()
            }
            // Drag-down sheds the keyboard interactively (iOS convention);
            // the avoidance padding above animates away with it, so no stale
            // inset is left behind.
            .avafliScrollDismissesKeyboard()
            .onChange(of: emailFocused) { focused in
                if focused {
                    AvafliKeyboardScroll.scrollAction(proxy)(Self.emailAnchor)
                }
            }
            }
            // 2.9: flat dark background — the SAME color as the streak
            // dashboard drawer (gunmetal), replacing the old blue radial glow.
            .background(AvafliV2Color.gunmetal)
    }

    /// The one checkbox treatment on this screen. Both the age gate and the email
    /// consent row go through it so they are identical by construction — box size,
    /// tint, spacing and tap target can't drift apart.
    private func checkbox(_ label: String, isOn: Bool, toggle: @escaping () -> Void) -> some View {
        Button {
            HapticEngine.play(.checkboxToggle)
            toggle()
        } label: {
            HStack(spacing: 10) {
                // 2.9.3: publisher-primary tint (Joe's Figma) — checked is an
                // accent-filled box with a contrasting check mark; unchecked
                // keeps an accent-tinted outline.
                RoundedRectangle(cornerRadius: 4)
                    .fill(isOn ? accent : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(accent.opacity(isOn ? 1 : 0.8), lineWidth: 1.5)
                    )
                    .overlay(
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(AvafliV2Accent.contrastingMark(on: accent))
                            .opacity(isOn ? 1 : 0)
                    )
                    .frame(width: 20, height: 20)
                Text(label)
                    .font(AvafliV2Font.inter(14))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // 3.4.4: full-width, leading-aligned rows (Android / Flutter / web
            // parity). The stack centres each row, so a shrink-wrapped short
            // age-gate line sat in the middle while the wrapping marketing
            // line hugged the left edge, and the two boxes never lined up.
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
    }

    /// PRIZE-derived white strip (Joe's Day-1 examples):
    /// cash → "$1,000.00 CASH PRIZE"; other → "Win a $500 Amazon Gift Card" + value.
    private var prizeStrip: some View {
        let description = giveaway?.prizeDescription ?? ""
        let value = Int(giveaway?.prizeValue ?? 0)
        let isCash = AvafliV2PrizeText.isCash(description: description)
        return VStack(spacing: 0) {
            Text(AvafliV2PrizeText.stripHeadline(description: description, value: value))
                .font(AvafliV2Font.inter(isCash ? 24 : 23, .black))
                .kerning(-0.7)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            // The value subtitle is redundant when the prize name already
            // states the amount ("$500 Amazon Gift Card").
            if !isCash && AvafliV2PrizeText.showsValueLine(description: description, value: value) {
                Text("$\(value.formatted()).00 Value!")
                    .font(AvafliV2Font.inter(16))
            }
            // 3.3.0: shared giveaway sponsor line, directly under the prize.
            // Absent for exclusive giveaways → nothing mounts, strip unchanged.
            if let sponsorDisclosure = giveaway?.sponsorDisclosureLine {
                AvafliV2SponsorDisclosureLine(
                    text: sponsorDisclosure,
                    color: AvafliV2Color.gunmetal.opacity(0.7)
                )
                .padding(.top, 2)
                .padding(.horizontal, 16)
            }
        }
        .foregroundColor(AvafliV2Color.gunmetal)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color.white)
    }

    private var emailField: some View {
        HStack(spacing: 10) {
            Image("avafli-mail", bundle: .module)
                .resizable().scaledToFit()
                .frame(width: 22, height: 18)
                .foregroundColor(AvafliV2Color.gunmetal.opacity(0.6))
            if let locked = lockedEmail {
                // Read-only, but VISIBLE: the user must see exactly which address
                // they are consenting for. Text, not a disabled TextField, so no
                // keyboard affordance appears.
                Text(locked)
                    .font(AvafliV2Font.inter(16))
                    .foregroundColor(AvafliV2Color.gunmetal)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Spacer(minLength: 0)
                Image(systemName: "lock.fill")
                    .font(.system(size: 13))
                    .foregroundColor(AvafliV2Color.gunmetal.opacity(0.45))
                    .accessibilityLabel("Email provided by this app")
            } else {
                TextField("Enter your email address", text: $email)
                    .font(AvafliV2Font.inter(16))
                    .foregroundColor(AvafliV2Color.gunmetal)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($emailFocused)
                    .submitLabel(.go)
                    .onSubmit { emailTouched = true }
                    .onChange(of: emailFocused) { focused in
                        // Editing ended with something typed → the field is
                        // "touched" and the inline error may show.
                        if !focused, !typedEmail.isEmpty { emailTouched = true }
                    }
            }
        }
        .padding(.horizontal, 20)
        .frame(height: 54)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.75), lineWidth: 2))
        )
    }
}

// MARK: - Return-user dashboard (Day 2+ drawer)

struct AvafliV2DashboardView: View {
    let accent: Color
    let logoUrl: String?
    let rulesUrl: String?
    let giveaway: GiveawayConfig?
    let streakDay: Int
    let totalEntries: Int
    let entriesToday: Int
    let ladder: [Int]
    let claimedToday: Bool
    let onInfo: () -> Void
    let onClose: () -> Void
    var onWinnerTap: (() -> Void)? = nil
    /// "WE HAVE A WINNER!" banner gate — server flag
    /// sdkConfig.experience.winnerBannerEnabled. DEFAULT OFF (absent/false =
    /// hidden) so the GOT IT pill stays above the fold on small screens; the
    /// banner (and the winners dialog behind its + button) only appears when
    /// an admin turned the flag on AND the giveaway carries a latestWinner.
    var showWinnerBanner: Bool = false
    /// Soft email-verification nudge: a persistent, dismissible chip pinned near
    /// the top of the dashboard while a freshly-typed email is unverified. Never
    /// blocks the streak content beneath it.
    var showVerifyEmailChip: Bool = false
    var onVerifyEmailTap: (() -> Void)? = nil
    /// Reveal flow (Day 2+): the claim already succeeded server-side; the UI
    /// mounts pinned to yesterday's numbers and the celebration (tile check +
    /// confetti + totals update, bar → "N ENTRIES ADDED") fires on its own a
    /// beat later — Joe's Slice prototype has no claim tap and no modal.
    var pendingClaimEntries: Int? = nil
    var revealed = true

    private var visitMode: Bool { giveaway?.streakMode == "visit" }
    // Pinned while today is unclaimed OR the reveal hasn't played — matching
    // the router. Without the claimedToday clause the current tile animates
    // at claim-response time, ~1s BEFORE the count-up/toast beat.
    private var preReveal: Bool { !revealed && (pendingClaimEntries != nil || !claimedToday) }

    private func ladderValue(day: Int) -> Int {
        AvafliV2Ladder.entries(day: day, ladder: ladder, milestones: giveaway?.milestones)
    }

    private var nextEntries: Int { ladderValue(day: streakDay + 1) }

    /// Same test the prize card applies before it shows publisher art whole.
    private var hasPrizeArt: Bool {
        guard let url = giveaway?.prizeImageUrl, !url.isEmpty else { return false }
        return URL(string: url) != nil
    }

    /// 3.3.9: art flagged by the admin as already carrying the prize text
    /// drops the headline band — never when a sponsor-of-record line has to
    /// ride in it (the shared giveaway), and never for the bundled art.
    private var hidePrizeHeadline: Bool {
        giveaway?.hidePrizeHeadline == true && hasPrizeArt && giveaway?.sponsorDisclosureLine == nil
    }

    private var railEntries: [AvafliV2RailEntry] {
        var entries: [AvafliV2RailEntry] = []
        let maxDay = max(31, streakDay + 2)
        let milestoneDays: [Int: Int] = Dictionary(
            uniqueKeysWithValues: (giveaway?.milestones ?? []).map { ($0.day, $0.bonusEntries) }
        )
        for day in 1...maxDay {
            let state: AvafliV2RailEntry.TileState =
                day < streakDay ? .completed :
                (day == streakDay ? (preReveal ? .ready : .active) : .locked)
            entries.append(.init(id: "day-\(day)", kind: .day(day: day, entries: ladderValue(day: day), state: state)))
            if let bonus = milestoneDays[day] {
                let label: String
                switch day {
                case 7: label = "1 WEEK"
                case 14: label = "2 WEEK"
                case 21: label = "3 WEEK"
                case 29, 30: label = "1 MONTH"
                default: label = "DAY \(day)"
                }
                let footnote = day == streakDay ? "STARTING TOMORROW" : "STARTING AT \(visitMode ? "VISIT" : "DAY") \(day + 1)"
                entries.append(.init(id: "power-\(day)", kind: .powerUp(label: label, bonus: bonus, footnote: footnote)))
            }
        }
        return entries
    }

    /// Prize card → rail → come-back bar (everything above the pinned footer).
    @ViewBuilder private var scrollBody: some View {
            VStack(spacing: 15) {
                if showVerifyEmailChip, let onVerifyEmailTap {
                    AvafliV2VerifyEmailChip(accent: accent, onTap: onVerifyEmailTap)
                        .padding(.horizontal, 22)
                }
                if showWinnerBanner, giveaway?.latestWinner != nil, let onWinnerTap {
                    AvafliV2WinnerBanner(onTap: onWinnerTap)
                }
                AvafliV2PrizeCard(
                    accent: accent,
                    streakDay: preReveal ? max(streakDay - 1, 1) : streakDay,
                    totalEntries: totalEntries,
                    prizeImageUrl: giveaway?.prizeImageUrl,
                    prizeValue: Int(giveaway?.prizeValue ?? 0),
                    prizeDescription: giveaway?.prizeDescription ?? "",
                    visitMode: visitMode,
                    sponsorDisclosure: giveaway?.sponsorDisclosureLine,
                    hideHeadline: hidePrizeHeadline
                )
                .padding(.horizontal, 22)

                AvafliV2StreakRail(
                    accent: accent,
                    entries: railEntries,
                    activeID: "day-\(streakDay)",
                    visitMode: visitMode
                )

                AvafliV2ComeBackBar(
                    accent: accent,
                    nextEntries: nextEntries,
                    visitMode: visitMode,
                    // Celebration open: the bar's FIRST visible frame is
                    // the toast — "YOU'RE IN!" on Day 1, "YOU'RE ON A
                    // ROLL!" on Day 2+ — which holds a beat and slides
                    // once to the resting pitch. Non-celebration opens
                    // rest on the pitch with no toast.
                    celebrating: pendingClaimEntries != nil,
                    firstDay: streakDay <= 1,
                    claimedEntries: pendingClaimEntries ?? entriesToday
                )
            }
    }

    var body: some View {
        VStack(spacing: 15) {
            AvafliV2TabGrabber().padding(.top, 15)
            AvafliV2Header(logoUrl: logoUrl, onInfo: onInfo, onClose: onClose)

            // 3.3.4: scroll only when needed. ViewThatFits (iOS 16+) lays the
            // body out at its natural height when it fits under the cap — so
            // the view, and the drawer around it, is content-sized — and falls
            // back to a ScrollView that takes what is left when the screen is
            // shorter. The footer below stays pinned either way. iOS 15 keeps
            // the always-scrolling body.
            if #available(iOS 16.0, *) {
                ViewThatFits(in: .vertical) {
                    scrollBody.fixedSize(horizontal: false, vertical: true)
                    ScrollView(showsIndicators: false) { scrollBody }
                }
            } else {
                ScrollView(showsIndicators: false) { scrollBody }
            }

            // Pinned footer (3.3.4): outside the scroll region.
            VStack(spacing: 6) {
                // Always GOT IT (Slice prototype) — the celebration plays on
                // its own; the pill only ever closes.
                AvafliV2PillButton(accent: accent, title: "GOT IT") { onClose() }
                    .padding(.horizontal, 30)
                AvafliV2LegalLinks(rulesUrl: rulesUrl)
            }
            .padding(.bottom, 24)
        }
        .background(AvafliV2Color.gunmetal)
    }
}


// MARK: - Verify-email chip (soft gate)

/// Subtle, persistent, tappable pill nudging the user to verify a freshly-typed
/// email. Uses the publisher accent (tinted, not filled — a gentle nudge, not an
/// error), sits inline in the dashboard flow, and never covers streak content.
struct AvafliV2VerifyEmailChip: View {
    let accent: Color
    let onTap: () -> Void

    var body: some View {
        Button(action: { HapticEngine.play(.textButtonTap); onTap() }) {
            HStack(spacing: 8) {
                Image(systemName: "envelope.badge")
                    .font(.system(size: 14, weight: .bold))
                Text(AvafliV2Strings.verifyEmailChip)
                    .font(AvafliV2Font.inter(13, .bold))
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .bold))
                    .opacity(0.7)
            }
            .foregroundColor(accent)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(accent.opacity(0.14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(accent.opacity(0.35), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(AvafliV2Strings.verifyEmailChip)
    }
}

// MARK: - How it works

struct AvafliV2HowItWorksView: View {
    let accent: Color
    let logoUrl: String?
    let day1Entries: Int
    var visitMode = false
    let onDone: () -> Void
    let onClose: () -> Void

    /// Steps → tagline → CTA (everything under the "HOW IT WORKS" strip).
    private var scrollBody: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 14) {
                item(number: "1", title: "ENTER ONCE",
                     body: visitMode
                        ? "Submit your email to receive \(day1Entries) entries instantly. Every visit after that earns you more."
                        : "Submit your email to receive \(day1Entries) entries instantly and start your streak.")
                item(number: "2", title: visitMode ? "KEEP VISITING" : "VISIT EVERY DAY",
                     body: visitMode
                        ? "Simply open the app whenever you like. Your entries are added automatically—no forms or extra steps."
                        : "Simply open the app each day. Your entries are added automatically—no forms or extra steps.")
                item(number: "3", title: visitMode ? "KEEP COMING BACK" : "KEEP YOUR STREAK GROWING",
                     body: visitMode
                        ? "Earn more entries with every visit. The more you come back, the bigger your rewards!"
                        : "Earn more entries with every consecutive visit. The longer your streak, the bigger your daily rewards!")
            }
            .padding(.horizontal, 26)

            Text(visitMode
                ? "Every visit counts - your streak never resets."
                : "Don’t miss a day - your streak resets if you do.")
                .font(AvafliV2Font.inter(20, .bold))
                .kerning(-0.6)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 40)
                .padding(.top, 22)

            AvafliV2PillButton(accent: accent, title: visitMode ? "GOT IT - START EARNING" : "GOT IT - START MY STREAK") { onDone() }
                .padding(.horizontal, 28)
                .padding(.top, 20)
                .padding(.bottom, 30)
            // (2.9.5: the muted "Privacy choices" fine-print link is
            // gone — the Privacy Policy links on the capture sentence
            // and the legal rows keep the delete path findable, all
            // routing into the in-app privacy webview.)
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            AvafliV2Header(logoUrl: logoUrl, showsBack: true, onBack: onDone, onInfo: {}, onClose: onClose)
                .padding(.top, 18)

            Text("HOW IT WORKS")
                .font(AvafliV2Font.inter(26, .black))
                .kerning(-0.78)
                .foregroundColor(AvafliV2Color.gunmetal)
                .frame(maxWidth: .infinity)
                .frame(height: 39)
                .background(Color.white.opacity(0.5))

            // 3.3.9: content-sized like the dashboard (3.3.4). ViewThatFits
            // (iOS 16+) lays the steps, tagline and button out at their
            // natural height when they fit under the drawer cap — so the
            // view, and the drawer around it, is exactly as tall as its
            // content — and falls back to a ScrollView that takes what is
            // left on a shorter screen. iOS 15 keeps the always-scrolling body.
            if #available(iOS 16.0, *) {
                ViewThatFits(in: .vertical) {
                    scrollBody.fixedSize(horizontal: false, vertical: true)
                    ScrollView(showsIndicators: false) { scrollBody }
                }
            } else {
                ScrollView(showsIndicators: false) { scrollBody }
            }
        }
        // 3.3.9: the same gunmetal as the dashboard drawer. The near-black
        // panel colour read as a different surface when the two screens
        // swapped; `panel` is for inner cards.
        .background(AvafliV2Color.gunmetal.ignoresSafeArea())
    }

    private func item(number: String, title: String, body: String) -> some View {
        HStack(alignment: .top, spacing: 9) {
            Text("\(number).")
                .font(AvafliV2Font.inter(18, .black))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AvafliV2Font.inter(18, .black))
                Text(body)
                    .font(AvafliV2Font.inter(16))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .foregroundColor(.white)
    }
}


// MARK: - Delete-my-data confirmation (experience root)

/// The destructive delete-my-data confirmation (and its in-flight / failed /
/// deleted states) — same scrim-plus-card treatment as the winners dialog.
/// Mounted at the experience ROOT since 2.9.4 so the privacy webview's
/// winr://delete bridge can raise it from ANY screen; renders nothing while
/// the coordinator is idle.
struct AvafliV2OptOutDialog: View {
    @ObservedObject var optOut: AvafliV2OptOutCoordinator

    var body: some View {
        ZStack {
            if optOut.phase != .idle {
                dialog
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: optOut.phase)
    }

    private var dialog: some View {
        ZStack {
            Color.black.opacity(0.55)
                .ignoresSafeArea()
                .onTapGesture { optOut.cancel() }

            VStack(spacing: 14) {
                if case .done = optOut.phase {
                    Text(AvafliV2Strings.optOutSuccess)
                        .font(AvafliV2Font.inter(18, .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 24)
                } else {
                    Text(AvafliV2Strings.optOutTitle)
                        .font(AvafliV2Font.inter(18, .black))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    Text(AvafliV2Strings.optOutBody)
                        .font(AvafliV2Font.inter(14))
                        .foregroundColor(.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)

                    if case let .failed(message) = optOut.phase {
                        Text(message)
                            .font(AvafliV2Font.inter(13))
                            .foregroundColor(AvafliV2Color.errorRed)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    AvafliV2PillButton(
                        accent: AvafliV2Color.errorRed,
                        title: AvafliV2Strings.optOutConfirm,
                        isLoading: optOut.phase == .inFlight
                    ) {
                        optOut.confirm()
                    }
                    .padding(.top, 4)

                    Button(action: { HapticEngine.play(.textButtonTap); optOut.cancel() }) {
                        Text(AvafliV2Strings.optOutCancel)
                            .font(AvafliV2Font.inter(14))
                            .foregroundColor(AvafliV2Color.textTertiary)
                            .underline()
                    }
                    .buttonStyle(.plain)
                    .disabled(optOut.phase == .inFlight)
                }
            }
            .padding(22)
            .frame(maxWidth: 340)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(AvafliV2Color.deepCharcoal)
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.12), lineWidth: 1))
            )
            .padding(.horizontal, 24)
        }
    }


}


/// What the prize-claim email-ownership step (3.2.0) adds to the code-entry
/// screen: the inline send status, a non-error notice, the resend countdown,
/// the help line and a Back to the winner splash. Absent (nil) on the
/// adoption / soft-verification uses, which render exactly as before.
struct AvafliV2ClaimCodeExtras {
    let sendStatus: AvafliExperienceViewModel.ClaimCodeSendStatus
    let infoText: String?
    /// The brief confirmation before the claim form opens.
    let verified: Bool
    let resendAvailableAt: Date?
    /// Changes whenever the field must be emptied (mismatch, fresh code).
    let clearCount: Int
    var now: () -> Date = Date.init
    let onRetrySend: () -> Void
    let onBack: () -> Void

    /// Seconds left on the resend cooldown at `date` (0 = available).
    func resendSecondsRemaining(at date: Date) -> Int {
        guard let resendAvailableAt else { return 0 }
        return max(0, Int(resendAvailableAt.timeIntervalSince(date).rounded(.up)))
    }
}

/// Verification code entry — shown when the typed email matches an EXISTING
/// account and the OTP gate is on. One numeric field, auto-submits at 6 digits.
struct AvafliV2CodeEntryView: View {
    let accent: Color
    let logoUrl: String?
    let rulesUrl: String?
    let email: String
    /// Headline / subtitle default to the adoption copy; the soft email-
    /// verification flow reuses this same screen with its own copy.
    var headline: String = "CHECK YOUR EMAIL"
    var subtitle: String? = nil
    let isVerifying: Bool
    /// 3.4.0: a "Send a new code" round-trip in flight (dims the resend line).
    var isResending: Bool = false
    let errorText: String?
    let onSubmit: (String) -> Void
    let onResend: () -> Void
    let onInfo: () -> Void
    let onClose: () -> Void
    /// Prize-claim email-ownership step only (3.2.0); nil everywhere else.
    var claim: AvafliV2ClaimCodeExtras? = nil
    /// Tests: show the "Paste code" shortcut without a clipboard. Never set
    /// by the experience.
    var forcesPasteShortcut = false

    @State private var code = ""
    /// The six digits handed to onSubmit; nil once the field is cleared. The
    /// auto-submit fires exactly once per entry, and the field is held at
    /// this value while the check is in flight.
    @State private var submittedCode: String? = nil
    @State private var clipboardHasCode = false
    @State private var clipboardNote: String? = nil
    @State private var clipboardNoteToken = 0
    @FocusState private var codeFocused: Bool
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase

    private static let codeAnchor = "avafli-code-field"
    /// How long "No code on the clipboard" stays.
    static let clipboardNoteDuration: TimeInterval = 2.5

    private var resolvedSubtitle: String {
        subtitle ?? "This email is already part of an Avafli streak. Enter the 6-digit code we sent to \(email) to pick it up on this device."
    }

    private var busy: AvafliV2CodeEntry.BusyState {
        .resolve(isVerifying: isVerifying, isResending: isResending)
    }

    private var showsPasteShortcut: Bool { forcesPasteShortcut || clipboardHasCode }

    var body: some View {
            // 3.3.11: content-sized the same way as the capture screen (one
            // ScrollView, natural height reported to the drawer, keyboard
            // padding grows it towards the cap) — the code screen was the
            // last full-height drawer with a void under "Send a new code".
            // Inside the winner claim flow the drawer stays fixed and this
            // page simply sits at its top.
            ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    if let claim {
                        // Inside the claim flow: its header (Back / logo / X).
                        AvafliClaimStepHeader(
                            logoUrl: logoUrl,
                            showsBack: true,
                            onBack: claim.onBack,
                            onClose: onClose
                        )
                        .padding(.top, 18)
                    } else {
                        AvafliV2Header(logoUrl: logoUrl, onInfo: onInfo, onClose: onClose)
                            .padding(.top, 18)
                    }

                    VStack(spacing: 8) {
                        Text(headline)
                            .font(AvafliV2Font.inter(28, .black))
                            .foregroundColor(.white)
                        Text(resolvedSubtitle)
                            .font(AvafliV2Font.inter(14))
                            .foregroundColor(.white.opacity(0.75))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 26)

                    VStack(spacing: 14) {
                        TextField("••••••", text: $code)
                            .font(AvafliV2Font.inter(22, .bold))
                            .foregroundColor(AvafliV2Color.gunmetal)
                            .keyboardType(.numberPad)
                            .textContentType(.oneTimeCode)   // keyboard offers the code from Mail / Messages
                            .multilineTextAlignment(.center)
                            .focused($codeFocused)
                            .padding(.horizontal, 20)
                            .frame(height: 54)
                            .background(RoundedRectangle(cornerRadius: 10).fill(Color.white))
                            // 3.4.0: while the check runs the field ignores
                            // taps and any edit is undone (below) — rather than
                            // .disabled, which would drop the keyboard.
                            .allowsHitTesting(busy.fieldAcceptsInput)
                            .opacity(busy.fieldAcceptsInput ? 1 : 0.7)
                            .id(Self.codeAnchor)
                            .onChange(of: code) { newValue in
                                codeChanged(newValue)
                            }

                        if showsPasteShortcut || clipboardNote != nil {
                            pasteShortcut
                        }

                        if let claim {
                            claimSendStatus(claim)
                        }

                        if let errorText {
                            Text(errorText)
                                .font(AvafliV2Font.inter(13))
                                .foregroundColor(AvafliV2Color.errorRed)
                                .multilineTextAlignment(.center)
                        }

                        if let infoText = claim?.infoText {
                            // Information, not a mistake — never the error red.
                            Text(infoText)
                                .font(AvafliV2Font.inter(13))
                                .foregroundColor(.white.opacity(0.85))
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        // 3.4.0: busy = spinner + CHECKING…, dimmed, not tappable.
                        AvafliV2PillButton(
                            accent: accent,
                            title: "VERIFY",
                            isLoading: busy.verifyBusy,
                            busyTitle: AvafliV2Strings.codeChecking
                        ) {
                            let digits = AvafliV2CodeEntry.normalizeTyped(code)
                            if digits.count == AvafliV2CodeEntry.codeLength { submit(digits) }
                        }
                        .disabled(busy.verifyBusy)

                        if let claim {
                            claimResend(claim)
                            claimHelpLine
                        } else {
                            Button(action: { HapticEngine.play(.textButtonTap); onResend() }) {
                                // Two-tone: the question reads as copy, the underlined
                                // action reads as a control.
                                (Text("Didn't get it? ")
                                    .foregroundColor(.white.opacity(0.65))
                                 + Text("Send a new code")
                                    .foregroundColor(Color(red: 0.5, green: 0.69, blue: 1.0))
                                    .fontWeight(.bold)
                                    .underline())
                                    .font(AvafliV2Font.inter(14))
                                    .opacity(busy.resendDisabled ? 0.45 : 1)
                            }
                            .disabled(busy.resendDisabled)
                        }
                    }
                    .padding(.horizontal, 22)
                    .onChange(of: claim?.clearCount ?? 0) { _ in
                        // Wrong or dead code: empty the field, keep the keyboard.
                        clearField()
                    }
                    .onChange(of: errorText) { newValue in
                        // 3.4.0: a wrong code empties the field so the next
                        // digits start fresh; the error copy stays.
                        if newValue != nil { clearField() }
                    }

                    // Same legal footer as the capture screen — one consent flow,
                    // one footer. 3.3.11: it sits under the resend line (the
                    // stack's 18pt gap) instead of at the bottom of a 60%-of-
                    // screen floor with a void in between.
                    AvafliV2LegalLinks(rulesUrl: rulesUrl, showPoweredBy: true)
                        .padding(.bottom, 24)
                }
                // Keyboard-aware: field, VERIFY pill, and resend link all stay
                // reachable with the number pad up.
                .avafliKeyboardAvoiding()
            }
            // The number pad has NO return key — the interactive drag-down is
            // this screen's one natural dismissal affordance.
            .avafliScrollDismissesKeyboard()
            .onChange(of: codeFocused) { focused in
                if focused {
                    AvafliKeyboardScroll.scrollAction(proxy)(Self.codeAnchor)
                }
            }
            }
            // 2.9.3: flat dark background — same as the capture screen and
            // streak dashboard (gunmetal), replacing the last remaining blue
            // radial top glow (Ryan: gone from EVERY screen).
            .background(AvafliV2Color.gunmetal)
            .onAppear {
                // 3.4.0: focused from the first frame so the keyboard — and
                // its one-time-code suggestion — is up without a tap.
                codeFocused = true
                refreshClipboard()
            }
            .onChange(of: scenePhase) { phase in
                // Back from Mail with the code copied: offer it.
                if phase == .active { refreshClipboard() }
            }
    }

    // MARK: 3.4.0 — typing, pasting, the shortcut

    private func codeChanged(_ newValue: String) {
        // Held at the submitted code while the check runs: the keyboard stays
        // up (no .disabled) but nothing typed lands.
        if isVerifying, let submittedCode, newValue != submittedCode {
            code = submittedCode
            return
        }
        // Digits only, six at most. "123 456" pasted into the field → 123456.
        // The corrected value comes back through this onChange and submits.
        let normalized = AvafliV2CodeEntry.normalizeTyped(newValue)
        if normalized != newValue {
            code = normalized
            return
        }
        guard normalized.count == AvafliV2CodeEntry.codeLength, !isVerifying, submittedCode == nil else { return }
        submit(normalized)
    }

    private func submit(_ digits: String) {
        guard !isVerifying else { return }
        submittedCode = digits
        onSubmit(digits)
    }

    private func clearField() {
        submittedCode = nil
        code = ""
        codeFocused = true
    }

    private func refreshClipboard() {
        AvafliV2CodeEntry.clipboardMayHoldCode { found in
            clipboardHasCode = found
        }
    }

    /// "Paste code" under the field — only when the clipboard holds a number
    /// (checked without reading it, so no paste banner until the tap). Tapping
    /// reads the clipboard, takes the six digits, fills and submits; with no
    /// usable code the line briefly reads "No code on the clipboard".
    private var pasteShortcut: some View {
        Group {
            if let clipboardNote {
                Text(clipboardNote)
                    .font(AvafliV2Font.inter(13))
                    .foregroundColor(.white.opacity(0.75))
                    .multilineTextAlignment(.center)
            } else {
                Button(action: pasteFromClipboard) {
                    Text(AvafliV2Strings.pasteCode)
                        .font(AvafliV2Font.inter(13, .bold))
                        .foregroundColor(Color(red: 0.5, green: 0.69, blue: 1.0))
                        .underline()
                }
                .buttonStyle(.plain)
                .disabled(!busy.fieldAcceptsInput)
                .opacity(busy.fieldAcceptsInput ? 1 : 0.45)
            }
        }
        .frame(height: 18)
    }

    private func pasteFromClipboard() {
        HapticEngine.play(.textButtonTap)
        guard !isVerifying else { return }
        if let extracted = AvafliV2CodeEntry.extractCode(from: UIPasteboard.general.string ?? "") {
            clipboardNote = nil
            code = extracted
            // Submit here rather than from onChange: it does not fire for an
            // unchanged value (the same code already in the field), and when
            // it does fire next pass it sees submittedCode set and stays quiet.
            submittedCode = nil
            submit(extracted)
        } else {
            showClipboardNote(AvafliV2Strings.noCodeOnClipboard)
        }
    }

    private func showClipboardNote(_ text: String) {
        clipboardNoteToken += 1
        let token = clipboardNoteToken
        withAnimation(.easeInOut(duration: 0.15)) { clipboardNote = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.clipboardNoteDuration) {
            guard token == clipboardNoteToken else { return }
            withAnimation(.easeInOut(duration: 0.15)) { clipboardNote = nil }
        }
    }

    // MARK: Prize-claim email-ownership step (3.2.0)

    /// The small inline line above the field's messages: "Sending your
    /// code…", "Code sent", the verified beat, or a failed send with Retry.
    @ViewBuilder private func claimSendStatus(_ claim: AvafliV2ClaimCodeExtras) -> some View {
        if claim.verified {
            claimStatusText(AvafliV2Strings.verifyEmailSuccess)
        } else {
            switch claim.sendStatus {
            case .idle:
                EmptyView()
            case .sending:
                claimStatusText(AvafliV2Strings.claimCodeSending)
            case .sent:
                claimStatusText(AvafliV2Strings.claimCodeSent)
            case let .failed(message):
                VStack(spacing: 6) {
                    Text(message)
                        .font(AvafliV2Font.inter(13))
                        .foregroundColor(AvafliV2Color.errorRed)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(action: { HapticEngine.play(.textButtonTap); claim.onRetrySend() }) {
                        Text(AvafliV2Strings.claimCodeRetry)
                            .font(AvafliV2Font.inter(13, .bold))
                            .foregroundColor(Color(red: 0.5, green: 0.69, blue: 1.0))
                            .underline()
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func claimStatusText(_ text: String) -> some View {
        Text(text)
            .font(AvafliV2Font.inter(13))
            .foregroundColor(.white.opacity(0.75))
            .multilineTextAlignment(.center)
    }

    /// "Send a new code" — disabled, with a live countdown, until the
    /// server's `resendAvailableAt`.
    private func claimResend(_ claim: AvafliV2ClaimCodeExtras) -> some View {
        TimelineView(.periodic(from: Date(), by: 1)) { _ in
            let remaining = claim.resendSecondsRemaining(at: claim.now())
            let sending = claim.sendStatus == .sending
            Button(action: { HapticEngine.play(.textButtonTap); onResend() }) {
                if remaining > 0 {
                    Text(AvafliV2Strings.claimCodeResendCountdown(seconds: remaining))
                        .font(AvafliV2Font.inter(14))
                        .foregroundColor(.white.opacity(0.45))
                } else {
                    (Text("Didn't get it? ")
                        .foregroundColor(.white.opacity(0.65))
                     + Text("Send a new code")
                        .foregroundColor(Color(red: 0.5, green: 0.69, blue: 1.0))
                        .fontWeight(.bold)
                        .underline())
                        .font(AvafliV2Font.inter(14))
                        .opacity(sending ? 0.45 : 1)
                }
            }
            .disabled(remaining > 0 || sending || busy.resendDisabled)
        }
    }

    /// "Can't get to this email? Contact info@avafli.com" — the way out when
    /// the inbox itself is the problem.
    private var claimHelpLine: some View {
        Button {
            HapticEngine.play(.textButtonTap)
            if let url = URL(string: AvafliV2Strings.claimCodeHelpMailto) { openURL(url) }
        } label: {
            (Text(AvafliV2Strings.claimCodeHelp)
                .foregroundColor(.white.opacity(0.65))
             + Text(AvafliV2Strings.claimCodeHelpLink)
                .foregroundColor(Color(red: 0.5, green: 0.69, blue: 1.0))
                .underline())
                .font(AvafliV2Font.inter(13))
                .multilineTextAlignment(.center)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Drawer height (3.3.4 / 3.3.11)

/// 3.3.11: the one drawer sizing rule, kept pure so it is unit-testable.
/// Every screen is content-sized (min(content, cap)) except the winner claim
/// flow — its stepped form slides absolutely-positioned pages and needs a
/// definite height, and its splash / share pages are built around Spacers —
/// and whenever the in-experience legal webview sheet is up over the drawer.
enum AvafliV2DrawerSizing {
    /// The centred status screens (nothing to show / region / session /
    /// connection) have little content; this floor keeps them a credible
    /// drawer rather than a strip. Same value as the web SDK's `min-height`.
    static let statusFloor: CGFloat = 300

    /// The glide between two screens' heights: 0.32s ease-out, the web SDK's
    /// `height 0.32s cubic-bezier(0.2, 0.8, 0.3, 1)`. Not applied under
    /// Reduce Motion.
    static let heightAnimation: Animation = .easeOut(duration: 0.32)

    static func isContentSized(state: AvafliExperienceViewModel.State, legalSheetPresented: Bool) -> Bool {
        if legalSheetPresented { return false }
        if case .winnerClaim = state { return false }
        return true
    }

    /// A value that changes exactly when the drawer may want a new height:
    /// the screen (by case, not by associated values) and the legal sheet.
    static func layoutKey(state: AvafliExperienceViewModel.State, legalSheetPresented: Bool) -> String {
        let screen: String
        switch state {
        case .loading: screen = "loading"
        case .noActiveGiveaway: screen = "noActiveGiveaway"
        case .emailCapture: screen = "emailCapture"
        case .codeEntry: screen = "codeEntry"
        case .emailVerification: screen = "emailVerification"
        case .adoptionReentry: screen = "adoptionReentry"
        case .streak: screen = "streak"
        case .milestoneCelebration: screen = "milestoneCelebration"
        case .dailyConfirmed: screen = "dailyConfirmed"
        case .completed: screen = "completed"
        case .howItWorks: screen = "howItWorks"
        case .winnerClaim: screen = "winnerClaim"
        case let .error(error):
            switch error {
            case .geoBlocked: screen = "error.geoBlocked"
            case .authenticationRequired: screen = "error.authenticationRequired"
            case .network: screen = "error.network"
            default: screen = "error"
            }
        }
        return legalSheetPresented ? screen + "|legal" : screen
    }
}

/// Content-sized up to `cap` (iOS 16+; iOS 15 keeps the fixed height), or the
/// fixed `cap` for the screens that need a definite height. NOTE:
/// `.frame(maxHeight:)` is NOT usable for this — it stretches a flexible
/// child up to the max, the way `.frame(maxWidth: .infinity)` does — hence
/// the Layout below.
struct AvafliV2DrawerHeight: ViewModifier {
    let cap: CGFloat
    let contentSized: Bool

    @ViewBuilder func body(content: Content) -> some View {
        if contentSized, #available(iOS 16.0, *) {
            AvafliV2CapHeight(cap: cap) { content }
        } else {
            content.frame(height: cap)
        }
    }
}

/// Sizes itself to min(child's natural height, cap) and places the child at
/// exactly that height. The natural height is measured with NO height
/// proposed (3.3.11): a plain ScrollView then answers with its content's
/// height (what `.fixedSize()` relies on), so the capture and code screens
/// can keep one stable ScrollView — a TextField re-created by a ViewThatFits
/// swap would drop the keyboard mid-edit — and still report their content
/// height; the dashboard's ViewThatFits body answers with its natural
/// branch. When the content is taller than the cap the child is placed at
/// the cap and scrolls.
@available(iOS 16.0, *)
struct AvafliV2CapHeight: Layout {
    let cap: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let child = subviews.first else { return .zero }
        let limit = min(proposal.height ?? cap, cap)
        let natural = child.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
        return CGSize(width: proposal.width ?? natural.width, height: min(natural.height, limit))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let child = subviews.first else { return }
        child.place(at: bounds.origin, anchor: .topLeading,
                    proposal: ProposedViewSize(width: bounds.width, height: bounds.height))
    }
}
