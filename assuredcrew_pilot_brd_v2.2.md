# Business Requirements Document
## AssuredCrew Pilot — v2.2

| | |
|---|---|
| **Entity** | Assured Works Technologies Pvt Ltd (proposed) |
| **Scope** | The complete pilot system: worker app, operations console, manual process |
| **Market** | Kanyakumari district, Tamil Nadu — launch city one of N |
| **Status** | Draft v2.2 — supersedes v2.1 (26 Sep 2026) and v2.0 (28 Aug 2026) |
| **Date** | 4 December 2026 |

**Supersedes and consolidates:**
- AssuredCrew Pilot BRD v2.0 (28 Aug) and the v2.1 amendment (26 Sep), whose legal and compliance
  changes are carried in full
- AssuredGig Worker App BRD — MVP v0.1 (10 Aug)
- Registration, Login & Partner Profile BRD v0.1 (10 Aug)
- Safety & Segment Addendum v0.1 (24 Aug)

**Incorporates, as proposals only:** Community Partner and Crew Lead Roles Proposal (2 Dec), Market
and Competitor Update (2 Dec), Ziggers vs AssuredCrew comparison (2 Dec), AssuredCrew Website Brief
(2 Dec), Colour System v1 (27 Sep).

The earlier documents remain valid for detail; this document is the single reference for **pilot
scope**, and where it conflicts with them, this document wins.

**Approval rule for v2.2.** Nothing from the 2 December documents has a recorded approval, so **no
item added in v2.2 is tagged `[D]`**. Every v2.2 addition enters as `[P]` or `[O]` and becomes
`[D]` only on a recorded yes. No existing `[D]` rule has been changed; where a `[D]` row now points
to a v2.2 item, the pointer is marked `v2.2` and the rule itself reads as before. Where a v2.2
proposal pulls against a `[D]` item, it is logged as an open decision, and the `[D]` text stands
until it is decided.

**Provenance tags** carry through unchanged:
- **`[D]` Decided** — locked. Reopening requires a scope change.
- **`[P]` Proposed** — derived from a decided principle, awaiting a yes/no.
- **`[O]` Open** — a genuine fork with no answer. Blocks what it sits on.

Items new or revised in this version carry a **`v2.2`** marker; items from the September amendment
carry `v2.1`.

> Transcribed from `AssuredCrew_Pilot_BRD_v2.2.pdf` (4 Dec 2026). The PDF is the source; if this
> file and the PDF disagree, the PDF wins and this file is the bug.

---

## 1. What changed

### 1.1 In v2.2 (4 December 2026)

| # | Change | Effect | Tag |
|---|---|---|---|
| 1 | **Community Partner role added (worker supply)** | People with trusted local reach refer workers with a personal code. Paid only when a referred worker completes a checked-in shift — never for a sign-up. Turns the PROF-04 test into a supply channel. Run by hand at pilot: code captured at signup, payouts in a spreadsheet. See §7.9, BR-15–19 | `[P]` |
| 2 | **Crew Lead role added (on site)** | An experienced worker, invited by ops, leads multi-worker bookings: roll call at start, single contact for the business, first safety responder. Assigned by ops on WhatsApp at pilot; screens deferred. See §7.10, BR-20–21 | `[P]` |
| 3 | **Area Coordinator named as the ops role** | The ops team in §5 becomes a named staff role, one per town, and the first hire in each new town | `[P]` |
| 4 | **Lead segment reopened as a scope-change request** | §6.1 still reads events first `[D]`. The website brief leads with retail and clothing shops, and the competitor review raises brand activation / in-store promoters. Logged as Open Decision 14; §6.1 is unchanged until decided | `[O]` |
| 5 | **Aggregator compliance updated** | Social Security (Central) Rules detail added to LEG-06; whether we are an "aggregator" at all added to Open Decision 11; console gains an onboarding and exit export (OPS-14). Partner and crew-lead legal questions added (LEG-09–11) | `[O]` / `[P]` |
| 6 | **Business-side proof added** | Business told on WhatsApp as each worker checks in (OPS-15); business confirms hours at close with a 24-hour dispute window (OPS-16) | `[P]` |
| 7 | **Worker-side protections added** | Minimum pay floor per role and shift length (BR-22); earned pay is never forfeited automatically (BR-23); skill tags on profiles (PROF-10) | `[P]` |
| 8 | **Published reliability measures** | Arrival rate and time to replace a no-show, captured in a form that could be published once true (INST-08) | `[P]` |
| 9 | **Payment timing flagged** | Two competitors now offer escrow and same-day UPI. BR-01 and the in-app payments exclusion are unchanged; Open Decision 3 annotated | `[O]` |
| 10 | **Design system replaced** | Teal/amber retired in September; Colour System v1 governs both brands. Product detail in PRD §9 | — |
| 11 | **Business website recorded in scope** | AssuredCrew marketing site: static, no login, no prices, request form opens pre-filled WhatsApp with a source tag. Change #7 of v2.0 (SEO is not a pilot acquisition channel) stands | `[P]` |

### 1.2 In v2.1 (26 September 2026) `v2.1`

Approved live in session on 26 September 2026. Legal and compliance only; no scope, screens or
`[D]` items touched.

| # | Change | Where |
|---|---|---|
| 1 | eShram aggregator registration added as a constraint | LEG-06, Open Decision 11 |
| 2 | CERT-In 6-hour incident reporting added as a presently binding obligation | LEG-07, Open Decision 12 |
| 3 | Tamil Nadu night-shift package: two unreconciled readings recorded | LEG-02 |
| 4 | DPDP four-stage enforcement timeline replaces the single-line timing note | LEG-04 |
| 5 | Tamil Nadu gig-workers' welfare board added as a quarterly watch item | Open Decision 13 |
| 6 | Notes added on night-shift sourcing and Tamil Nadu minimum-wage data | Open Decisions 1 and 9 |

### 1.3 In v2.0 (28 August 2026), from v0.1

Recorded explicitly, because several of these reverse earlier positions.

