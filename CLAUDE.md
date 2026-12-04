# CLAUDE.md — AssuredGig (Worker App, Android)

> Persistent project context for Claude Code. Read before proposing architecture,
> writing features, or naming things. When something is ambiguous, default to the
> principles here and ask rather than guessing.

## Companion documents, in precedence order

All three live at the repo root. When they disagree, the one higher in this list wins.

| Doc | Owns | Status |
|---|---|---|
| `assuredcrew_pilot_brd_v2.2.md` | Pilot scope, business rules, open decisions | v2.2, 4 Dec 2026 — **supersedes** BRD v2.1 and v2.0 |
| `assuredcrew_pilot_prd_v2.2.md` | Screens, journeys, states, copy intent, design system | v2.2, 4 Dec 2026 — **supersedes** PRD v2.1 and v2.0 |
| `assuredgig_worker_app_trd_mvp.md` | How it is engineered: architecture, subsystems, API contract | v0.1, 10 Aug 2026 — **still valid**, see below |

`assuredcrew_pilot_brd_v2.md` and `assuredcrew_pilot_prd_v2.md` (v2.0) stay at the root for
reference only; v2.2 restates all of both. The v2.2 Markdown files are transcribed from
`AssuredCrew_Pilot_BRD_v2.2.pdf` and `AssuredCrew_Pilot_PRD_v2.2.pdf` — where they differ, the PDF
wins.

**v2.2's approval rule** (BRD front matter): nothing *added* in v2.2 is `[D]` — none of the
2 December additions has a recorded approval. Each enters as `[P]` or `[O]` and becomes `[D]` only
on a recorded yes. No existing `[D]` rule changed; where a v2.2 proposal pulls against one, it is
logged as an open decision and the `[D]` text stands. Pilot-optional additions sit behind flags that
are off at pilot — build them flag-ready; do not treat them as committed scope.

**The TRD was not superseded.** The PRD says so explicitly (v2.0 and again v2.2): it changes *what* is
built and *what it looks like*, not *how* it is engineered. So the TRD remains authoritative on the
outbox, the sync engine, the attendance integrity subsystem, auth and the API contract — except
where §7 of this file records a v2 override.

This file is the *standing context and decisions*. Deviations recorded here are deliberate
amendments, not drift. Add new ones here rather than silently diverging.

### `ai_tools/` — the working knowledge

This file holds *settled* context. `ai_tools/` holds everything still in motion, and it is
where day-to-day findings go:

| Folder | Holds |
|---|---|
| `ai_tools/proposals/` | Suggestions raised during dev, awaiting a decision |
| `ai_tools/memory/` | Approved decisions and the reasoning behind them |
| `ai_tools/reasoning/` | What testing against real data proved wrong, and why |
| `ai_tools/skills/` | Approved repeatable procedures (symlinked into `.claude/skills/`) |
| `ai_tools/archives/` | Superseded and rejected entries, kept whole |

Approved proposals move to `memory/`; rejected ones to `archives/`. Nothing is deleted.
`./ai_tools/status.sh` lists everything by status. See `ai_tools/README.md` for the flow.

**Before touching the API layer, read `ai_tools/reasoning/`** — it is the record of how this
specific backend actually behaves, which is not what its curls suggest. A decision that hardens
into a rule belongs here in CLAUDE.md; the finding that produced it belongs there.

---

## 1. What this repo is

**AssuredGig is the worker app: the Android app a worker uses to get and do shifts.**
Onboarding, profile, availability, offers, confirmations, attendance capture, history, safety,
support.

**It is one of three parts of the pilot system** (BRD §4.1), and the only one in this repo:

| Part | Where it lives |
|---|---|
| **Worker app** (AssuredGig, Android) | **This repo** |
| **Operations console** (web) | Not here. Separate build. |
| **Business channel** (AssuredCrew) | WhatsApp + ops phone. **No business app is built** (BRD §4.2) |

