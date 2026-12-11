# Changelog

## 3.4.7 — 2026-12-11

### Fixed
- **A new player's name is no longer lost on first launch.** The user profile the app passes to `configure` (first name, last name, phone, the app's own user id) is now sent after device registration has finished, not in parallel with it. On a brand-new install there is no session until registration completes, so the profile sent alongside it was skipped and the player showed up with no name until their next launch. Nothing the player sees changes.

## 3.4.6 — 2026-12-10

### Changed
- **Every open names its build.** `getActiveGiveaway` now sends `platformOS` and `sdkVersion` (the same two fields a daily claim has always sent). The Avafli dashboard’s "SDK version adoption" chart counts players who opened the SDK each week, by platform and version; builds before this one are counted from their check-ins only. Nothing the player sees changes; no new data about the player.

## 3.4.5 — 2026-12-10

### Added
- **Drawer views are reported.** The first time the giveaway drawer is on screen each day, the SDK tells the backend (`recordDrawerView`, fire-and-forget, nothing the player sees waits on it). This lets the Avafli and publisher dashboards separate players who opened the app with the SDK loaded, players who actually saw the drawer, and players who entered — so a drawer placed where nobody scrolls no longer looks like players who saw it and declined. Sent at most once per local day per device; the server also counts one view per player per day in the publisher's time zone. No new permissions, no new data about the player beyond the timestamp.

## 3.4.4 — 2026-12-08

(3.4.2 and 3.4.3 were web-only releases; iOS takes the web number.)

### Fixed
- **Consent checkboxes line up.** On the email capture screen the age-gate box and the marketing-consent box sat at different x positions: each row was shrink-wrapped and centred, so the short age line floated towards the middle while the wrapping marketing line hugged the left edge. Both rows are now full-width and leading-aligned, as on Android, Flutter and the web, and the whole row width is the tap target.


## 3.4.1 — 2026-12-08

### Fixed
- **Winner splash and share line read the prize as a thing.** "You've won:" showed the Day-1 strip's "Win 15,000 GEMS" / "Win a Trip to Italy"; it now reads "15,000 GEMS", "A Trip to Italy", "An iPhone 16", "A $500 Amazon Gift Card" (cash keeps "$1,000.00 CASH PRIZE"), and the share line reads "I just won a $500 Amazon Gift Card in {app}!" / "I just won $1,000.00 in cash in {app}!" instead of "I just won Win …". A description typed with a leading "Win " ("Win a Trip to Italy") drops it everywhere, so the Day-1 strip no longer reads "Win Win a Trip…". New `AvafliV2PrizeText.prizeName`, `wonHeadline`, `wonShareText`; the Day-1 capture strip and prize card are unchanged.

## 3.4.0 — 2026-12-08

### Added
- **Haptic feedback.** The experience now plays the patterns `HapticEngine` has carried since 2.x and nothing called: a light tap on every pill and CTA, on text links (Send a new code, Paste code, the legal links, how-it-works, back / cancel) and on the round icon buttons (close, ?, back); a selection tick on the checkboxes; success when an email or a 6-digit code is accepted and when the winner claim form is submitted; error on a wrong code, a failed submit or a failed resend; the celebration pattern (heavy, medium, success) when the day's entries land on the dashboard; a medium tap the first time the dashboard shows in a drawer open when there is nothing to celebrate (not on coming back from how-it-works, the legal pages or the claim flow). Taps fire on the gesture, before the network work. New `AvafliConfiguration.hapticsEnabled` (default `true`) turns every pattern off; nothing else changes. Devices without a Taptic Engine play nothing.
- **"Paste code" on the code screen.** When the clipboard holds a number a small underlined "Paste code" link appears under the field — the check uses `UIPasteboard.hasStrings` and `detectPatterns`, so the clipboard is not read and no paste banner shows until the tap. Tapping reads it, takes the six digits (a six-digit run anywhere in the text, or "482 913" / "482-913" with the separators removed), fills the field and submits. With nothing usable the line reads "No code on the clipboard" for 2.5 seconds; it is not the error path. Re-checked when the screen appears and whenever the app comes back to the foreground, so copying the code from Mail and switching back offers it.

### Changed
- **Code screen while checking.** VERIFY shows a spinner and "CHECKING…", dims to the disabled opacity and ignores taps, so it no longer looks tappable mid-check. The field ignores taps and edits while the check runs but keeps the keyboard (not `.disabled`). "Send a new code" is dimmed and disabled while a check or a resend is in flight; a resend no longer puts VERIFY into its busy state (new `isResendingCode` beside `isVerifyingCode`).
- **Typing and pasting the code.** Six digits submit exactly once per entry (a second submit needs the field cleared); "123 456" pasted straight into the field becomes 123456 and submits. A wrong code clears the field so the next digits start fresh; the error copy stays. The field is focused as the screen appears, so the keyboard and its one-time-code suggestion are up without a tap.
- Applies to the adoption code, the adoption re-entry, the email-verification and the winner-claim code screens alike.

### Docs
- README, Getting Started, Code Examples, the API Reference and DocC carry version 3.4.0; `hapticsEnabled` is in the README configure snippet and the API Reference.

## 3.3.11 — 2026-12-08

3.3.10 was skipped so the iOS SDK carries the same number as the web SDK 3.3.11.

### Changed
- **One drawer height rule for every screen.** The drawer is now exactly as tall as its content, capped at 90% of the screen, on every screen: the loading skeleton, the email form, the check-your-email code screen, the dashboard, how-it-works and the status screens (nothing to show, region, session expired, connection), which get a 300pt floor so they read as a drawer rather than a strip. The dashboard (3.3.4) and how-it-works (3.3.9) had been moved over one at a time; the rest still took the fixed 90%, so the drawer changed height from screen to screen and the code screen had a void under "Send a new code". The winner claim flow (its stepped form slides pages and needs a definite height) and the drawer under the in-app legal page keep the fixed height. iOS 16+; iOS 15 keeps the fixed drawer. Mirrors web SDK 3.3.10 and 3.3.11.
- **Legal lines under the form.** On the email form and the code screen the Official Rules / Privacy Policy lines and "Powered by" sit a few points under the button instead of being pushed to the bottom of a full-height drawer.
- **The drawer glides between heights.** Moving from one screen to another animates the drawer height (0.32s ease-out) instead of snapping. Off when Reduce Motion is on. The slide-in on open is unchanged.
- **Keyboard on the email and code screens.** While a field has focus the drawer grows towards the cap by the keyboard's height, so the field, the checkboxes and the button stay clear of the keys; the page scrolls when it has to. Closing the keyboard shrinks the drawer back to its content height. The screens keep one scroll view whatever their height, so focus is never lost mid-edit.

### Docs
- README, Getting Started, Code Examples and the API Reference carry version 3.3.11.

## 3.3.9 — 2026-12-08

3.3.7 and 3.3.8 were skipped so the iOS, web, Android and Flutter SDKs all carry the same version number from here on.

### Added
- **`hidePrizeHeadline` on the giveaway.** When an admin marks a giveaway's prize art as already carrying the prize text, the prize card drops the headline band under the image (the "WIN $X / CASH PRIZE" or "Win a … / $Y VALUE!" lockup). The card is then the stats strip and the whole 3:1 image. The band is kept whenever a sponsor-of-record line has to be shown, so the shared giveaway is unaffected, and the bundled default art always keeps its headline. The flag rides on the giveaway config the SDK already fetches and caches; no API change for publishers. Mirrors web SDK 3.3.8.