| # | Change | Effect | Tag |
|---|---|---|---|
| 1 | **Browse closed — offer-only** | Old Open Decision 1 resolved. The app is offer-driven. Marketing copy changes, not the product. Removes an ops approval queue from a pilot whose objective is *reducing* ops minutes. | `[D]` |
| 2 | **First segment chosen: events & weddings, then hospitality peaks** | Role list, bench composition and shop-visit targeting all follow from this. (Reopened as a request in v2.2 — Open Decision 14.) | `[D]` |
| 3 | **Standby is pooled, not per-shift** | Adds a redeployment capability to the ops console. Requires clustering by date, area and interchangeable role. | `[D]` |
| 4 | **Safety module added** | Women's pre-shift, on-shift and ops-rule requirements; student fit and a hard age gate. New scope, deliberately accepted. | `[P]` |
| 5 | **Pilot economics withdrawn** | No price, take rate or margin figure is stated anywhere. The pilot produces them. | `[D]` |
| 6 | **Platform is national, launch is local** | Geography becomes a data hierarchy with a live flag; no city may be hardcoded. | `[D]` |
| 7 | **SEO reclassified** | Not a pilot acquisition channel. The first bench is recruited by hand, which adds source tracking. | `[D]` |
| 8 | **Ops instrumentation added** | Minutes-per-fill and named-worker repeat requests must be captured, because they are the pilot's actual output. | `[P]` |
| 9 | **Entity named** | Assured Works Technologies Pvt Ltd owns both brands as trademarks. One company, not a holding structure. | `[D]` |

---

## 2. Purpose of the pilot

The pilot is designed to **falsify, not to earn**. It exists to answer four questions:

1. Will a business pay the premium a second time, unprompted?
2. What does the replacement guarantee actually cost, measured over ~50 shifts?
3. How many operations minutes does one filled shift consume?
4. Can a reliable worker be recruited and retained at the wage the market bears?

Every requirement in this document either serves one of those questions or keeps the pilot
running. Anything that does neither is out of scope, however reasonable it sounds. This is the test
to apply when someone proposes an addition.

Note that questions 2 and 3 are answered by ops with a stopwatch and a spreadsheet, not by software.
The product's job during the pilot is to make those measurements possible, not to automate them.

**How the v2.2 additions pass this test.** `v2.2` The Community Partner role serves question 4 (it
tests whether vouched-for workers are more reliable, and whether that supply is cheap). The Crew
Lead serves questions 2 and 3 (an earlier no-show signal should make replacement cheaper and
faster). Business check-in notices and close-out confirmation keep the pilot running by giving the
business evidence. The compliance export keeps the pilot lawful. Anything else from the 2 December
documents — escrow, brand-activation segment, SEO pages — does not pass the test on its own and is
held as an open decision.

---

## 3. Operating model — concierge

**A human runs the process; software records it.** `[D]`

Sourcing, matching, confirmation chasing, replacement and support are performed by the operations
team through an admin console and WhatsApp. The worker application is the worker's end of an
operator-run process — it is not a marketplace the worker navigates alone.

This has a consequence worth stating plainly: **the reliability score is inactive during the
pilot.** Every worker starts at zero, so matching is ops judgement, not algorithmic. The pilot
therefore validates the *promise* (a guaranteed fill is worth paying for) and not the *mechanism*
(scoring predicts attendance). Do not design as though the score is doing work it cannot yet do.

**The two new roles follow the same rule.** `v2.2` `[P]` Partners and crew leads are run by hand
first — referral code in the signup flow, partner payouts in a spreadsheet, crew leads assigned by
ops on WhatsApp. Partner and crew-lead screens are built only once the pilot shows referred workers
turn up more reliably than cold sign-ups.

---

## 4. Scope

### 4.1 In scope

| Component | Description |
|---|---|
| **Worker app** (AssuredGig, Android) | Onboarding, profile, availability, offers, confirmations, attendance capture, history, safety features, support, referral-code capture `v2.2` |
| **Operations console** (web) | Business and shift management, matching, redeployment, replacement, verification queue, alerts, instrumentation, onboarding/exit export, business check-in notices and close-out `v2.2` |
| **Business channel** (AssuredCrew) | WhatsApp plus ops phone. No business app is built. `v2.2` A static marketing site (English and Tamil) whose request form opens a pre-filled WhatsApp message carrying a source tag. No login, no prices, no payments |
| **Worker site** (assuredgig.in) | Static site for workers; already live |
| **Manual process** | Documented ops runbook: sourcing, vetting, matching, chasing, replacement, measurement. `v2.2` Partner referral tracking and monthly payout sheet; crew-lead assignment |

### 4.2 Explicitly not built

| Excluded | Reason | Tag |
|---|---|---|
| iOS application | Android-first market | `[D]` |
| Business mobile app | WhatsApp + console is sufficient at pilot scale | `[D]` |
| In-app payments, wallet, payouts | Wages out of MVP; Phase 2 as facilitator, not employer of record. `v2.2` Timing under review — Open Decision 3 | `[D]` |
| Worker–business direct messaging | Protects against off-platform completion | `[D]` |
| Automated matching | Ops decides during pilot | `[D]` |
| Automated cascading re-offer on no-show | Ops-triggered replacement only | `[D]` |
| Self-service shift browse | Change #1 (v2.0) | `[D]` |
| In-app identity document capture | See Open Decision 4 | `[O]` |
| Referrals, gamification, leaderboards, worker-to-worker features | Serve none of the four questions. `v2.2` Note: the Community Partner role is not a worker-to-worker referral scheme — partners are vetted community figures paid by us on outcomes | `[D]` |
| Home dashboard | Would push expiring offers below a fold | `[D]` |
| Background location tracking | Trust, battery and privacy liability with no offsetting benefit | `[D]` |
| Partner app, partner dashboard or partner login `v2.2` | Partners are managed by the Area Coordinator; payouts by spreadsheet | `[P]` |
| Partner and crew-lead screens at pilot `v2.2` | Run by hand until referral reliability is shown (§3) | `[P]` |
| Skilled roles (acting drivers, beauticians, mehndi) `v2.2` | "Coming soon" on the website only. Driver licence check to be added to onboarding when drivers launch | `[P]` |