- **Backend and console are separate.** This repo consumes a REST/OpenAPI backend it does not own.
  The API contract it depends on is TRD §9.
- **Android only.** The `ios/`, `web/`, `macos/`, `linux/`, `windows/` directories are
  `flutter create` residue. Do not spend effort on them.
- **The console is the product for everyone except the worker** (PRD §7). Anything an operator
  does — matching, redeployment, replacement, verification, integrity adjudication,
  instrumentation — is console scope, not app scope. Do not build it here.

### ⚠ Unresolved: the relationship to `../assuredcrew`

The sibling repo `../assuredcrew` describes itself as a multi-flavour Flutter codebase for
partner + company + admin. **BRD v2 §4.2 says no business app is built**, and names the second
surface as a *web operations console*. These cannot both be true. Either `assuredcrew` is being
repurposed as the ops console, or it predates v2 and is stale. Resolve before either repo grows.
Until then: do not import from, mirror, or refactor across it. PRD v2.2 §8 sharpens the conflict:
**no partner app, partner login or partner dashboard, and no business login** — the AssuredCrew
website is static and opens WhatsApp.

### Vocabulary

BRD and PRD v2 say **worker** and **business** throughout, and every requirement ID is written
that way. The `assuredcrew` repo declares a 2026 rename to **Partner** / **Company**.

**Decision: use Partner and Company in code** — entity names, bloc names, route names, `.arb` keys.
Quote requirement IDs and document prose verbatim (`AUTH-07`, "worker app"). The two vocabularies
denote the same entities.

> Worth confirming, because it is now three documents against one convention, and renaming `.arb`
> keys after translation is the annoying kind of cheap.

**⚠ v2.2 collision: "partner" now means someone else.** In BRD/PRD v2.2 a **Community Partner** is
a third party who *refers* workers (BRD §5, §7.9: `PART-01`…`PART-05`, S-07 referral code, console
C-16, `partner_console_enabled`, "partner ID", partner payouts). In this codebase `Partner` means the
*worker* — as it did in the older *Registration, Login & Partner Profile BRD v0.1*, which BRD v2.2
still cites for AUTH detail. So the documents themselves now use "partner" both ways. Code that
handles referrals would need a name for a partner who is not a `Partner`. Until this is decided: do
not introduce any referral entity named `Partner*`, and call the referrer `Referrer` in code (the
referral code field, the stored partner ID). The real fix is choosing between keeping `Partner`
for the worker or reverting to `Worker` — a decision for the team, not one to make inside a feature.

---

## 2. The five things this app must get right

Everything else is scaffolding. If a change makes one of them weaker, it is the wrong change
regardless of what it improves.

1. **The outbox is the spine.** Every state-changing action is a row in one Drift outbox table with
   a stable idempotency key, never a direct API call from a bloc. Offline is the normal case, not
   the edge case. (TRD §5.2, §6 · CHK-04, now `[D]`)
2. **The attendance signal must be non-spoofable.** Accuracy-gated location, layered mock-location
   detection, the timing triple, direct-camera photo, presigned upload. Highest-risk area in the
   build and the reason the product exists. (TRD §7 · CHK-03, now `[D]`)
3. **The server decides; the client witnesses.** The client never decides eligibility, geofence
   pass/fail, no-show status, or score. Client-side checks pick a message string and are
   re-evaluated server-side. *A client that decides is a client that can be made to lie.*
   (TRD §2.1 · BR-04)
4. **Config, not constants.** Radius, windows, grace, thresholds, wage floors, geography and
   feature flags come from a versioned server config endpoint. Never compile them in.
   (TRD §2.4 · NFR-08, NFR-09)
5. **Safety outranks flow.** New in v2, and it is a *priority rule*, not a feature list: where a
   safety affordance and a conversion metric conflict, safety wins. SOS is one tap from every
   screen or it is not a safety control. (PRD §2.2 · NFR-10, SAFE-01)

### Corollaries worth stating

- **Idempotency keys are generated once at row creation and never regenerated on retry.**
- **Capture is durable before any network attempt** — photo on disk and outbox row committed
  before the app reaches for the network.