### Changed
- **How it works screen.** It now sits on the same gunmetal as the dashboard drawer (it was on the darker panel colour, which read as a different surface when the two screens swapped), and the drawer is sized to its content the way the dashboard has been since 3.3.4 — header, "HOW IT WORKS" strip, the three steps, tagline and button — instead of always 90% of the screen; a short phone hits the cap and the body scrolls (iOS 16+; iOS 15 keeps the fixed drawer). In visit mode the copy follows the streak mode throughout: step 1 ends "Every visit after that earns you more", step 3 is "KEEP COMING BACK" and the button reads "GOT IT - START EARNING" (steps 2 and 3 and the tagline already varied). Daily mode is unchanged. Mirrors web SDK 3.3.9.

### Docs
- README, Getting Started, Code Examples and the API Reference carry version 3.3.9.

## 3.3.6 — 2026-12-07

### Changed
- **Attribution line.** The line under the legal links on the entry form now reads “Powered by © <year> AVAFLI, LLC” (the year is computed at runtime), matching the website footer. Was “Powered by © Avafli”. No API change.

## 3.3.5 — 2026-12-07

### Added
- **`publisherUserId` on registration and email submit.** `AvafliUser(id:)` is now sent to the backend as `publisherUserId` with `registerDevice` and `submitEmail` (it already rode on `submitUserProfile`). The backend stamps it as `pub_user_id` and uses it as the fallback lookup when the device fingerprint misses, so a player your app already knows who shows up on a new device (new phone, reinstall with a cleared Keychain) resolves to their existing Avafli account — streak, entries and email — instead of starting over as a Day-1 stranger. New public `AvafliUser.publisherUserId: String?` says exactly what is sent: the trimmed `id`, or `nil` for `.guest`, a blank id and the SDK's own minted guest ids (`avafli_guest_…` / `winr_guest_…`), which identify an install, not a person. When it is `nil` the field is omitted and every request is byte-for-byte what 3.3.4 sent — publishers using `.guest` see no change. Mirrors web SDK 3.3.6 and the Flutter SDK. Nothing for the host app to do beyond passing your stable user id, which the integration already asks for.

### Distribution
- **Swift Package Manager is the only supported install.** CocoaPods Trunk became read-only on 2 Dec 2026 and accepts no new releases; the podspec stays in the repo for reference but is no longer published. README, Getting Started and DocC say so.

### Docs
- README §3, Getting Started and the API Reference explain what `AvafliUser.id` buys (cross-device recognition) and document `publisherUserId`; version lines 3.3.5.

## 3.3.4 — 2026-12-04

### Fixed
- **The dashboard drawer is content-sized.** It was a fixed 90% of the screen, which left a void under the legal links on tall phones and scrolled GOT IT below the fold on short ones. The dashboard drawer is now exactly header + prize card + rail + come-back bar + footer, capped at 90% of the screen; when the screen is shorter the body scrolls and GOT IT stays pinned (iOS 16+ via `ViewThatFits` and a cap-height `Layout`; iOS 15 keeps the fixed 90%). The capture and claim screens keep the fixed drawer they are designed around.

## 3.3.3 — 2026-12-04

### Fixed
- **A publisher's prize image is shown whole.** The prize card drew the stats strip over the top of the art and the prize headline (on a dark scrim) over its bottom, so a banner with its own title lost most of it. With a `prizeImageUrl` the card now stacks the stats strip, the image at 3:1 with nothing over it (a 3:1 banner fits exactly; other shapes are cropped to the centre), then the headline and value line in a black band below. The bundled default art keeps the full-bleed overlay design. Mirrors web SDK 3.3.3.
- **No "a" before a count in the prize headline.** "5,000 Gems" reads "Win 5,000 Gems", not "Win a 5,000 Gems"; a description that already starts with an article gets no second one.

## 3.3.2 — 2026-11-13

### Removed
- **`Avafli.optOut()` is no longer public** (now internal). **Breaking** for any host app that called it: remove the call — it will not compile. Product decision: a host app must not be able to erase a person's Avafli data. People delete their own data from the Privacy Policy screen inside the experience (**Delete my data & stop participating**, the legal webview's `avafli://delete` / `winr://delete` bridge), which still performs the same identity-wide erasure with the 24-hour rejoin and `optedOutUntil` handling. Nothing for the host app to do.

### Fixed
- **`present(completion:)` now delivers `.success(DailyEntryGrant)`.** Since the V2 auto-claim (3.0) the completion only ever received `.failure`: every claim ran through the auto-claim path, which never called back. It now fires once per presentation, on the main thread, the moment that presentation records today's entries — the auto-claim on open, the Day-1 claim after email submit, or a winner's silent claim behind the prize flow. Not called when nothing is claimed in that presentation (already claimed today, still on email capture, claim failed and queued for retry). `.failure` delivery is unchanged.
- **The local 6 PM streak reminder is cancelled once the backend accepts a push token** and is not re-armed on that install (the flag persists across launches), so a person with working server reminders no longer also gets the local nudge. The local fallback still covers devices without a token, and returns if APNs registration fails or permission is revoked. `PushNotificationManager.scheduleLocalStreakReminder()` is a logged no-op while a server token is registered.

### Docs
- README §4 "What the user sees" carries the account-deletion note; the host-app "Account deletion" section, the `optOut()` recipe and the DocC topic are gone. `present(completion:)`, push-reminder and `PushNotificationManager` docs updated; version lines 3.3.2.

## 3.3.1 — 2026-11-13

### Fixed
- Compiles on Xcode 15 / Swift 5.9 again: a trailing comma in `AvafliBranding.init` (Swift 6.1-only syntax) broke consumers building from source via SPM or CocoaPods.

### Docs
- README, Getting Started, API Reference and Code Examples re-verified against the public API: complete configure example with `#if DEBUG` sandbox/live keys, `present(completion:)`'s real semantics, the events actually emitted, `optOut()`'s 24-hour rejoin, claim window default (3 days, 1–60 per giveaway), testing checklist; DocC landing page.


## 3.3.0 — 2026-11-08

### Added

- **Shared giveaway sponsor disclosure.** The giveaway payload (the
  `giveaway` field of `registerDevice` and `getActiveGiveaway`) may carry
  `scope: "network"` and `sponsorDisclosure` (e.g. "Sponsored by Avafli LLC")
  when the SDK is serving the shared giveaway. The SDK shows the
  sponsor line as one small muted line directly under the prize wherever the
  prize is presented: the dashboard prize card (`AvafliV2PrizeCard`, which is
  also what auto-open / `present()` show) and the Day-1 email-capture prize
  strip (`AvafliV2CaptureView`). Both fields are optional and decode as nil
  when absent. No change for exclusive giveaways — nothing is drawn and the
  layout is untouched. Nothing for the host app to do.
- **Winner splash and claim screens show the sponsor line from the claim
  block.** The `prizeClaim` block (`PrizeClaimBlock`) now decodes the same
  optional `scope` / `sponsorDisclosure` pair, and the winner splash
  (`AvafliV2WinnerSplashView`) draws the sponsor line directly under the
  prize headline. Absent → nil, nothing mounts.

## 3.2.2 — 2026-10-19

### Fixed