---

## 5. Users

**Worker (primary).** Does day shifts in event service, catering, hospitality or retail. Earns
₹500–1,000 for a day shift in this market. Budget Android phone, intermittent connection, often reads
Tamil more comfortably than English. Scans for pay, distance, date in that order.

**Area Coordinator (operations staff).** `v2.2` `[P]` Our own employee, one per town — the
"coordinator in Nagercoil who knows your business" on the AssuredCrew site. Visits businesses, meets
and onboards workers, runs the ops console, manages partners and crew leads. Two to three people run
the entire process by hand at pilot. Every worker action must surface to them in time to act on a
failure before the shift starts. This is the first hire in each new town.

**Business (indirect).** Owner-manager of a catering firm, venue, hotel, restaurant or shop. Reaches
us by WhatsApp, phone or the website request form. Never touches the software.

**Community Partner (supply).** `v2.2` `[P]` Someone who already has trusted reach in Kanyakumari
district: WhatsApp job-group admins, college placement or NSS coordinators, women's self-help group
leaders, parish, temple and jamath committee members, tuition centre owners. Refers workers with a
personal code and vouches that they know the person. Never touches the software at pilot.

**Crew Lead (worker with an extra role).** `v2.2` `[P]` An experienced AssuredGig worker with a
strong attendance record, invited by ops. Not an outsider, not staff, no authority over other
workers' pay.

---

## 6. Segment and roles

### 6.1 Roles served at pilot `[D]`

| Priority | Segment | Why |
|---|---|---|
| Primary | Events & wedding service | Auspicious dates concentrate demand; pure headcount; cannot cope by working short |
| Second | Hotel & restaurant peaks | Predictable weekend and festival flow; recurring buyers test repeat behaviour faster |
| Seasonal | Retail festival rushes | Large dateable spikes at Pongal and Diwali; thin between |

**The three share one worker pool.** `[D]` A worker who serves at a wedding can work a restaurant on
Saturday and a shop floor at Diwali. That interchangeability is what makes a single pooled bench
viable — it is a requirement, not an observation. Roles that break it do not belong in the pilot.

**Excluded from pilot:** security (PSARA licensing), construction (the maistry system already clears
that market), care work (separate trust stack, later phase). `[D]`

### 6.2 Role data `[D]`

Roles are a configurable taxonomy, never hardcoded. A role record carries skill tier, shift shape,
wage band, and any equipment or dress requirement. Adding a role is data entry.

### 6.3 Pending scope-change request — lead segment `v2.2` `[O]`

Two documents written since v2.0 point away from §6.1's order:

- The AssuredCrew website brief (2 Dec) records the latest direction as **retail and clothing shops
  at festival and weekend peaks**, with events second, and the site leads with retail.
- The competitor review (2 Dec) raises **brand activation / in-store promoters** (FMCG and textile
  brands in Nagercoil showrooms) as a possible second segment: corporate buyers who book repeatedly.

This is a reopening of a `[D]` item, so it needs a recorded decision (Open Decision 14). What does
**not** change either way: all three segments already share one pooled bench, and roles are data
(§6.2), so the decision changes bench composition, shop-visit targeting, website order and which
role pages are built first — not the product. A brand-activation segment must pass the pooled-bench
test in §6.1 before it is added.

---

## 7. Functional requirements — worker app

### 7.1 Onboarding and identity (AUTH)

Detail in the *Registration, Login & Partner Profile BRD*; the pilot-relevant subset:

| ID | Requirement | Tag |
|---|---|---|
| AUTH-01 | Language selection on first launch, before any other screen — English and Tamil, each in its own script. | `[D]` |
| AUTH-02 | Authentication by mobile number and OTP via MSG91. No password is ever set. | `[D]` |
| AUTH-03 | One screen serves both registration and returning login; the worker is not asked to choose. | `[P]` |
| AUTH-04 | Before the number is entered, the screen states that joining is free and we never take a cut of pay. `v2.2` It also states that no one — including whoever told them about us — can charge them to join or take a share of their pay (PART-05). | `[P]` |
| AUTH-05 | One active device session per worker. A new sign-in ends the previous session. | `[P]` |
| AUTH-06 | Session persists across launches until explicit sign-out. | `[P]` |
| AUTH-07 | **Age verification: 18 or older, verified against identity documentation, not self-declared. No exception path exists in the application.** Rejection is a hard stop and must not be presented as appealable. | `[D]` — statutory (Child and Adolescent Labour Act); no responsible version of this product leaves it open |
| AUTH-08 | Explicit, separately recorded consent to receive operational messages by SMS and WhatsApp. | `[P]` |
| AUTH-09 | In-app account deletion request. | `[P]` — Google Play listing requirement; treat as a launch blocker, not a feature |

### 7.2 Profile and availability (PROF)

| ID | Requirement | Tag |
|---|---|---|
| PROF-01 | Name, photograph, home area, and roles willing to work. | `[D]` |
| PROF-02 | Home area selected from a list of areas within the live city, never free text. | `[P]` |
| PROF-03 | Photograph captured in-app, not selected from gallery. | `[P]` |
| PROF-04 | **Recruitment source recorded at signup** — referral, WhatsApp group, field recruitment, walk-in, other — from a short fixed list. `v2.2` Where the source is "referral", a partner referral code may be entered (PART-02). | `[P]` — the bench is hand-recruited; if referred workers show up better than cold ones, that is the cheapest reliability lever available and it changes how the bench scales |
| PROF-05 | Recurring weekly availability pattern — e.g. weekday evenings, weekends only — set once, not per shift. | `[P]` |
| PROF-06 | One or more date-range blackout windows during which no offers are sent. | `[P]` — serves students at exam time and anyone with a fixed commitment |
| PROF-07 | Maximum distance willing to travel. | `[P]` |
| PROF-08 | Nominated trusted contact — one phone number. | `[P]` — see SAFE-02 |
| PROF-09 | Worker can view their own reliability score with a plain-language explanation of what raises and lowers it. | `[P]` — transparency is what makes the score behaviour-changing rather than merely predictive. Note §3: the score does nothing during the pilot |
| PROF-10 `v2.2` | **Skill tags** — optional, from a configurable list (e.g. bilingual, billing experience, saree draping). Self-declared by the worker, confirmable by ops. | `[P]` — helps ops match for retail and clothing shops; tag list is data, never hardcoded |