- **Attendance records are never dropped.** A permanently failing check-in escalates to ops.
- **Blocked check-ins are the most valuable telemetry in the product.** They distinguish a spoofing
  attempt from a GPS-poor shop. Both must reach ops.
- **The offline check-in state is a success state, not an error** (PRD §4.3). Neither the wording
  nor the visual treatment may resemble a failure. A worker who reads "failed" at a venue with no
  signal will retry, panic, or leave.
- **The integrity-flagged state does not accuse.** False positives on legitimate low-end devices
  are likely. Say the check-in needs review; ops adjudicates.
- **Business identity is not stored before acceptance** (BR-03). The server does not send it and
  the client has no field populated to leak.
- **No one stands between the worker and their pay** (PRD v2.2 principle 10, `[P]`). Any screen
  involving a third party — a referral, a crew lead — restates it. A lead has no say over anyone's
  pay and cannot check anyone in or out but themselves.
- **There is no payment surface** (PRD v2.2 Open Decision 3, BR-01). No earnings totals, payout
  status, or bank/UPI capture — whatever a design shows.

---

## 3. Stack

Per TRD §3, with the deviations noted.

| Layer | Choice |
|---|---|
| Framework | Flutter stable, Dart 3 |
| State | `flutter_bloc` + `freezed` |
| DI | `get_it` + `injectable` |
| Routing | `go_router` |
| Network | `Dio` + generated OpenAPI client — **generated, never hand-written** |
| Local store | `Drift` (SQLite) — cache + outbox |
| Secure store | `flutter_secure_storage` — tokens only |
| Location | `geolocator` — foreground only |
| Camera | `camera` — direct capture, no gallery import |
| Push | `firebase_messaging` |
| i18n | `intl` + `.arb` — English default, Tamil selectable |
| Crashes | `firebase_crashlytics` — **deviation, see below** |

### Deviations from the TRD — decided, deliberate

- **Crashlytics instead of Sentry.** TRD §3/§14 specifies `sentry_flutter`. We use Firebase
  Crashlytics: already wired, already on Firebase for FCM, and a second vendor costs ~2 MB against
  a 25 MB APK budget for duplicate alerting. **The PII-scrubbing obligation carries over
  unchanged.** Everywhere the TRD says "Sentry", read "Crashlytics".
- **No behavioural analytics SDK** (TRD §14 stands, BRD NFR-07 reinforces). Do not add Firebase
  Analytics or any third-party SDK that phones home with user data.
- **No flavours.** TRD §16 assumes a multi-flavour codebase with `partner` as the only shipped
  flavour. This repo *is* the worker app; a flavour dimension buys nothing.

### Decided build config

- **`minSdk = 26`** (Android 8.0) — TRD T-1 / BRD Open Decision 8, resolved.
- **`targetSdk` / `compileSdk`** — current Play requirement at submission.
- **`applicationId`** — still `com.example.assuredgig`. Must change before any Play or release
  work; `android/app/google-services.json` is bound to it, so changing it means re-registering the
  Firebase Android app.

### Deferred, on purpose — do not add without a decision

- **Play Integrity attestation** (T-3) — fast-follow, not MVP.
- **Certificate pinning** (T-4) — self-inflicted outage risk at pilot scale.
- **Background sync worker** (T-5) — unreliable on budget Android with aggressive OEM battery
  management, and correctness does not depend on it (the server's grace-window job is authoritative
  for no-show). Accepted consequence: a worker who checks in offline and never reopens the app may
  sync late.

---

## 4. Architecture

Four layers, strict dependency direction downward, enforced by `tool/check_conventions.dart`:

```
presentation   screens, blocs
     ↓
domain         entities, use cases, state machine mirrors
     ↓
data           repositories, mappers
     ↓
sources        api (generated) · local (drift) · device (gps, camera) · secure store
```

- **Cache-first reads.** Every read returns cached data immediately, then refreshes. The shifts
  list must render from disk with no network, under 500 ms.