- **A device whose account was reset on the server is no longer stuck on Day 1.**
  The SDK cached the "email submitted" flag, the streak snapshot and the
  adoption-code stamp and never re-checked them. When the account they
  described was deleted or reset server-side (data erasure, a database reset,
  a record that went away), the next `registerDevice` minted a fresh user and
  the SDK — still trusting the stale flags — skipped email capture and
  auto-claimed; the backend refused every claim with "email required" and
  nothing was ever recorded (Skape, Oct 2026). The server's answer now wins:
  a `registerDevice` that reports `isNewUser: true` drops every per-user key
  and any queued claim retry (a genuine first install has nothing to drop); a
  `registerDevice` or status response that reports `emailConsentStatus: false`
  with no parked adoption drops the email flag, so the drawer lands on email
  capture, whose Day-1 path claims right after the submit. Older backends that
  omit these fields leave local state alone; an opted-out account is left to
  the 24-hour rejoin. Mirrors web 3.1.10 / Flutter 3.2.2. Nothing for the
  host app to do.

### Added

- `RegisterDeviceResponse.emailConsentStatus` (the backend has always sent it).

## 3.2.1 — 2026-10-15

### Fixed

- **Infrastructure refusals are retried, not surfaced.** When traffic outruns
  warm backend instances the platform refuses the overflow with HTTP 429 or
  500 and a plain-text body (no callable JSON) for the ~10–30 s it takes new
  instances to arrive. The network client now classifies every non-2xx
  response: a 429/500/502/503/504 whose body is NOT a callable error is an
  infrastructure refusal and is retried up to 4 times with exponential
  backoff and full jitter (base 1 s, 2 s, 4 s, 8 s; each delay is
  `random(0, base)` + a 250 ms floor; a numeric `Retry-After` header is
  honoured up to 10 s; ≈15 s worst case). Only after the schedule is
  exhausted does the host app see the existing `.internalError("HTTP n")`.
  Callable errors — our own rate limits (`RESOURCE_EXHAUSTED`), resend
  cooldowns, geo, consent, already-claimed — are answers and are never
  retried here; the 401 refresh-once path, transport-failure handling and
  the offline queue's transport-only classifier (an exhausted refusal is
  still not queued — the server answered, it was just busy) are unchanged.
  Each retry is logged at debug level with status, attempt and delay.

## 3.2.0 — 2026-09-29

### Added

- **Prize claims: a six-digit code before the claim form.** Official Rules
  §7 — nobody receives a prize until they prove they control the inbox on
  file. When the backend's `prizeClaim.verification.required` is true, the
  winner splash's CONTINUE opens a code screen (the existing code-entry
  screen, with the masked address from the block) before the claim form:
  the code is requested on open (`sendClaimVerificationCode`, idempotent —
  a live code is re-used), the field auto-submits on the sixth digit and
  offers the system one-time-code autofill, and "Send a new code" is
  disabled with a live countdown until the server's `resendAvailableAt`.
  Winners who proved the inbox earlier go straight to the form. Nothing for
  the host app to do.
- **The server holds all state for the step.** The SDK persists nothing
  about it: a winner who closes the drawer, kills the app, switches device
  or reinstalls resumes from the fresh `prizeClaim` block — the code screen
  with the live code, a fresh code if it expired, or the form if already
  verified.
- **Every failure has a next action on screen.** A wrong code shows the
  tries left and empties the field; a dead code (expired / out of tries)
  is replaced by the server and announced as information, not an error; a
  failed send is inline with Retry and leaves the field usable; rate limits
  drive the resend countdown; a network failure keeps what was typed; an
  expired or withdrawn claim leaves the claim flow. The help line
  "Can't get to this email? Contact info@avafli.com" is always there.
- `submitPrizeClaim` now sends `supportsClaimVerification: true`. If the
  server answers `claim_verification_required`, every field the person
  typed is kept in memory through the code step and restored on the form.
- **Rejoin 24 hours after "Delete my data"** (Rules §9, Terms §5.2,
  Privacy §6). The cached opt-out now carries the moment it lifts
  (`optedOutUntil` from the server; this device's clock + 24 hours when the
  SDK performed the delete or the flag was cached by an older build). Once
  that moment has passed, `configure(_:)` and the next foreground clear the
  opt-out and every piece of the old session — auth and refresh tokens,
  user id, email-submitted flag, cached giveaway / streak / claim state,
  the once-per-day auto-open mark, the unregistered impression counter and
  the adoption stamps — and register the device as a brand-new participant.
  Before that moment nothing changes (`present()` stays a no-op). If the
  server still reports the opt-out, its time is adopted and the next try
  waits for it — never a loop.

- **Winners can always reopen a pending claim.** While the latest
  `registerDevice` / `getActiveGiveaway` response carries a pending
  `prizeClaim`, the auto-open is no longer held back by the once-per-day
  mark, the unregistered impression cap (no impression is counted) or
  `returningUsersOnly`. It opens on every cold launch, and on a foreground
  when 30 minutes have passed since the claim was last on screen (its own
  timestamp, `winr_last_claim_auto_present_<bundleId>`; a device clock set
  back behind it counts as expired). `holdAutoOpen()`, opt-out, suspension,
  the server kill switch and mode `never` are still respected — on `never`
  the publisher opens the winner flow with `Avafli.present()`. The drawer
  keeps the flag current (every `getActiveGiveaway` it receives, a
  submitted claim, a claim rejected as not the winner / already submitted /
  expired), so a submitted claim is back on the normal once-per-day rule.
- **A pending claim opens the drawer with no giveaway running.** A winner is
  drawn after their giveaway has ended; the auto-open and `present()` now
  open for the claim alone, the winner flow takes its prize text from the
  claim, and leaving it (close, the submitted confirmation, a claim that
  turned out expired or unavailable) dismisses the drawer instead of
  painting a dashboard or an empty state. Offline, it shows a connection
  message with RETRY.

### Changed

- The delete confirmation now reads: "This permanently erases your
  information and ends your participation. Entries and streaks are
  forfeited and cannot be restored. You can join again as a new participant
  after 24 hours."
- Callable error `details` (the machine-readable `reason` and its fields)
  now reach the prize-claim flow. Every other call sees exactly the errors
  it always has.

### Compatibility

- With no `prizeClaim.verification` block (an older backend, or the platform
  flag off) the claim flow is unchanged. No public API was added or changed.
- With no pending claim the auto-open and `present()` behave exactly as in
  3.1.4, including "no giveaway → nothing opens".
- A claim rejected on submit because its window expired or it was withdrawn
  now leaves the claim flow (it used to show a generic inline error).

## 3.1.4 — 2026-09-24

### Added

- **Publisher presentation control.** `AvafliConfiguration.autoOpen`
  (`AvafliAutoOpen`: `.always` — the unchanged default — `.returningUsersOnly`,
  `.never`) decides whether the drawer opens on its own; the server-side
  `experience.autoOpenMode` is honored too and the most restrictive of the
  two wins (the `autoOpenEnabled` kill switch always wins).
  `.returningUsersOnly` skips exactly the session in which the device
  registered for the first time (`isNewUser` on `registerDevice`; an older
  backend that omits it is treated as returning).
- **`Avafli.present()`** — publisher-initiated open (a button, a screen, the
  end of onboarding). Same guards as the auto-open, bypasses the once-per-day
  mark and the unregistered impression cap, never counts an impression,
  waits for an in-flight registration instead of racing it, and writes the
  once-per-day mark when the drawer closes so the auto-open won't double-pop.