### 7.3 Offers (OFFER)

| ID | Requirement | Tag |
|---|---|---|
| OFFER-01 | Offers are created by ops and delivered by push, visible in the app. | `[D]` |
| OFFER-02 | An offer displays: role, area (never street address), date, start and end time, duration, pay amount, requirements to bring or wear. | `[D]` |
| OFFER-03 | Accept or decline. | `[D]` |
| OFFER-04 | Offers carry an expiry; on lapse, ops is notified. | `[P]` |
| OFFER-05 | Declining optionally captures a reason from a short fixed list. | `[P]` — reason data is what improves matching |
| OFFER-06 | Shift duration is visible and filterable, distinguishing short shifts (3–4h) from full-day engagements. | `[P]` — a student fitting work around classes should not have to read every time range |
| OFFER-07 | **Confirmed headcount for the shift is shown on the offer.** | `[P]` — nobody should accept into an unknown group size; matters most for women evaluating a night shift |
| OFFER-08 | Scheduled end time is shown prominently, not only as part of a time range. | `[P]` |
| OFFER-09 | Business identity and precise location are not exposed before booking is confirmed. Area only. | `[P]` — protects against the match completing off-platform |

Browse is not built. `[D]` See change #1 (v2.0).

### 7.4 Confirmations (CONF)

| ID | Requirement | Tag |
|---|---|---|
| CONF-01 | Prompt to confirm attendance the evening before a booked shift. | `[D]` |
| CONF-02 | Prompt to confirm attendance on the morning of the shift. | `[D]` |
| CONF-03 | Prompts also delivered outside the app via MSG91, so a worker who has not opened the app is still reached. | `[D]` |
| CONF-04 | Non-response or negative response **surfaces to ops immediately**, so a replacement can be arranged before the shift starts. | `[D]` |
| CONF-05 | Worker can cancel a booked shift, with a reason, at any point before it starts. | `[P]` — an early honest cancellation is far cheaper than a no-show and must not be discouraged |

### 7.5 Attendance capture (CHK)

This is the reliability signal. Everything the product claims rests on it.

| ID | Requirement | Tag |
|---|---|---|
| CHK-01 | Check in at the shift location by capturing a photograph together with device location. | `[D]` |
| CHK-02 | Check-in permitted only within a geofence around the location and within a time window around shift start. | `[P]` — values `[O]` |
| CHK-03 | **Detect and reject mock or simulated location; flag the attempt to ops.** | `[D]` — spoofing is trivial on Android; without this the score can be silently falsified, which hollows out the only differentiator. `v2.2` A flag never forfeits pay or ends an account automatically (BR-23) |
| CHK-04 | **Offline capture and queue**, transmitted when connectivity returns, preserving original capture time and location. | `[D]` — shops are where signal is worst; a failed upload would otherwise record a false no-show against a worker's income |
| CHK-05 | Business-supplied code available as fallback or additional verification on high-value shifts. | `[D]` — optional, not required on every shift |
| CHK-06 | Check out at end of shift, capturing location. | `[D]` |
| CHK-07 | A booked shift with no check-in by the end of the grace window is a no-show; ops notified. | `[D]` — window value `[O]` |
| CHK-08 | Location requested only in the context of a shift. No tracking outside check-in and check-out. | `[D]` |

### 7.6 Safety (SAFE)

Full detail in the *Safety & Segment Addendum*.

| ID | Requirement | Tag |
|---|---|---|
| SAFE-01 | **One-tap SOS** from any screen, raising a flagged alert to ops with last known location and shift context. | `[P]` — pilot treatment can be simple: a flagged emergency that rings ops directly |
| SAFE-02 | **On check-in, an SMS is sent automatically to the worker's nominated trusted contact** with shift location, business name and scheduled end time. Triggered server-side, not from the device. | `[P]` — highest-leverage safety feature available |
| SAFE-03 | **Missing check-out escalation.** Where check-out does not occur within a grace window after scheduled end, ops receives a **priority alert, distinct from and more urgent than a standard no-show flag.** | `[P]` — a missing check-in means someone didn't come; a missing check-out after a night shift means someone hasn't left |
| SAFE-04 | Businesses may flag a shift **women-preferred** or **women-only**. Business-initiated only; never inferred by the system. | `[P]` |
| SAFE-05 | Venue vetting status is visibly reflected on the offer, not merely true in the backend. | `[P]` |
| SAFE-06 | Where a shift extends past a defined hour, transport terms are part of the offer and visible before acceptance. | `[P]` — hour value `[O]` |
| SAFE-07 `v2.2` | Where a crew lead is on the shift, the lead can raise a safety escalation to ops on behalf of the team. This **adds to** each worker's own SOS and never replaces it. | `[P]` |

### 7.7 History and standing (HIST)

| ID | Requirement | Tag |
|---|---|---|
| HIST-01 | View upcoming booked shifts. | `[D]` |
| HIST-02 | View completed shifts with date, role, hours and pay. | `[D]` |
| HIST-03 | Ratings shown. | `[O]` — individually or as an aggregate |
| HIST-04 | No-shows visible to the worker with the recorded reason. | `[P]` — a worker must be able to see a mark that affects their income |
| HIST-05 | Worker can dispute a no-show or a rating. | `[P]` |

### 7.8 Notifications and support (NOTIF, SUP)