- **No business rule is duplicated from the backend into the domain layer.** The client mirrors the
  booking state machine only to render correct UI. Server state is truth on every sync.
- **Blocs do not call the API for writes.** They write outbox rows. The sync engine owns the
  network.

---

## 5. Current state of the repo

**Foundation is done.** The counter demo is gone, the §3 stack is installed, and the app builds and
runs on device.

- Build config: `minSdk 26` pinned explicitly, core library desugaring enabled (required by
  `flutter_local_notifications` for `java.time` below API 34).
- The four-layer structure under `lib/`, each layer carrying a `README.md` stating its rule.
  `app/` is the composition root; `core/` is cross-cutting.
- DI via `get_it` + `injectable`, awaited in `main` before `runApp`.
- `go_router` with named route constants, so deep links and pushes cannot drift apart.
- Theme carrying the v2 design system and enforcing the 48 dp target floor globally.
- `.arb` en/ta, locale restored before first render and switchable at runtime without restart or
  state loss.
- `tool/check_conventions.dart` — fails the build on hardcoded user-facing strings *and* on a layer
  importing upward. Both checks verified to actually fire.
- `.github/workflows/ci.yaml` — generate, format, analyze, conventions, test, debug APK.

Generated code (`*.g.dart`, `*.freezed.dart`, `*.config.dart`, `app_localizations*.dart`) is
**not committed**. After a fresh clone:

```
flutter pub get && flutter gen-l10n && dart run build_runner build
```

### Known loose ends

- **`applicationId` is still `com.example.assuredgig`.** Blocked on a decision.
- **`freezed` is on `4.0.0-dev.3`, deliberately.** Its stable line pins `analyzer <11` while
  `drift_dev` and `injectable_generator` require `^13`; no stable combination exists. Codegen is
  dev-only. Revisit when freezed 4.0.0 ships.
- **`flutter_secure_storage` held at 10.x.** 11.x pulls a `compileSdk 37` requirement, and the SDK
  ships that platform as `android-37.0` while Gradle looks for `android-37`.
- **Release builds still sign with the debug key.** Signing belongs to Codemagic (TRD §16).
- **Type does not match PRD v2.2 §9.4.** The PRD now decides Poppins 500/600 for display, Anek
  Latin for body, Anek Tamil for Tamil, loading only the current locale's script. `AppTokens` still
  names General Sans, Noto Sans Tamil and JetBrains Mono (from the onboarding canvas), and none of
  them is bundled. Change the families and bundle the fonts in one go, watching the 25 MB APK budget.
- **There is no OpenAPI spec in this repo or a sibling.** Since the Dart client is generated and
  never hand-written, no networked feature can be finished until it exists. Work against a
  checked-in stub spec so the generator and the CI contract test are real from day one.

### Build order

1. **Foundation** — done.
2. **Outbox + sync engine, standalone** — schema, retry/backoff with jitter, FIFO-per-shift
   ordering, status machine. Unit-tested against a fake API *before any UI exists*.
   Idempotency-key stability across retries and no-duplicate-on-double-send are the tests that
   matter, and they are far easier to write now than through a screen.
3. **Auth + config** — phone/OTP, secure-storage tokens, single-flight silent refresh,
   device-bound single session, the terminal age gate. Then config and feature flags, so every
   later screen reads its thresholds from the server.
4. **Shifts, offers, confirmations** — cache-first reads, state-machine mirror, actions riding the
   phase-2 outbox.
5. **Attendance integrity** — the high-risk block, deliberately after the outbox is proven.
6. **Safety** — SOS, trusted contact. Small surface, high consequence; do not let it slip to last.
7. **Profile, availability, history, disputes, hardening** — then performance budgets and the test
   matrix on real hardware.

---

## 6. Conventions

- **Never hard-code user-facing strings.** English default, Tamil selectable at runtime without
  restart or data loss. CI fails the build on literal user-facing text.