- **`Avafli.holdAutoOpen()` / `Avafli.releaseAutoOpen()`** — defer the
  once-a-day auto-open through a boot flow (safe before `configure`,
  idempotent; nothing is burned while held).
- Device registration and analytics still run on `configure(_:)` in every
  mode — the mode only gates the drawer.

### Fixed

- **Token-refresh hardening (the Sept 24 cold-open failure).** Before any
  authed request the cached JWT's `exp` is checked and an expired (or
  within-60s) token is refreshed first instead of eating a guaranteed 401;
  concurrent callers — including the experience's own client — share ONE
  in-flight `refreshToken` round-trip; and a boot whose registration /
  giveaway fetch died on a flaky network is re-run on the next foreground
  before the auto-open check (a failed boot never writes the once-per-day
  mark or counts an impression).

## 3.1.3 — 2026-09-06

### Fixed

- **A parked cross-device link now opens on the code screen first.** A device
  that typed an email already owned by another device (and never entered the
  6-digit code) could paint the cached dashboard first, and — once the backend
  had echoed the shell user's consent on an earlier open — skip the code
  screen entirely on later opens and claim on the wrong record. The re-entry
  now runs before the email gate, the code screen is the first frame, and the
  consent echo is ignored while a link is parked.
- **Code re-sends are rate-limited** to once per 10 minutes across opens;
  "Send a new code" still always sends.

## 3.1.1 — 2026-09-02

### Fixed

- **Natural keyboard dismissal on every input screen.** All input scroll
  views (email capture, adoption / new-address OTP code entry, and every
  prize-claim step including the address form and post-submit story
  editor) now dismiss the keyboard interactively on drag-down —
  `.scrollDismissesKeyboard(.interactively)` on iOS 16+, with a scoped
  per-scroll-view `keyboardDismissMode = .interactive` equivalent on
  iOS 15 (never a global `UIScrollView.appearance()` proxy). This was the
  missing piece of the 2.9 keyboard-avoidance work: the number-pad screens
  (OTP, phone, zip) have no return key, so drag-down is their one natural
  dismissal affordance. Field scroll-into-view on focus and full
  reachability of content below the keyboard (VERIFY pill, "Send a new
  code", legal footers) were audited across all five input surfaces and
  were already handled by `.avafliKeyboardAvoiding()`; the keyboard-inset
  math is now extracted into a pure, unit-tested helper
  (`AvafliKeyboardObserver.overlap`) that clamps at 0 so no stale inset or
  blank gap can survive dismissal.

## 3.1.0 — 2026-09-01

### Added

- **Offline resilience: same-day automatic retry of registration/claims on
  connectivity regain; offline analytics event buffering.** A NETWORK-class
  failure (offline/timeout — never a backend rejection) of `registerDevice`
  or `claimDailyEntries` now persists a pending intent and retries it
  automatically on connectivity regain (`NWPathMonitor`), app foreground,
  and a capped exponential backoff (hard max 5 attempts per session). The
  intent is dropped when its local calendar day ends — cross-midnight
  replay is deliberately out of scope (server-authoritative day windows).
  Duplicate retries are safe: the backend dedups daily claims and an
  "already claimed" answer is treated as success. Publisher analytics
  events emitted while offline are buffered (bounded ring buffer of 100,
  persisted) and flushed on reconnect / next launch carrying their
  original timestamps (`original_timestamp` / `original_timestamp_ms`).
  No new UI — an open experience reconciles through the existing refresh
  path when a queued claim lands.


## 3.0.3 — 2026-09-01

### Changed

- **"WE HAVE A WINNER!" banner is now server-flag-gated and hidden by
  default.** The dashboard shows the banner (and the winners dialog behind
  its + button) only when the admin-set
  `sdkConfig.experience.winnerBannerEnabled` flag is `true` AND the giveaway
  carries a `latestWinner` — absent or `false` hides it (Aug 31 GTM decision:
  keeps the GOT IT button above the fold on mobile). Same contract as the
  web, Android, and Flutter SDKs.

### Docs

- README and docs now show the current API key prefixes
  (`avafli_test_` / `avafli_live_`).
- README and MONITORING.md rewritten in a plain professional tone; the
  rename-era "Migrating from WINR SDK 2.x" section is removed (the 3.0.0
  CHANGELOG entry keeps the migration table).


## 3.0.2 — 2026-08-31

### Changed

- **Legal pages now load from sdk.avafli.com; no winrmedia.com references
  remain.** The hardcoded privacy policy URL is now
  `https://sdk.avafli.com/sdk/privacy` (still loaded in-app with `?app=1`).
  Official Rules URLs remain server-fed and are unaffected. The legacy
  `winr://delete` bridge scheme is still accepted alongside `avafli://delete`.


## 3.0.1 — 2026-08-28

### Removed

- **IDFA collection and the App Tracking Transparency prompt.** The SDK no
  longer imports AdSupport/AppTrackingTransparency, never requests tracking
  authorization, and sends no advertising identifier. The backend `maid_id`
  field remains optional-absent on the wire for a future opt-in attribution
  feature.

### Audited

- **Streak accounting audit** — no data-flow changes needed on iOS; verified
  correct.


## 3.0.0 — 2026-08-25

**Brand rename: WINR → Avafli.** No behavioral changes — 3.0.0 is 2.9.5
with every public and internal type, file, module, and install coordinate
renamed to the Avafli brand. The major bump exists because every public
symbol changed name.

### Migration (one screen)

Update your install coordinates, then let the compiler walk you through
the renames — every one is mechanical (`WINR` prefix → `Avafli`):

| 2.9.x (old) | 3.0.0 (new) |
|---|---|
| `pod 'WINRSDK'` | `pod 'AvafliSDK'` |
| SPM `https://github.com/AVAFLI/winr_ios_sdk.git` | SPM `https://github.com/AVAFLI/avafli_ios_sdk.git` |
| `import WINRSDK` | `import AvafliSDK` |
| `WINR.configure(config)` | `Avafli.configure(config)` |
| `WINR` (static entry point: `demoWipeIdentity`, `didReceiveFCMToken`, `registerForPushNotifications`, …) | `Avafli` |
| `WINRConfiguration` | `AvafliConfiguration` |
| `WINRUser` (incl. `.guest`) | `AvafliUser` (incl. `.guest`) |
| `WINROptions` | `AvafliOptions` |
| `WINREnvironment` | `AvafliEnvironment` |
| `WINRError` | `AvafliError` |
| `WINRConstants` (`sdkVersion` now `"3.0.0"`) | `AvafliConstants` |
| `WINRBranding` | `AvafliBranding` |
| `WINRLogo` | `AvafliLogo` |
| `WINRAnalyticsEvent` | `AvafliAnalyticsEvent` |
| analytics event names `winr_registration`, `winr_experience_opened`, `winr_experience_closed`, `winr_daily_entry_claimed`, `winr_bonus_entry_claimed`, `winr_streak_milestone`, `winr_prize_won`, `winr_badge_earned`, `winr_winner_claim_shown`, `winr_prize_claim_submitted` | same names with the `avafli_` prefix |
| share-link UTM `utm_medium=winr_share` | `utm_medium=avafli_share` |
| guest id prefix `winr_guest_…` (new mints) | `avafli_guest_…` — an id already persisted by 2.9.x keeps its `winr_guest_` value; stored ids are NOT rewritten |

`LoggingLevel`, `AnalyticsAdapter`, `PushNotificationManager`, and every
other unprefixed public type are unchanged. The analytics/UTM/guest wire
renames land in 3.0.0 across all platform SDKs (iOS, Android, web) — the
backend neither validates nor aggregates these values, and 3.0 is the one
breaking-change window. Update any downstream dashboards or funnels that
filter on the old `winr_*` event names.

### What deliberately did NOT change

- **Persistence keys** (keychain service `com.winr.sdk`, `winr_*`
  keychain/UserDefaults keys such as `winr_guest_id` and
  `winr_marketing_consent`): upgrading from 2.9.x keeps the user's
  identity, streak, and tokens. Stored values — including an existing
  `winr_guest_…` id — are not rewritten.
- **Legal URLs** stay on `winrmedia.com` (domain migration is a separate
  later step). The privacy webview's delete bridge now intercepts BOTH
  `winr://delete` (what the live privacy page emits) and `avafli://delete`
  (future-proofing).
- **API key formats** (`winr_live_…` / `winr_test_…`) are unchanged.

### Upgrade policy

2.9.x remains fully functional against the same backend but is frozen —
no further releases on the WINRSDK coordinates. All future work ships as
AvafliSDK 3.x.

## 2.9.5 — 2026-08-18

- **Removed the redundant Privacy choices link from How-it-works** — the
  Privacy Policy links on the capture sentence and the legal rows keep the
  delete path findable (all opening the in-app privacy webview).

## 2.9.4 — 2026-08-18

- **Legal pages open in-app** — Official Rules and Privacy Policy now
  present inside the experience in a WKWebView sheet (gunmetal chrome,
  slim title header with an X, loading spinner, retryable error state)
  instead of kicking the user out to Safari. Every legal link routes
  there: the capture sentence's inline links, the OFFICIAL RULES •
  PRIVACY POLICY rows (dashboard, code entry), and the how-it-works
  privacy entry point. Rules loads the giveaway/sdkConfig `rulesUrl`;
  Privacy loads the WINR privacy URL with `?app=1` appended (built with
  URLComponents, so a base URL already carrying a query is extended
  correctly).
- **Delete-my-data moves into the privacy page** — loaded with `?app=1`,
  winrmedia.com/sdk/privacy renders its own delete section; using it
  navigates to `winr://delete`, which the SDK intercepts in the
  webview's navigation delegate (no URL-scheme registration required of
  the host app) and hands to the EXISTING destructive opt-out
  confirmation + authenticated erasure. The confirmation dialog now
  renders at the experience root so the bridge can raise it from any
  screen. The intermediate native "Privacy choices" dialog (policy link
  + red delete) is deleted; the muted "Privacy choices" entry point on
  how-it-works stays and now opens the Privacy Policy webview directly.