| ID | Requirement | Tag |
|---|---|---|
| NOTIF-01 | Push for: new offers, offer expiry, confirmation prompts, shift changes or cancellations, replacement requests. | `[D]` |
| NOTIF-02 | MSG91 fallback where push fails or the worker has not engaged. | `[D]` |
| NOTIF-03 | Notification content in the worker's selected language. | `[P]` |
| SUP-01 | Reach ops via WhatsApp from within the app. | `[D]` |
| SUP-02 | Report a problem against a specific shift. | `[P]` |
| SUP-03 | A support route staffed by a woman team member, for safety concerns a worker may not wish to raise otherwise. | `[P]` |
| SUP-04 `v2.2` | A labelled route to report that someone — a partner, a crew lead or anyone else — asked for money or a share of pay. Reports reach the Area Coordinator, and the reporter is protected (BR-19). | `[P]` |

### 7.9 Community Partners (PART) `v2.2`

All `[P]`. Pilot treatment is stated per row: most of this runs by hand until referral reliability
is shown.

| ID | Requirement | Pilot treatment |
|---|---|---|
| PART-01 | Partner record: name, phone, community type, area, referral code, status. | Spreadsheet kept by the Area Coordinator |
| PART-02 | Referral code captured at worker signup, extending PROF-04: source = "referral" plus partner ID. An unrecognised code never blocks signup; it is stored and flagged to ops. | **Built** — one optional field |
| PART-03 | Report per partner: referred workers, first shifts completed, attendance rate, no-shows. | Spreadsheet from console data |
| PART-04 | Partner payouts calculated from completed, checked-in shifts only. Monthly export for UPI payout. Payout amounts are `[O]` (Open Decision 15); do not copy a competitor's figure. | Spreadsheet; paid by UPI monthly |
| PART-05 | Worker-facing notice at signup: no one can charge you to join or take a share of your pay; report it here. | **Built** — copy on the number-entry screen (AUTH-04) and a support route (SUP-04) |

**Payment structure.** `[P]` Nothing is paid for a sign-up. A first payment is due when a referred
worker completes their first shift with a verified check-in; a second once the worker has completed a
set number of shifts with no no-shows. Paid by us, by UPI, monthly. Both amounts and the shift count
are set from pilot economics (Open Decision 15).

### 7.10 Crew Leads (LEAD) `v2.2`

All `[P]`. At pilot the lead is assigned by ops on WhatsApp and the duties below are carried out
without dedicated screens. The rows describe what is built once the pilot supports it.

| ID | Requirement | Pilot treatment |
|---|---|---|
| LEAD-01 | Crew-lead flag on a worker, set by ops only. | **Built** — one flag on the worker record (OPS-17) |
| LEAD-02 | A booking can include a lead slot. The offer shows the lead premium and the lead's duties before the worker accepts. | Premium and duties stated in the WhatsApp offer |
| LEAD-03 | Lead's shift view: team first names, arrival status, button to alert ops. No phone numbers. | Ops-created WhatsApp group; lead reports by message |
| LEAD-04 | Lead confirms the team's finish time at check-out, stored next to each worker's own check-out. | Lead messages finish time; ops records it |
| LEAD-05 | Business is told the lead's name as its on-site contact. | Ops tells the business on WhatsApp |

**When a lead is used.** Any booking with several workers at one site, above a team size ops sets
(Open Decision 16) — e.g. a wedding service team or a festival-week showroom crew.

**Lead duties on the shift.** Head count at start time and immediate word to ops if anyone is
missing, so replacement starts earlier; single on-site contact for the business; brief the team on
the business's instructions; first responder for safety (SAFE-07); confirm finish time and hours at
check-out (LEAD-04).

---

## 8. Functional requirements — operations console

At pilot the console is the product for everyone except the worker.

| ID | Requirement | Tag |
|---|---|---|
| OPS-01 | Create and manage businesses, venues and shifts. | `[D]` |
| OPS-02 | Match workers to shifts manually, with the candidate list ordered by ops-relevant signals. | `[D]` |
| OPS-03 | Issue, withdraw and re-issue offers. | `[D]` |
| OPS-04 | See confirmation status for every upcoming shift at a glance, with non-responders surfaced first. | `[P]` — this is the primary no-show prevention surface |
| OPS-05 | **Redeploy a worker** — reassign an idle or checked-in worker from one shift to another mid-session. | `[P]` — the operational primitive that makes pooled standby real |
| OPS-06 | Trigger a replacement for a no-show and track it to fill. | `[D]` |
| OPS-07 | Review queue for new worker registrations, with approve and reject plus reason. | `[P]` |
| OPS-08 | Duplicate-account flagging on name, photograph, area and device, for human review — never automatic action. | `[P]` — shared devices are legitimate, so this is a review signal, not a block |
| OPS-09 | Mock-location and integrity flags surfaced for review. | `[P]` |
| OPS-10 | Priority alert queue distinguishing safety escalations (SAFE-01, SAFE-03, SAFE-07) from routine operational alerts. | `[P]` |
| OPS-11 | **Log a named-worker repeat request** — when a business asks for a specific worker again. | `[P]` — see §9 |
| OPS-12 | **Record ops handling time per fill.** | `[P]` — see §9 |
| OPS-13 | Merge or link accounts identified as the same person, preserving combined history. | `[P]` |
| OPS-14 `v2.2` | **Export worker onboarding and exit records** for any date range, with the fields aggregator reporting is likely to need (worker identity reference, date joined, date activated, date exited, reason). | `[P]` — needed whatever the answer to Open Decision 11; the Social Security (Central) Rules require real-time or daily reporting if we are an aggregator (LEG-06) |
| OPS-15 `v2.2` | **Tell the business on WhatsApp as each worker checks in** — name and time — in one action from the console. | `[P]` — a lighter, honest version of a competitor's live map; fits concierge and gives the business proof the service is working |
| OPS-16 `v2.2` | **Business close-out**: the business confirms the hours worked, by WhatsApp reply or a link, within a 24-hour dispute window. Logged against the booking alongside each worker's own check-out. | `[P]` — evidence for payment follow-ups while the business pays the worker directly (BR-01) |
| OPS-17 `v2.2` | Set and clear the crew-lead flag on a worker (LEAD-01). | `[P]` |
| OPS-18 `v2.2` | Partner ID shown on the worker record and carried into the onboarding export, so partner reports (PART-03) can be built from console data. | `[P]` |
| OPS-19 `v2.2` | Matching candidate list (OPS-02) also shows skill tags (PROF-10), recruitment source and the crew-lead flag. | `[P]` |