- **Layout for Tamil from the start.** **Nothing containing text has a fixed height** (NFR-04).
  Indian scripts run **30–50% longer and taller** than the English source — this is the single most
  common cause of layout breakage in a product like this. No `maxLines: 1` on primary actions,
  minimum 48 dp targets. A pseudo-localisation build inflates strings to catch overflow before
  Tamil does.
- **Design for the real device**: 2 GB RAM, entry-level chipset, patchy 2G, weak GPS. Workers are
  mobile-first, vernacular-first, often low-to-moderate literacy — big targets, icons with labels,
  minimal typing. Assume the reader is slow, the sun is bright, the phone is cheap.
- **Never leave the worker without a next step.** Errors name the action, not the fault.
- **No city, wage or threshold is ever hardcoded.** Geography is a served hierarchy
  (state → district → city → locality); wage floors are config on a state-and-role pair
  (NFR-08, NFR-09).
- **No PII in logs, crash reports, or breadcrumbs** — scrub phone numbers, names, coordinates,
  tokens.
- **Photos go to app-private storage**, never external storage or the media store.
- **Location is collected at attendance events only**, foreground only. No background location.
  The Play data-safety declaration must match actual behaviour — and must be re-checked against
  the SOS decision below, because it changes the answer.

### Design system

**PRD v2.2 §9 now specifies the palette this app already ships.** The 26 Sep 2026 app palette
(`ai_tools/memory/2026-09-26-app-palette-supersedes-prd-9.md`) matched Colour System v1, which PRD
v2.2 §9 adopts — tokens and status colours are identical, so there is nothing left to "supersede".
Light and dark themes, following the phone by default, with a visible override in Profile
(light · dark · same as phone), persisted and applied without restart.

| Token | Light | Dark |
|---|---|---|
| primary | `#1976D2` | `#8FAEFF` |
| text | `#0F2744` | `#E7ECFA` |
| bg / surface | `#FFFFFF` / `#FFFFFF` | `#0E1631` / `#152044` |
| danger | `#B3161A` | `#FF9B9B` |
| sos | `#C62021` | `#FF6B6B` |

Full set in `lib/core/theme/app_palette.dart`. Read colours through `AppPalette.of(context)`, never
hex literals. Pastels are surfaces, never text. **`sos` red is for SOS and safety escalation
only** — errors use `danger` (`[D]`, PRD v2.2 §9.3). Every text/background pair is ≥ 4.5:1,
disabled text included (`test/theme_test.dart`). No warm pastels, no gradients. The shift card is
the same in both themes (`[D]`): white body, `primary` band across the top with white text, ink
text — pay is the brightest thing on screen.

**Shift status colours are shared with the console and never redefined here** (§9.3):
`success` = filled / confirmed / checked in · `warning` (amber) = at risk / **queued offline** /
**integrity flag** · `danger` = no-show / failed. A queued offline check-in and an integrity flag
are **amber, never red** (`[D]`) — one is a success, the other must not accuse. Two §9.3 states
have no `AppPalette` token yet: **unconfirmed / pending** (`#4A5B75` on `#EEF2F7`) and **replaced**
(`#0E4C92` on `#E7EEF8`, no dark values given). Add them, with dark pairs and contrast tests,
before the first screen that shows either.

Type: **Poppins 500/600 display, Anek Latin body, Anek Tamil for Tamil** (`[D]`, §9.4) — not yet
what the code uses; see Known loose ends.

### Performance budgets (TRD §13)

APK ≤ 25 MB · cold start ≤ 2.5 s on 2 GB RAM · shifts list from cache ≤ 500 ms with no network ·
check-in capture to durable commit ≤ 3 s excluding user photo time · photo payload ≤ 200 KB ·
peak memory ≤ 200 MB.

### Testing that is not optional

- Full offline check-in → airplane mode → reconnect → sync, asserting the original timestamp and
  location are preserved and a forced double-send creates nothing duplicate.