- **Share-link UTM tagging** — when the publisher's `shareUrl` is included
  in a share action, the SDK appends `utm_source={network}&utm_medium=winr_share`
  ({network} = x | facebook | instagram | snapchat | tiktok, per the tapped
  button; system-share-sheet paths keep their network's value). Built with
  URLComponents so URLs with existing query strings are extended correctly,
  and a shareUrl that already carries a `utm_source` param is left untouched
  (publisher tagging wins). Share-text URLs only — nothing else changes.

## 2.9.3 — 2026-08-17

- **Claim review drops the legal sentence** — the "By submitting, you agree
  to the / Official Rules / Privacy Policy" sentence and its links are
  removed from the "ALMOST DONE!" review screen entirely (Ryan's call,
  Joe's updated Figma). The screen now carries only the optional likeness
  checkbox, SUBMIT, and the "secure and encrypted" note. Other screens'
  legal links are unchanged.
- **Likeness checkbox names the actual publisher** — "I authorize
  {publisher} and its promotional partners…" instead of "this app's
  publisher". The name comes from the new server-fed `sdkConfig.appName`,
  falling back to the host app's bundle display name (same source as the
  share line), and only then to the old generic wording.
- **Winner splash confetti** — the CONGRATULATIONS splash now plays the
  V2 celebration confetti emitter over the whole screen on appear (Joe's
  dedicated Confetti overlay, frame 5369:5594) plus a one-shot
  confetti-burst on mount, matching Android / Flutter / web. Both layers
  are non-blocking.
- **Blue top glow gone from every screen** — the radial primary-color
  top glow (`WINRV2TopGlow`) is removed from its last remaining screen,
  the adoption code-entry ("CHECK YOUR EMAIL"), which now uses the same
  flat gunmetal drawer background the capture screen got in 2.9.0. The
  now-unused component is deleted. The winner-flow gold sparkle prize
  art is content, not the gradient — untouched.
- **Claim confirmation matches Joe's frame (5386:5807)** — the
  "YOUR PRIZE CLAIM HAS BEEN SUBMITTED" screen now plays the celebration
  confetti on appearance (drifting field + one-shot burst, non-blocking);
  the "3-5 Business Days" card is a solid gunmetal card with a subtle
  border (shared with the splash's info card) instead of translucent
  gray, with the envelope ring and "3-5 Business Days" in the publisher
  primary accent (already accent-tokened); and the gold winner card's
  OFFICIAL / WINNER labels render in the publisher primary accent — the
  card's gold body and typography stay.
- **Capture screen brand tinting** — in "VISIT. EARN. WIN." the word
  "EARN." (with its period) now renders in the publisher's primary brand
  color; and both checkboxes (18+ confirm, marketing consent) are tinted
  the primary color — checked is a primary-filled box with a contrasting
  check (white or dark, picked by luminance), unchecked keeps a
  primary-tinted outline.

## 2.9.2 — 2026-08-14

- **Single legal surface on email capture** — the capture screen's legal
  sentence now carries "Official Rules" and "Privacy Policy" as underlined
  tappable links, and the separate OFFICIAL RULES • PRIVACY POLICY links row
  is removed from that screen only. The "Powered by © WINR Media"
  attribution stays; every other screen keeps its links row.
- **Privacy Policy links now open the privacy policy** — every "Privacy
  Policy" link (capture sentence, legal-links rows, claim review, privacy
  choices) used to open `rulesUrl`; they now open the WINR privacy policy
  (`https://winrmedia.com/sdk/privacy`). "Official Rules" keeps `rulesUrl`.
- **Legal block anchored to the bottom of the capture screen** — the legal
  sentence and attribution now sit at the drawer's bottom edge instead of
  directly under the CLAIM button. On short screens or with the keyboard up
  the page keeps a minimum gap and scrolls as before — no overlap with the
  button.

## 2.9.1 — 2026-08-14

- **Official brand share icons** — the claim flow's "Share on Social Media"
  row (X / Facebook / Instagram / Snapchat / TikTok) now renders the official
  WINR brand glyph set from the Figma exports, replacing the hand-drawn
  stand-ins. Glyphs are drawn in-code from the exact SVG path data via a
  minimal path-data parser Shape — no image assets added, sizing and share
  behavior unchanged.

## 2.9.0 — 2026-08-14

Keyboard-safe forms everywhere, a streamlined claim flow with a post-submit
share step, in-experience privacy choices, and adoption re-entry.

- **Keyboard avoidance on every text-input screen** — email capture, code
  entry, and every claim step (including the story editor) now keep the
  focused field visible above the keyboard, via a shared keyboard observer
  with scroll-content padding and scroll-to-focused-field. Root cause: the
  drawer root's `ignoresSafeArea()` had swallowed SwiftUI's built-in
  keyboard avoidance.
- **Flat capture background** — the email-capture screen swaps the blue
  radial glow for the same flat gunmetal background as the dashboard drawer.
- **Claim review down to one checkbox** — the accuracy and rules checkboxes
  are gone (the rules/privacy links stay tappable); what remains is a single
  optional likeness/promo checkbox, default unchecked, with submit always
  enabled. The choice is always sent as `promoConsentGranted`.
- **Share step after submit** — "Please share a little" now comes after the
  claim submits, so closing it loses nothing: a typed story rides the new
  `attachClaimStory` callable (fire-and-forget with one retry, deduped).
- **Social share intents** — X opens the tweet intent with prefilled text;
  Facebook opens the sharer with the configured link (falling back to the
  system share sheet when none is set, since the sharer ignores prefilled
  text by design); Instagram, Snapchat, and TikTok use the system share
  sheet with the share line — no platform gets a pretend prefill.
- **Publisher `shareUrl`** — publishers can configure a share link that is
  appended to the X post, drives the Facebook sharer, and rides along in the
  system share text.
- **Address autocomplete (optional)** — when a publisher configures
  `sdkConfig.placesApiKey`, the claim address step's street field suggests US
  addresses via Google Places (API New) as you type: up to 5 debounced
  suggestions in the dark claim styling with a "powered by Google" row, and a
  tap fills street/city/state/zip (all still hand-editable). No key → the
  plain street field, exactly as before; any Places failure degrades silently
  to plain typing.
- **Zip field fix** — widened so all five digits fit past the field's inner
  padding instead of clipping.
- **Privacy choices surface** — delete-my-data moves off the how-it-works
  screen into a dedicated "Privacy choices" surface (policy link + delete
  action with the existing confirmation).
- **Adoption re-entry** — a user who backed out of adoption mid-flow is no
  longer dead-ended: an `adoptionPending` flag on register/getActiveGiveaway
  triggers the new `restageAdoption` callable on open, then the code-entry
  screen with "pick up where you left off" copy; resend re-stages too.
- **Build fix** — removed stale `amazon.json` references from the Xcode
  project (the file was deleted earlier but stayed in the Resources phase).

## 2.8.0 — 2026-08-13

- `WINRConfiguration.environment` now defaults to `.production` — omit it; sandbox API keys (`winr_test_…`) are the supported way to test.
- Public-repo Swift package builds standalone (conditional test target).
- Removed a stray resource that warned in every consuming project.
## 2.7.0 — 2026-08-11

2.7.0 — "Verify your email" soft-verification: a persistent chip on the streak
dashboard lets users confirm a newly-typed email (reusing the code screen); never
blocks daily play, only prize-draw eligibility.

## 2.6.3 — 2026-08-11

2.6.3 — firstName/lastName are now optional on WINRUser; pass only the identity
data you have and the SDK captures the rest (email via the capture screen).

## 2.6.2 — 2026-08-11

2.6.2 — age-gate text honors publisher config; push notifications functional on
Android/web; resend keeps the code screen; error screens pick up publisher
branding.

- **Age-gate copy honors server config** — the email-capture age checkbox now
  renders the publisher's `ageGateText` when present, and otherwise builds the
  label from `ageGateMinAge` ("I confirm I am {minAge} years of age or older",
  default 18). The minimum age is never hardcoded when config says otherwise.
- **Resend keeps the code screen** — requesting a new adoption code no longer
  flips back to email capture first, so a failed resend shows an inline error on
  the code screen instead of stranding the user. The original age/marketing
  consents are reused, never fabricated or reset.
- **Impression counter matches web/Flutter** — the unregistered auto-open
  impression is counted only after presentation is committed (a presenting view
  controller exists), so a suppressed open never burns an impression.
- **Error screens pick up publisher branding** — the empty, geo-blocked, and
  session-expired screens now use the publisher accent color instead of WINR
  blue, matching the dashboard screens.
- **Three-way adoption-code error taxonomy** — an expired code and a
  too-many-attempts lockout now show distinct messages (from the backend's
  `deadline-exceeded` / `resource-exhausted` errors); other failures keep the
  generic "that code didn't match" copy.

## 2.6.1 — 2026-08-11

In-experience privacy opt-out (delete my data); District of Columbia added to
the prize-claim form.

- **Privacy choices** — the how-it-works ("?") screen gains a muted "Privacy
  choices" link. It raises a destructive confirmation ("Delete my data & stop
  participating"); confirming performs the existing RTD opt-out
  (`WINR.optOut()`), shows "Your data has been deleted.", and dismisses the
  experience. Failure keeps the confirmation up with "Something went wrong.
  Please check your connection and try again." — never a pretended success.
- **District of Columbia** in the prize-claim state dropdown, per the official
  rules' "50 states and the District of Columbia".

## 2.6.0 — 2026-08-10

User-facing error messaging per the Master Field List; honest failure states —
no fabricated claim success.

- **Inline field validation** with mandated copy, centralized in
  `WINRV2Strings`:
  - Email capture: "Please enter a valid email address." under the field,
    shown only after the field is touched or a submit attempt — never while
    typing the first characters.
  - Winner claim step 1: "Please enter a valid first name." / "Please enter a
    valid last name." on a continue attempt (unicode letters, spaces,
    apostrophes, hyphens, periods; max 50).
  - Claim phone stays optional, but a non-blank value must be a valid US
    10-digit number ("Please enter a valid 10-digit mobile number."); the
    normalized 10 digits are what gets submitted.