---

## 9. Instrumentation — the pilot's actual output

`[P]` throughout.

| ID | What is measured | Why it cannot be skipped |
|---|---|---|
| INST-01 | **Ops minutes per fill**, stopwatched end to end for at least the first 30 fills | Decides whether automation is optional or existential. Founder time counts even though you don't invoice yourselves |
| INST-02 | **Named-worker repeat requests**, logged by ops when they arrive by WhatsApp | In phase 1 no money flows through us, so a delighted business that hires our worker directly is indistinguishable from a churned one. This log is the correction |
| INST-03 | Reason every business stops booking, asked directly | Same reason as INST-02 |
| INST-04 | No-show rate, per worker and overall | Sets the true size of the standby bench, which sets the cost of the guarantee |
| INST-05 | Standby utilisation — how many standby workers were held versus deployed, per cluster | The pooled-bench ratio is assumed today; this replaces the assumption |
| INST-06 | Recruitment source against subsequent reliability. `v2.2` Broken down by partner where the source is a referral | Tests whether referral is the cheap reliability lever it appears to be — and is the gate for building PART screens (§3) |
| INST-07 | Fill rate and time to fill | Basic operational health |
| INST-08 `v2.2` | **Arrival rate** (share of confirmed workers who checked in on time) and **time to replace** a no-show, recorded consistently enough to publish | Competitors claim reliability without showing it. Publishing true numbers is a differentiator — but only once they are true. Nothing is published during the pilot without a recorded decision |
| INST-09 `v2.2` | Time from shift start to ops learning a worker is missing, on shifts with and without a crew lead | Tests whether the crew lead actually moves the no-show signal earlier, which is the whole case for the role |

Nothing here needs to be a dashboard. A spreadsheet is sufficient and probably better. The
requirement is that the data exists and is captured consistently, not that software presents it.

---

## 10. Business rules

| ID | Rule | Tag |
|---|---|---|
| BR-01 | No payment is processed in the application. Payment between business and worker occurs outside the platform. | `[D]` — `v2.2` see Open Decision 3 |
| BR-02 | No direct messaging channel between worker and business. | `[D]` |
| BR-03 | Business identity and precise location are not exposed to the worker before booking confirmation. | `[P]` |
| BR-04 | Matching is performed by ops. The application presents outcomes; it does not decide them. | `[D]` |
| BR-05 | A no-show is recorded against the worker's reliability score. | `[D]` |
| BR-06 | Replacement is initiated by ops, not automatically by the system. | `[D]` |
| BR-07 | The business receives a free replacement on a no-show, at best-effort speed, with a personal call from ops. Service-level windows and credits are a later phase. | `[D]` |
| BR-08 | **A worker is never charged** for registration, verification, access to shifts, or any platform function. | `[D]` |
| BR-09 | One mobile number maps to one worker account; one worker holds one account. | `[P]` |
| BR-10 | Reliability history attaches to the worker, not the phone number, and survives a device change. | `[P]` |
| BR-11 | Only vetted, active accounts receive offers. | `[P]` |
| BR-12 | **Ops shall not match a lone woman into a shift ending after a defined hour unless at least one other AssuredGig worker is booked on the same shift.** This applies regardless of whether the worker herself would accept a lone booking. | `[P]` — pending Open Decision 1, may become a hard system constraint |
| BR-13 | Age verification is a precondition of an active account. There is no active account without it. | `[D]` |
| BR-14 | Women-preferred/women-only is set by the business at posting time and never inferred. | `[P]` |
| BR-15 `v2.2` | A Community Partner **never collects, holds or deducts any part of a worker's pay**. The worker is told this at signup. | `[P]` |
| BR-16 `v2.2` | A Community Partner **never charges a worker anything**, in any form. This keeps BR-08 true end to end. | `[P]` |
| BR-17 `v2.2` | A Community Partner cannot be, or act for, the business that books the workers they referred (no self-dealing). | `[P]` |
| BR-18 `v2.2` | Referral payments are earned only on completed, checked-in shifts, and stop for a referred worker whose no-show rate passes a threshold. | `[P]` — threshold `[O]`, Open Decision 15 |
| BR-19 `v2.2` | A worker who reports being asked for money by a partner or crew lead is protected from any consequence, and the partner or lead is removed from the role. | `[P]` |
| BR-20 `v2.2` | **Crew-lead limits.** Each worker does their own check-in and check-out; the lead cannot check in or out for others. The lead does not receive other workers' phone numbers — contact goes through ops or an ops-created group. The lead has no power to discipline, fine or dock anyone's pay. The lead premium is shown before the worker accepts. | `[P]` |
| BR-21 `v2.2` | Where a team includes women, a woman crew lead is preferred. Night shifts follow BR-12. | `[P]` |
| BR-22 `v2.2` | **Minimum pay floor.** Ops refuses a booking below a floor per role and shift length (no 12-hour shift at a half-day rate). Floor values are configuration (NFR-09), set under Open Decision 9. | `[P]` |
| BR-23 `v2.2` | **Earned pay is never forfeited automatically.** An integrity flag, dispute or suspected spoof goes to human review (CHK-03, OPS-09) before any consequence. | `[P]` — marked as a settled position in the 2 Dec competitor review; awaiting recorded approval |

---

## 11. Non-functional requirements