- **Session expiry must not destroy the outbox** — queued attendance survives re-auth.
- Rooted-device and mock-location-app runs, asserting block-and-report (not block-and-hide).
- The unhappy paths ops will actually hit: seat filled during accept, overlapping shifts, session
  superseded mid-shift, permanently failing upload.
- Tamil walkthrough of the full acceptance path, plus a pseudo-localisation build.

---

## 7. What v2 and v2.2 changed for this app

The TRD predates BRD/PRD v2. Where they differ, v2 wins on *what* is built. Concretely:

### Removed

- **`browse_enabled` is deleted, not defaulted off** (PRD §1, §10). The app is offer-driven. Do not
  build the flag, the fourth tab, or the two browse screens. TRD §9 still lists `browse_enabled` —
  that line is stale.
- **No home dashboard** — it would push expiring offers below a fold. The Shifts tab *is* the
  action list.

### Added — app scope the TRD does not describe

| Area | Requirement |
|---|---|
| **SOS** | One tap from *every* screen, persistent in the app bar. One confirm step (pocket triggers). On failure, show a dialable ops number in plain text. (SAFE-01, NFR-10, S-19) |
| **Trusted contact** | One nominated number. SMS fires **server-side on check-in**, not from the device. The screen must explain what is sent and when. (PROF-08, SAFE-02, S-20) |
| **Age gate** | 18+, verified against documents, never self-declared. Rejection is **terminal** — no appeal affordance, no "contact support". (AUTH-07, LEG-01, S-09) |
| **Student fit** | Recurring weekly availability pattern, date-range blackout windows, shift-duration filter. Pattern and blackout each settable in under 30 s. (PROF-05/06, OFFER-06, S-22/S-23) |
| **Recruitment source** | One fixed-list dropdown at signup. (PROF-04, S-07) |
| **Account deletion** | In-app request. **Google Play listing requirement — a launch blocker, not a feature.** (AUTH-09, S-31) |
| **Offer content** | Headcount ("You + 5 others booked"), end time given its own weight, duration badge, verified-venue mark, women-only mark. (OFFER-06/07/08, SAFE-04/05) |
| **Reliability standing** | Inactive during pilot (BRD §3). Showing a bare zero reads as a bad rating — say plainly that standing builds as shifts complete. (PROF-09, S-25) |

### Added in v2.2 — all `[P]`, none approved yet

BRD v2.2 §3 sets the pattern: **partners and crew leads are run by hand first** — referral code at
signup, payouts in a spreadsheet, leads assigned on WhatsApp. Of the partner work, only two items are
marked **"Built"** at pilot (BRD §7.9): the referral-code field (PART-02) and the no-charge notice
plus its support route (PART-05). Crew-lead *app* screens are deferred; only the ops-set flag
(LEAD-01) is built, and that is console work.

| Area | Requirement |
|---|---|
| **Third-party no-charge line** | S-02: no one, including whoever referred you, can charge you to join or take a share of your pay. One sentence, **same weight as the free-to-join promise, before the number field** — not a footnote. (PART-05, acceptance criterion) |
| **Referral code** | S-07: optional field, shown only when "referred by someone" is chosen. An unrecognised code is accepted, stored and flagged to ops — the worker sees **no error and is never blocked**, and is never told the referrer is "invalid". (PART-02, J-1) |
| **Skill tags** | S-06: optional, skippable, from a configured list, no free text. Skipping must not read as failing a step. (PROF-10) |
| **"Someone asked me for money"** | S-30: a second distinct, labelled option beside the women's support route. Goes to the Area Coordinator, two fields (who, when), confirms reporting will not affect offers. Falls back to WhatsApp to ops if it cannot send. (SUP-04, BR-19, J-8) |
| **Integrity-flag copy** | S-16 adds: pay is not affected while the review happens. Earned pay is never forfeited automatically; a flag, dispute or suspected spoof goes to human review first (BR-23, CHK-03). This fits principle 3 — the client never decides a consequence. |
| **Skilled roles** | Acting drivers, beauticians, mehndi are "coming soon" on the website only. A driver-licence check joins onboarding *when drivers launch* — not now. (BRD §4.2) |
| **Crew lead** — behind `crew_lead_enabled`, **off at pilot** | Lead offer variant (S-12): premium on its own line under pay, never merged; three duty lines; states the lead cannot check anyone in, has no say over pay, and everyone's own SOS still works. Lead shift view S-32 inside shift detail — **no new tab** — first names and arrival status only, no phones, surnames, photos, history or location. "Someone's missing — tell ops" is one tap; a separate safety escalation (SAFE-07) sits beside, never in place of, global SOS. Lead check-out (S-18) adds one team finish time, stored beside each worker's own check-out, never replacing it. A lead never receives other workers' phone numbers and has no power to discipline, fine or dock pay. (LEAD-02/03/04, SAFE-07, BR-20, J-9) |