- **No fabricated claim success** — a transport failure during the daily claim
  no longer fakes a local success and celebrates an entry that was never
  recorded. The dashboard shows the honest unclaimed state with "We couldn't
  record today's entry. Check your connection and try again." and a TRY AGAIN
  affordance.
- **Duplicate same-day entry** (claim rejected as already-claimed when local
  state didn't know, e.g. another device claimed first) now shows a transient
  dashboard notice: "You've already entered today. Come back tomorrow to keep
  your streak going!"
- **Geo-blocked** backend rejections render a dedicated "Not available in your
  location" state instead of the generic empty state.
- **Session expired** (silent token refresh failed) renders "Your session has
  expired. Please try again." with a RETRY button that re-registers and
  reloads — no longer collapsed into the empty state.
- **Failed email submits stay on the capture screen** with "Something went
  wrong sending your email. Please try again." and a retry; consent is now
  recorded only after a confirmed submit (previously it was persisted before
  the network call, so a failed submit skipped the capture screen forever).
- Raw `WINRError`/backend error text is never rendered to users; all other
  errors keep the friendly empty state.

## 2.5.1 — 2026-08-10

Consent correctness and cross-device security.

- **Marketing consent checkbox starts UNCHECKED** — consent is an affirmative
  act (pre-ticked boxes are invalid under GDPR and disfavored by US state
  regulators). Declining still blocks nothing.
- **Email pre-fill**: pass your signed-in user's email via `WINRUser.email` and
  the capture screen shows it read-only — the address the user consents for is
  always one they proved to you. Malformed values fall back to the editable
  field.
- **Guest sessions**: no account system, or the user is signed out? Use the
  guest sentinel (or omit the user on web). The SDK mints a stable per-install
  `winr_guest_…` id for attribution; re-configure with the real user later and
  the streak carries over.
- **Verified adoption**: typing an email that already belongs to an existing
  WINR account now requires a 6-digit code sent to that inbox before the
  streak transfers to the new device. Fresh signups and pre-filled partner
  emails never see it.

## [2.5.0] - 2026-08-06

### Breaking

`WINR.deleteAccount()` is **removed**. Use `WINR.optOut()`.

It called a backend hard-delete that wiped the user's entry records. Those
records are the evidence that a drawing was fair, and destroying them is not
what erasure requires — GDPR Art. 17(3) exempts data needed for legal claims.
It also left no tombstone, so delete-and-re-register farmed unlimited entries,
and it never touched prize-claim records, leaving a winner's name, address and
phone orphaned after the account pointing at them was gone.

`optOut()` is the complete path: identity-wide, scrubs prize-claim PII too,
tombstoned so it survives a reinstall, and it keeps de-identified records as
proof the prize went to a real eligible person.

### Removed

Dead rewarded-video client code. The backend endpoint it called was deleted —
it granted a second daily batch of entries and no SDK had invoked it since the
V2 rebuild.

## [2.4.0] - 2026-08-05

Consent capture. The 18+ checkbox has always been on the capture screen but its
value was never transmitted, and there was no way for a user to say whether the
publisher could market to them. Both are now real, transmitted, stored values.

### Added
- **A marketing-consent checkbox on the email-capture screen**, directly under
  the age gate. It governs one thing: whether the publisher may send this
  person marketing email. It is **pre-checked** — unlike the age box, which
  stays unchecked because confirming your age has to be an affirmative act.
  Copy comes from the publisher's `emailConsentText` config (nested
  `copy.emailCapture.emailConsentText`, then the flat legacy field), which the
  backend fills in with the publisher's own name — "I agree to receive
  marketing emails from Acme". The bundled fallback, used only before any
  config has been fetched, is "I agree to receive marketing emails from this
  app". Both checkboxes render through one shared builder, so their box size,
  tint, spacing and tap target cannot drift apart.