| ID | Requirement | Tag |
|---|---|---|
| NFR-01 | Usable on low-end Android without perceptible lag on core flows. | `[D]` |
| NFR-02 | Tolerates intermittent connectivity: viewing booked shifts and initiating check-in work offline, syncing on reconnection. | `[D]` |
| NFR-03 | Photographs compressed on-device before upload; data usage modest on metered prepaid plans. | `[P]` |
| NFR-04 | **All interface text externalised for translation. No layout may assume Latin text metrics** — Indian scripts run 30–50% longer and taller. Nothing containing text has a fixed height. | `[P]` — required by the Tamil-first, then South-Indian-languages roadmap |
| NFR-05 | Authentication tokens in secure device storage. | `[P]` |
| NFR-06 | Interactive targets ≥48dp, high contrast, usable outdoors and by workers who read slowly. `v2.2` Every text and background pair at least 4.5:1 (Colour System v1). | `[P]` |
| NFR-07 | Personal data limited to what the service requires; location captured only at attendance events. | `[P]` |
| NFR-08 | **Geography is a data hierarchy** — state → district → city → locality, with coordinates, service radius and a live flag. No city name is hardcoded anywhere. | `[D]` — adding a city must be a data commit, not a migration |
| NFR-09 | **Wage floors are configuration** attached to a state-and-role pair, never a constant. Minimum wages are notified per state, per employment, per skill grade. `v2.2` The BR-22 pay floor uses the same configuration. | `[D]` |
| NFR-10 | SOS reachable in one tap from any screen, never buried in settings. | `[P]` |
| NFR-11 `v2.2` | An incident-response contact and process exist before any identity document or personal data is handled on our systems (LEG-07). | `[P]` |

---

## 12. Legal and compliance constraints

Stated as requirements because they shape the build, not as background.

| ID | Constraint | Tag |
|---|---|---|
| LEG-01 | Under-18 workers cannot be engaged in the categories this platform staffs. No parental-consent exception applies. Hard gate at registration. | `[D]` |
| LEG-02 `v2.1` | **Women's night-shift conditions** — group size, transport, written consent — are governed by state Shops and Establishments rules and vary by state. **A labour-law opinion is required before the first night shift involving a woman is matched**, not before a later phase. Two unreconciled readings of Tamil Nadu's package are on file: (a) an in-force executive notification tied to the 2025–2028 24×7 permission cycle (8 PM–6 AM, written consent, transport, internal complaints committee); (b) a possibly separate pending Shops and Establishments amendment. Primary Gazette text not yet reached. | `[O]` — blocks BR-12, SAFE-06 |
| LEG-03 | Our position is **facilitator, not employer of record**. Ops selects workers, influences pay, scores performance and penalises no-shows — a meaningful degree of control. This needs testing against PF/ESI and deemed-employment risk. `v2.2` The crew-lead role and partner payments add to this question (LEG-09, LEG-11). | `[O]` |
| LEG-04 `v2.1` | If identity documents are collected, DPDP Act obligations arise. Part of the same decision as Open Decision 4. Enforcement is staged: 14 Nov 2025 → ~Nov 2026 → Q1 2027 → 13–14 May 2027. As of 7 Sep 2026 the Data Protection Board had no Chairperson or Members appointed and no enforcement actions. `v2.2` Not re-checked since; the ~Nov 2026 stage date has now passed, so confirm current status before relying on it. | `[O]` |
| LEG-05 | Both brands are trademarks owned by a single company. Class 35 (employment agency and staffing services). | `[D]` |
| LEG-06 `v2.1` `v2.2` | **eShram aggregator registration** under the Social Security (Central) Rules, notified 8 May 2026 (Code on Social Security in force since 21 Nov 2025). If we are an aggregator: register on the e-Shram aggregator module and upload worker records within 45 days; afterwards report onboarding and exits in real time or daily. A welfare contribution of 1–2% of turnover, capped at 5% of payouts to workers, becomes payable once the government notifies it; late payment carries 12% interest. The registration deadline of 21 June 2026 was not extended — if the obligation applies and we are unregistered, that is about 166 days overdue as of 4 Dec 2026. If the company is not yet incorporated or operating, confirm with the CA when the obligation attaches. | `[O]` — urgent, founder-owned; Open Decision 11 |
| LEG-07 `v2.1` | **CERT-In 6-hour incident reporting** — cybersecurity incidents, which can include data breaches, must be reported to CERT-In within 6 hours of detection. Presently binding, independent of the DPDP phase-in and of Open Decision 4. | `[P]` — Open Decision 12; NFR-11 |
| LEG-08 `v2.2` | **Gig-worker welfare boards.** Tamil Nadu has had a platform gig workers' welfare board since December 2023; aggregators are expected to register with it, and accident cover doubled to ₹10 lakh from 1 Sep 2026. A National Social Security Board for gig and platform workers was constituted around October 2026. | `[O]` — quarterly watch; Open Decision 13 |
| LEG-09 `v2.2` | **Partner as labour contractor.** If a partner brings workers and is paid per worker, could they, or we, be treated as a labour contractor under the OSH Code (contractor licensing above the worker threshold)? BR-15 and BR-16 are designed to keep partners clearly outside the contractor role. | `[O]` — CA brief; Open Decision 17 |
| LEG-10 `v2.2` | **TDS on partner payments.** Whether TDS is due on referral payments (as commission or brokerage), and above what amount. | `[O]` — CA brief; Open Decision 17 |
| LEG-11 `v2.2` | **Crew-lead status.** Whether supervising others changes a crew lead from independent gig worker to something else; and whether the lead premium counts as payment to a gig worker for aggregator reporting and contribution. | `[O]` — CA brief; Open Decision 17 |

---

## 13. Open decisions register