### Outbox row types

TRD §5.2 lists eight. v2 adds work that must ride the same table: availability pattern, blackout
windows, trusted contact, recruitment source, account-deletion request. Most fold into
`profile_update`; decide deliberately rather than by accident when building phase 2. v2.2 adds
skill tags and the referral code (both onboarding data) and, behind the flag, the lead's team
finish time, which belongs with the lead's own check-out row.

**SOS does not belong in the outbox.** A safety alert queued behind a retry backoff is not a safety
alert. It needs its own immediate path with a visible failure state and a dialable fallback. The
same holds for the crew lead's safety escalation (SAFE-07). The money-demand report (J-8) needs a
deliberate choice: it has a specified fallback (WhatsApp to ops), so a visible failure that offers
that fallback matters more than silent retry.

### ⚠ Unresolved: does SOS capture location?

A direct conflict between two requirements, not an ambiguity:

- **CHK-08 `[D]`** — "Location requested only in the context of a shift. No tracking outside
  check-in and check-out." TRD §2.5 restates it as "foreground location at two events only".
- **SAFE-01 `[P]`** — SOS raises an alert "with last known location and shift context", from *any*
  screen, including when the worker is not on a shift.

The decided rule currently wins over the proposed one, so this must be resolved before SOS is
built. Two readings:

1. **Cached only.** SOS sends the location captured at check-in. Strictly honours CHK-08 and needs
   no declaration change — but off-shift, there is no location to send, which is plausibly when it
   matters most.
2. **Fresh capture on tap.** A third capture event, user-initiated and foreground. This is not
   tracking, but it *is* a third event: TRD §2.5, the CHK-08 wording, this file's conventions, and
   the **Play data-safety declaration** all have to change to match.

Principle 5 (safety outranks flow) points at option 2. It is not a decision to make silently.
**BRD v2.2 does not resolve it:** CHK-08 is still `[D]`, SAFE-01 still `[P]`, and NFR-07 still says
location is captured only at attendance events.

### Screens

PRD v2.2 §4 specifies S-01 to S-32 with their states, and §5 the nine journeys (J-9 flagged off).
That is the build list — do not invent screens outside it. IA is three tabs (Shifts, History,
Profile) plus shift detail and attendance, one level deep, plus global SOS. The crew lead adds no
tab. §11 lists the acceptance criteria the app is tested against.

### ⚠ Deviation: the Home design (decided 4 Dec 2026, branch `home-bottom-nav`)

The team chose to build the Home design ("Mobile app design decisions" artifact) **as drawn**,
over PRD v2.2. In the app this means:

- **Tabs are Home / Jobs / Profile**, not Shifts / History / Profile. Work history moves under
  Profile as a pushed screen. `/shifts` redirects to `/home`.
- **Home carries a dashboard**: a brand card with greeting, earnings this month, jobs done,
  rating, and an on-time streak. This contradicts PRD §3 "no home dashboard" `[D]` and BRD §4.2
  (gamification) `[D]`.
- **A Jobs tab** (open jobs, apply, applied) — self-service browse, which BRD §4.2 / PRD §8 list as
  not built `[D]`. It is an empty state until a backend exists; offers are pushed by ops today.