- **`submitEmail` now sends `ageConfirmed` and `marketingConsent`** carrying
  the real checkbox states. The backend stores both with timestamps, plus the
  consent-text version and the verbatim copy shown, so an audit can prove what
  was agreed to.

### Changed
- **Declining marketing changes nothing about the giveaway.** The submit button
  is gated on age + a valid email exactly as before; the marketing box is
  deliberately excluded from that check. A user can untick it and still enter
  every day — and if they win, they are still contacted, because winner contact
  is operational and no checkbox governs it.

## [2.3.3] - 2026-08-05

Load-experience defects found testing the SDK inside a real publisher app.

### Fixed
- **The drawer no longer sits on a spinner for seconds.** It auto-opens ahead
  of its sequential network calls (registerDevice → getActiveGiveaway →
  claim). When the device already has a cached giveaway and streak, the real
  dashboard now paints IMMEDIATELY from that cache and the fresh response
  reconciles silently in place — the same no-replay reconcile the celebration
  staging already used (a celebration staged after the cache render still
  fires exactly once; the come-back bar now accepts a late-arriving toast
  rather than missing it). A local streak-engine failure after a successful
  cache render no longer replaces the live dashboard with an error screen. The
  email-capture gate is unchanged: an unconsented user never sees a cached
  dashboard.
- **Cold start shows a skeleton, not a bare spinner.** With nothing cached to
  paint, the loading view is now a pulsing block-out of the real layout (grab
  handle, header, prize card, three streak tiles, come-back bar, CTA pill) in
  the drawer's own gunmetal instead of a centered `ProgressView` and
  "Loading…". One shared pulse, so it reads as a single surface breathing.
- **The prize image arrives with the card instead of popping in after it.**
  The publisher's `prizeImageUrl` (and logo) are now decoded into an image
  cache as soon as the SDK learns the giveaway config — at registration and on
  every giveaway refresh, alongside the existing confetti-GIF prewarm — so the
  card normally paints its art on its first frame. `AsyncImage` is replaced by
  a warmer-backed view that reads the cache synchronously: a cold URL fades in
  over ~200ms against the card's dark background rather than flashing, and a
  broken one falls back to the bundled cash hero. Warmed URLs are tracked so
  repeat refreshes are no-ops, and a failed URL is dropped so it can retry.
- **No "0 Total Entries" first frame.** With the dashboard mounting instantly,
  the stats strip's count-up (which seeded itself in `onAppear`) and the view
  model's display total (which fell through to a zero placeholder until the
  network landed) both painted a 0 for a frame. Both are now seeded from the
  persisted streak state.
- **Cached email-consent flag is set on a successful email submit**, not only
  by the next `getActiveGiveaway`, so the auto-present engine's unregistered
  impression cap can never briefly apply to someone who just registered.

## [2.3.0] - 2026-08-04

### Added
- **Winner prize-claim flow (stepped, masked email)** — when the backend marks the user as the drawn winner (`prizeClaim.status == "pending"` on `getActiveGiveaway`), the drawer opens on the winner splash instead of the dashboard: CONGRATULATIONS! + prize strip → a 4-step claim form with a persistent header, "STEP N OF 4" label, and connected accent progress dots (1. TELL US ABOUT YOURSELF — name, the locked masked winning email from `prizeClaim.maskedEmail`, optional phone; 2. WHERE SHOULD WE SEND YOUR PRIZE? — address with 50-state picker; 3. SHOW OFF YOUR WIN! — optional photo; 4. PLEASE SHARE A LITTLE — optional story + social share row) → ALMOST DONE! review with three required consent checkboxes → `submitPrizeClaim` → confirmation with the gold OFFICIAL WINNER card and RETURN TO APP. Appears automatically; no integration work. The daily auto-claim still fires silently while the flow is up, and an already-submitted claim shows the normal dashboard.

### Changed
- **First-frame celebration beat** — on a claim-day open the dashboard mounts with a PREDICTED grant already staged from the pre-claim status (ladder math mirrors the backend), so the celebration is the first visible frame; the real claim runs in the background and reconciles totals/streak silently in place (no second celebration; failures settle back to server truth quietly). The 2.2.0 "CLAIM N ENTRIES" tap is gone — nothing to press, the pill reads GOT IT throughout, and only the Day-1 "You're in!" welcome modal remains.
- **Toast-first come-back bar, new copy** — on celebration opens the bar's first visible state is the "YOU'RE ON A ROLL! / Your {N} entries have been added automatically." toast; it holds ~2.5s, then slides once to the resting come-back pitch. Non-celebration opens rest on the pitch.
- **Reveal-beat tile: confetti-burst explosion + restored check/confetti** — the active day tile keeps the original drawn draw-on check, falling-confetti field, and glow, now topped by a one-shot confetti-burst GIF explosion that overflows the tile (the big-check tile-burst GIF was rejected and removed). The burst fires only on the reveal, never on a same-day reopen.
- **Count-up total with burst** — Total Entries counts up (ease-out, ~0.7s) and pops a confetti burst as it lands.
- **Prize card — the Delta A/B visuals** — dark and full-bleed: the prize image fills the whole card, the streak/total-entries stats sit in a solid black strip inside the top edge, and the headline overlays the bottom over a black→transparent scrim, in two layouts (A: right-aligned "WIN $1,000 / CASH PRIZE" for cash; B: centered "Win a {Prize}" + accent value line otherwise).