| # | Decision | Blocks | Owner |
|---|---|---|---|
| 1 | Labour-law opinion: women's night-shift conditions, per state. `v2.1` Two readings of the Tamil Nadu package are on file (LEG-02); needs counsel, not further research | BR-12, SAFE-06, BR-21, and whether night rules are ops guidance or hard system constraints | Founders + labour counsel |
| 2 | Facilitator vs deemed-employer status; PF/ESI exposure | LEG-03, and Phase 2 design | Founders + CA + labour counsel |
| 3 | How money moves in Phase 2 (the step-6 decision). `v2.2` Two competitors now offer business-funded escrow and same-day UPI to workers, which is becoming what workers expect. Decide whether Razorpay escrow, or a "deposit to confirm" pilot, moves earlier than Phase 2. Needs the CA's answer on GST | Confirms BR-01 holds; gates payouts | Founders |
| 4 | Identity documents — captured in-app or handled offline by ops | AUTH-07 mechanics, OPS-07, LEG-04, NFR-11, and the whole data-protection surface | Founders |
| 5 | Geofence radius, check-in window, no-show grace period, check-out grace period | CHK-02, CHK-07, SAFE-03 | Founders + ops |
| 6 | The "late hour" threshold triggering transport and group-deployment rules | SAFE-06, BR-12 | Founders + counsel |
| 7 | Ratings shown individually or in aggregate | HIST-03 | Founders |
| 8 | Minimum supported Android version | NFR-01 | Engineering |
| 9 | Per-role wage bands for Kanyakumari. `v2.1` Tamil Nadu revised minimum wages from 1 April 2026; partial rate data found, Kanyakumari zone and role-category mapping still missing. `v2.2` Also sets the BR-22 pay floor. Outside reference points, not local data: Krewzaa lists retail ₹750–1,100 per shift and events ₹1,000–1,600 per day (Bengaluru/Hyderabad); a Ziggers worker review complains of ₹500–600 for 12 hours | Offer content, bench recruitment, site copy, BR-22 | Founders — needs field data |
| 10 | Maps provider | Independent of GPS check-in, which is settled | Engineering |
| 11 | `v2.1` `v2.2` **Urgent.** Is Assured Works an "aggregator" under the Code on Social Security? If yes, confirm e-Shram registration status now, and set up onboarding/exit reporting and Tamil Nadu board registration | LEG-06, OPS-14 | Founders + CA |
| 12 | `v2.1` Confirm CERT-In incident-reporting readiness before any personal data is held | LEG-07, NFR-11 | Founders |
| 13 | `v2.1` Tamil Nadu gig-workers' welfare board — quarterly watch item | LEG-08 | Founders |
| 14 | `v2.2` **Lead segment.** Keep events first (§6.1, `[D]`), switch to retail and clothing shops first (website brief), and whether brand activation / in-store promoters joins as a segment | §6.1, bench composition, shop-visit targeting, website order, role pages | Founders |
| 15 | `v2.2` Partner payout amounts, the shift count for the second payment, and the no-show threshold that stops payments | PART-04, BR-18 | Founders — from pilot economics |
| 16 | `v2.2` Crew-lead premium amount, and the team size at which a lead is assigned | LEAD-02, offer content | Founders + ops |
| 17 | `v2.2` CA and lawyer questions on the new roles: contractor risk, TDS, crew-lead status, lead premium reporting | LEG-09, LEG-10, LEG-11; whether either role launches | Founders + CA + labour counsel |
| 18 | `v2.2` Business fee: per worker, per booking or included; GST on the full amount or on our margin. The pilot still states no figure (change #5, v2.0) | Website "how it works" and FAQ copy, OPS-16 | Founders + CA |
| 19 | `v2.2` Business dispute process beyond the 24-hour close-out window: who decides, how fast, what the business is told | OPS-16 | Founders + ops |

---

## 14. Acceptance criteria

The pilot system is accepted when all of the following hold.

**Worker journey.** A worker who has never used the application can, in Tamil, unaided, on a slow
connection: choose their language, understand before entering anything that the platform is free,
register with their mobile number, complete a profile, be verified, receive an offer, accept it,
respond to both confirmation prompts, check in at the location with a photograph, check out, and see
the completed shift in history.

**Safety.** She can nominate a trusted contact who is notified automatically on her check-in, and
reach an SOS action in one tap from anywhere in the app.

**Student fit.** A worker can set a recurring availability pattern and a blackout window in under
30 seconds, and receives no offers during that window.

**Age gate.** No worker under 18 can reach an active account by any path.

**Operations.** Ops can see every worker event in the console in time to act on a failure before the
shift starts; can redeploy a worker between shifts; receives a priority alert distinct from a routine
no-show when a check-out is missed; and can log a named-worker repeat request and record handling
time per fill.

**Referral capture.** `v2.2` `[P]` A referred worker can enter a partner code at signup; an
unrecognised code never blocks signup; the no-charge notice is shown before the number is entered;
and a money-demand report reaches the Area Coordinator.

**Compliance.** `v2.2` `[P]` Ops can export onboarding and exit records for any date range.

**Business proof.** `v2.2` `[P]` Ops can tell a business that a worker has checked in, and record the
business's confirmation of hours, each in one action.

**Instrumentation.** At the end of the pilot, the four questions in §2 can be answered with recorded
data rather than recollection — including, for question 4, whether partner-referred workers are more
reliable than others.

---

## 15. Glossary

**Shift** — a single time-boxed engagement at one business. **Offer** — a shift presented to a
specific worker. **Booking** — an accepted offer. **Check-in** — the geolocated, photographed arrival
event. **No-show** — a booking with no check-in by the end of the grace window. **Replacement** — a
substitute booking created after a no-show. **Reliability score** — the derived measure of a worker's
attendance and performance history. **Concierge** — a process performed by a human operator that
will later be automated. **Cluster** — shifts grouped by date, area and interchangeable role, across
which one standby bench can serve. **Redeployment** — moving an idle or checked-in worker from one
shift to another mid-session. **Community Partner** `v2.2` — a trusted local figure who refers
workers with a personal code and is paid by us only on completed, checked-in shifts. **Crew Lead**
`v2.2` — an experienced worker, flagged by ops, who leads a multi-worker booking on site for a
premium. **Lead slot** `v2.2` — the place on a booking reserved for the crew lead. **Area
Coordinator** `v2.2` — our staff member running operations in one town. **Close-out** `v2.2` — the
business's confirmation of hours worked at the end of a booking. **Aggregator** `v2.2` — a platform
connecting gig workers with buyers, as defined by the Code on Social Security; whether we are one is
Open Decision 11.