Both `[D]` rules require a recorded scope change to reopen (BRD tag definitions). **This note is
the engineering record, not that approval** — get it into the BRD/PRD before the branch merges.

Held to the documents even inside the design:

- **No business name on an offer** (BR-03). `ShiftOffer` has no venue field; the design's offer card
  shows a hall name, and the app shows the area.
- **Colours and type are v2.2 §9**, not the design's `#0B6BFF` and Plus Jakarta Sans. The design's
  gradient brand card is solid ink (`BrandCardColors`), because §9.4 rules out gradients.
- **No fake shift illustration** on the nothing-booked card (PRD §4.2).
- **Help, Call us, check-in and offer replies are unwired** until S-30, the ops number, attendance
  and the outbox exist. Each control hides or disables itself; none is a dead end.

Still open from the design: there is **no app bar, so no persistent SOS slot**. When SOS is built it
goes in `HomeShell`, reachable from every tab. The checked-in copy ("ask the manager for the
4-digit code to clock out") is the design's, not S-18, so revisit it when check-out is built.

---

## 8. Open items

BRD §13 is the register of record. Engineering-owned, or blocking app work:

| # | Item | Status |
|---|---|---|
| 8 | Minimum supported Android version | **Resolved: API 26** |
| 5 | Geofence radius, check-in window, no-show grace, check-out grace | Config-served, so this is config not code. Lean: 150 m / 30 min before / 15 min grace |
| 4 | Identity documents in-app or offline | **Default while unresolved: offline. Build no capture screens.** Gates AUTH-07 mechanics and the whole DPDP surface |
| 6 | Late-hour threshold (transport, group deployment) | Config-served |
| 7 | Ratings individual or aggregate | Default: aggregate — less discouraging at pilot scale |
| 10 | Maps provider | Independent of GPS check-in, which is settled |
| 1, 2 | Labour-law opinions (women's night shifts; facilitator vs employer) | Ops guideline, not a system block, unless #1 resolves otherwise |
| 3 | Payment timing — escrow earlier than Phase 2? (v2.2) | **Default: no payment surface. BR-01 stands.** A later one would touch S-14, S-18, S-26 |
| 9 | Wage bands and pay floor (v2.2) | Config-served per state and role. Affects S-12 |
| 14 | Lead segment (v2.2) | Roles are data; role order served from config. No screen change |
| 16, 17 | Crew-lead premium and team size; legal status of partners and leads (v2.2) | `crew_lead_enabled` stays off until answered |
| 12 | CERT-In incident-reporting readiness before any personal data is held (LEG-07, NFR-11) | **Founder-owned, but gates launch:** the app sends phone numbers, photos and check-in locations to our backend, so a live pilot needs an incident-response contact and process first |
| 4 / LEG-04 | DPDP timeline | BRD v2.2 says the ~Nov 2026 enforcement stage has passed and was not re-checked. Confirm before relying on it |

Founder/CA items with no app impact — aggregator status (11), welfare board (13), lead segment (14,
roles are data so no screen changes), partner payouts (15), business fee (18), business dispute
process (19) — live in BRD §13 and are not repeated here.

Carried from TRD §17: **T-6** face-verification threshold (server-side; define before check-in
ships) and **T-7** photo retention after sync (48 h, for dispute support).

Feature flags served from config: `reliability_visible`, `rating_display_mode`, `docs_in_app`, and
from v2.2 `crew_lead_enabled` (off at pilot). `partner_console_enabled` (off) is console-only — the
app does not read it. Build the screens behind the flags, defaulted to the recommended branch,
flippable without a release. **`browse_enabled` is not among them — it is gone.**

---

### Maintaining this file

Update it when a decision changes, a deviation is added, or the repo's relationship to
`assuredcrew` shifts. It is the source of truth for *why*; the BRD/PRD/TRD are the source of truth
for *what*. Keep detail in those rather than duplicating it here.