### Removed
- The `lottie-ios` dependency (nothing in the shipping V2 experience used it; it also broke `pod trunk push` at the link step), along with the dead `WINRLogo.lottie` / `.remoteLottie` cases.

## [2.2.0] - 2026-08-04

### Changed (BREAKING UX)
- Day 2+ reveal flow: the auto-claim still fires silently on open, but the UI
  now holds the previous day's numbers behind a "CLAIM N ENTRIES" pill; the tap
  reveals the celebration in place (tile check + confetti, streak/total advance)
  and the pill becomes GOT IT. No celebration modal for returning users.
- Day-1 celebration modal's GOT IT now closes the whole experience.
- Email-capture CTA renamed to "CLAIM MY N ENTRIES".

All notable changes to the WINR SDK will be documented in this file.

## [2.1.0] - 2026-08-04

### Removed (BREAKING)
- Manual `present()` / `present(from:)` and the public `isAvailable` check — the experience is exclusively auto-opened by the SDK (once per calendar day). `configure(_:)` is the entire integration; publishers can no longer launch the experience manually.
- `WINREnvironment.staging` and `.qa` — production-only; no staging/QA infrastructure exists (the removed cases silently pointed at production).

### Fixed
- Docs: push reminders are delivered via FCM (Firebase service account uploaded in the dashboard) with a local-notification fallback — not via an APNs certificate.

## [2.0.0] - 2026-08-03

### Added
- **V2 experience** — full rebuild to the WINR-High-V2 Figma design: gunmetal bottom drawer over the host app (dim backdrop, rounded top corners, spring slide-up), bundled Inter/Oswald fonts, prize card with cash lockup / prize headline, horizontally scrolling streak rail with accelerator milestone tiles, come-back bar, and how-it-works screen
- **Auto-open** — the experience presents itself on the first app-open of each calendar day (launch + foreground), always on; respects the server kill switch (`sdkConfig.experience.autoOpenEnabled`), the unregistered impression cap (default 3), and RTD opt-out
- **Auto-claim** — daily entries are claimed automatically when the experience opens; a celebration modal (looping confetti, animated checkmark) confirms the grant
- **Winner announcements** — "WE HAVE A WINNER!" banner and winner dialog, driven by the giveaway's `latestWinner`
- **Visit mode** — `streakMode: "visit"` giveaways use a never-resetting streak with visit-based copy, for low-frequency apps
- **Ladder accelerators** — streak ladder math mirrors the backend exactly, including milestone accelerators beyond the explicit ladder
- **RTD opt-out** — new `WINR.optOut()` tombstones the person on the backend and permanently silences the experience on the device

### Changed
- Branding is server-driven and limited to logo, prize image, and primary color; the V1 theming/copy/media system is gone
- `WINR.present` is now optional — the default integration is `configure(_:)` only

### Removed (BREAKING)
- Rewarded-video/bonus entry flow (provider options, bonus claim UI)
- The `autoPresent` option — auto-open is always on (server kill switch replaces it)
- V1 server-driven copy/media theming

## [1.2.0] - 2026-02-18

### Added
- **Push Notifications**: `PushNotificationManager` with APNs token registration (no Firebase Messaging dependency), local notification fallback, `WINR.registerForPushNotifications()` public API
- **Streak Reminders**: `sendStreakReminders` scheduled Cloud Function — notifies users who claimed yesterday but not today
- **Winner Fulfillment**: Full winner lifecycle tracking — `winners` collection with status flow (selected → notified → claimed → fulfilled → expired), `updateWinnerStatus` and `getWinners` admin-only functions
- **Winner Notification**: `selectWinner` now creates winner doc and sends push notification to winner

### Backend
- New Cloud Functions: `registerPushToken`, `sendStreakReminders`, `updateWinnerStatus`, `getWinners`
- Total Cloud Functions: 13

## [1.1.0] - 2026-02-18

### Added
- **Milestone Badges**: Server-configurable streak milestones (5 days +10 bonus, 15 days +50 + Silver, 25 days +200 + Gold), badges tracked on user doc, `.milestoneCelebration` state in SDK
- **Anti-Spam/Anti-Cheat**: Rate limiting per IP hash (10 req/min) and per user (5 claims/min), claim velocity check (1s dedup), suspicious activity flags (ip_mismatch, timezone_drift), admin ban system (`isBanned` field)
- **Certificate Pinning Fix**: ASN.1 DER header prepending for correct SPKI hash verification, pin rotation support (array of current + backup pins), default enabled
- **Analytics Default Implementation**: `ConsoleAnalyticsAdapter` with `os_log`, `WINRAnalyticsEvent` constants for all key events, convenience extension methods on `AnalyticsAdapter` protocol
- **Developer Documentation**: Comprehensive `GETTING_STARTED.md`, `API_REFERENCE.md`, `CODE_EXAMPLES.md` (14 real-world examples)
- **Unit Tests**: 12 test files (~1,700 lines) covering registration, token refresh, streaks, prize capping, geo-fence, analytics, email validation, age gate, keychain, giveaway config

### Fixed
- **Weekly Reset**: Changed from Monday-based to Sunday midnight UTC per UX Runtime Spec
- **Prize Capping**: `maxTotalEntries`, `maxPrizesPerPeriod` + `prizePeriodDays` (rolling window), `maxPrizeValue` enforcement in `claimDailyEntries`

### Backend
- New Cloud Function: `antispam.ts` module with rate limiting and suspicious activity detection
- `antispam` Firestore collection for rate limit tracking with TTL
- `ipTracking` user subcollection for multi-IP detection
- Updated `selectWinner` with enhanced winner doc creation

## [1.0.0] - 2026-02-18

### Added
- Core SDK: device registration, email capture, daily entries, bonus entries
- Three-tier streak system (daily/weekly/monthly) with server-driven configuration
- Rewarded video integration via `RewardedVideoProvider` protocol
- Google AdMob reference adapter (`GoogleAdMobRewardedProvider`)
- 18+ age gate with inline email validation
- Official Rules & Privacy Policy links on registration screen
- AES-256-GCM encryption for all PII (email, name, phone)
- IDFA collection via ATT framework
- SHA-256 IP hashing (raw IP never stored)
- IP-to-state geo-fencing (US-only, NY/FL restricted)
- Token refresh flow (silent re-authentication)
- Certificate pinning (opt-in, Google Trust Services SPKI pins)
- Right-to-be-Forgotten: `WINR.deleteAccount()` endpoint
- White-label branding system with 7 preset themes
- Single entry point: `WINR.configure(WINRConfiguration)` + `WINR.present()`
- Full configuration API for advanced customization
- Keychain-based secure storage for tokens and UUID
- Offline fallback with local streak engine
- Swift Package Manager support
- CocoaPods support

### Backend
- 9 Cloud Functions: registerDevice, refreshToken, submitEmail, submitUserProfile, claimDailyEntries, claimBonusEntries, getActiveGiveaway, selectWinner, deleteUserData
- Firestore security rules scoped per-user with admin custom claim
- Gatekeeper: publisher validation, rate limiting, geo-fencing, PII encryption
- All 22 Master Field List fields captured and stored
