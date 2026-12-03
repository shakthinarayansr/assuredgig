# Product Requirements Document
## AssuredCrew Pilot — v2.2

| | |
|---|---|
| **Entity** | Assured Works Technologies Pvt Ltd (proposed) |
| **Scope** | Worker app (AssuredGig, Android) + Operations console (web) |
| **Status** | Draft v2.2 — supersedes v2.1 (26 Sep 2026) and v2.0 (28 Aug 2026) |
| **Date** | 4 December 2026 |
| **Derived from** | AssuredCrew Pilot BRD v2.2 |

**Supersedes:** PRD v2.0 and v2.1; AssuredGig Worker App PRD v0.1, Frontend PRD v0.1, and the
console-shaped portions of the Backend PRD v0.1. The Backend and Frontend **TRDs** remain valid —
this document changes *what* is built and *what it looks like*, not *how* it is engineered, except
where noted in §1.

**Ownership boundary.** This document owns screens, journeys, states and copy intent. It does not
own validation logic, threshold values or scoring definitions — those belong to the backend
documents and are referenced here, never restated. Any value appearing in this document is
illustrative and served from configuration at runtime.

**Approval rule for v2.2.** As in the BRD: nothing added in v2.2 is tagged `[D]`, because nothing
from the 2 December documents has a recorded approval. Additions that are not needed at pilot are
specified now but kept **behind feature flags that are off at pilot**, so the build is ready
without being committed.

**Tags:** **`[D]`** decided · **`[P]`** proposed, needs a yes/no · **`[O]`** open fork. Items new or
revised in this version carry a **`v2.2`** marker; items from the September amendment carry `v2.1`.

> Transcribed from `AssuredCrew_Pilot_PRD_v2.2.pdf` (4 Dec 2026). The PDF is the source; if this
> file and the PDF disagree, the PDF wins and this file is the bug.

---

## 1. What changed

### 1.1 In v2.2 (4 December 2026)

| # | Change | Product effect |
|---|---|---|
| 1 | **Design system replaced** | Teal/amber retired (September 2026). AssuredGig blue for the app, AssuredCrew blue for the console, one shared status set, SOS red reserved for safety. §9 rewritten. Affects every screen's colour, not its structure |
| 2 | **Referral code at signup** | S-07 gains an optional code field when the source is "referred by someone". An unrecognised code never blocks signup (BRD PART-02) |
| 3 | **No-charge notice widened** | S-02 says no one — including whoever referred you — can charge you or take a share of pay. S-30 gains a labelled "Someone asked me for money" route (BRD PART-05, SUP-04) |
| 4 | **Skill tags** | S-06 gains optional skill tags from a configured list (BRD PROF-10) |
| 5 | **Crew lead specified, flagged off** | Lead variant of the offer (S-12), new lead shift view (S-32), lead variant of check-out (S-18). Behind `crew_lead_enabled`, off at pilot; ops runs leads on WhatsApp |
| 6 | **Console additions** | C-13 onboarding/exit export, C-14 business check-in notice, C-15 business close-out, C-17 crew-lead flag — all at pilot. C-16 partners specified, flagged off |
| 7 | **Notification matrix** | Three business-facing and one lead-facing row added |
| 8 | **Open decisions** | §10 gains rows for lead segment, crew lead, partner payouts and payment timing |

### 1.2 In v2.1 (26 September 2026) `v2.1`

No screens, journeys or states changed. §10 gained a traceability note pointing to the updated DPDP
timeline (BRD LEG-04) and to the new aggregator-registration and CERT-In constraints (BRD LEG-06,
LEG-07), without restating any values.

### 1.3 In v2.0 (28 August 2026), from v0.1

| # | Change | Product effect |
|---|---|---|
| 1 | Browse closed | The `browse_enabled` flag and the fourth tab are **removed**, not defaulted off. Two screens deleted. Website copy changes instead. |
| 2 | Safety module added | New: SOS affordance, trusted contact, headcount and end-time on offers, missing-check-out escalation. Affects 6 screens. |
| 3 | Student fit added | New: availability pattern, blackout windows, duration filter. Affects 3 screens. |
| 4 | Age gate hardened | Registration gains a terminal rejection state that must not read as appealable. |
| 5 | Recruitment source captured | One field added to onboarding. |
| 6 | Ops console promoted to first-class | v0.1 treated it as out of scope. At pilot it is the product for everyone except the worker. §7 is new. |
| 7 | Redeployment | New console capability; the primitive that makes pooled standby work. |
| 8 | Instrumentation surfaces | Repeat-request logging and per-fill timing become console affordances. |
| 9 | CHK-03 and CHK-04 promoted to `[D]` | Mock-location detection and offline queueing are no longer optional. Affects the attendance flow's error states. |

---

## 2. Product principles

Tie-breakers, in priority order, for questions no requirement answers.

1. **The signal is sacred.** `[D]` Any trade-off between convenience and check-in integrity resolves
   toward integrity.
2. **Safety outranks flow.** `[P]` Where a safety affordance and a conversion metric conflict,
   safety wins. A slower onboarding that a woman trusts beats a faster one she abandons.
3. **One end of an operator-run process.** `[D]` The worker is never asked to decide what ops has
   already decided.
4. **Offer-driven, not search-driven.** `[D]` The default surface is what has been offered, not what
   exists.
5. **Assume the connection is broken.** `[D]` Offline is the expected state at check-in.
6. **Assume the reader is slow, the sun is bright, the phone is cheap.** `[P]`
7. **Never leave the worker without a next step.** `[P]` Errors name the action, not the fault.
8. **Money and distance first.** `[P]` The decision order is pay, distance, date.
9. **Trust is the conversion barrier, not persuasion.** `[P]` This audience has been targeted by
   registration-fee scams. "We never charge you" does more work than any benefit copy.
10. **No one stands between the worker and their pay.** `v2.2` `[P]` Not a partner, not a crew lead,
    not us. Any screen that involves a third party — a referral, a lead — restates this rather than
    assuming the worker remembers it.

---

## 3. Information architecture — worker app `[P]`

Three tabs, one level deep, plus two contextual flows. **The fourth Browse tab from v0.1 is
removed.**

| Destination | Contains | Entry |
|---|---|---|
| **Shifts** (home) | Offers, upcoming bookings, active shift | Default tab |
| **History** | Completed shifts, no-shows, standing | Tab |
| **Profile** | Identity, work settings, safety settings, language, support | Tab |
| **Shift detail** | The action surface for one shift. `v2.2` On a lead booking, includes the lead shift view (S-32) | From any list |
| **Attendance** | Check-in and check-out capture | From shift detail, time-gated |

**No home dashboard.** `[D]` A summary would push expiring offers below a fold. The home tab *is*
the action list.

**SOS is global.** `[P]` Reachable in one tap from every screen — a persistent affordance in the
app bar, not an item inside Profile. This is the one exception to the three-tab structure and it is
deliberate: a safety control that requires navigation is not a safety control (NFR-10).

**The crew lead adds no tab.** `v2.2` `[P]` A lead is a worker with an extra duty on one shift, so
the lead view lives inside that shift's detail, not in the navigation.

---

## 4. Worker screens

### 4.1 Onboarding

| ID | Screen | Purpose | States | Traces |
|---|---|---|---|---|
| S-01 | Language select | First screen, before anything else | Default | AUTH-01 |
| S-02 | Free-to-join + number entry | Establish legitimacy, then collect number | Idle · invalid · submitting · rate-limited | AUTH-02, AUTH-04, PART-05 `v2.2` |
| S-03 | OTP entry | Verify | Waiting · auto-filled · wrong · expired · resend cooldown · locked out | AUTH-02 |
| S-04 | Consent | Terms, privacy, and separate messaging opt-in | Default · declined | AUTH-08 |
| S-05 | Name + area | Minimum identity | Idle · invalid · submitting | PROF-01, PROF-02 |
| S-06 | Roles | What they'll work. `v2.2` Optional skill tags beneath | Idle · none selected · `v2.2` tags added | PROF-01, PROF-10 `v2.2` |
| S-07 | Recruitment source | How they heard of us. `v2.2` Optional referral code | Default · `v2.2` referral selected · code entered · code not recognised | PROF-04, PART-02 `v2.2` |
| S-08 | Photograph | In-app capture only | Camera · captured · retake · permission denied | PROF-03 |
| S-09 | Age verification | Confirm 18+ | Pending · **rejected (terminal)** | AUTH-07, LEG-01 |
| S-10 | Awaiting verification | Post-submission holding state | Pending · approved · rejected-with-reason | OPS-07 |

**S-01 carries no branding-heavy copy.** `[P]` Two large, high-contrast choices in their own
scripts. Nothing precedes it.

**S-02 states the free-to-join promise before the number field, not after.** `[P]` This is where
scam-wariness peaks; placing it below the fold wastes it. `v2.2` The promise covers third parties
too: no one, including whoever told you about us, can charge you to join or take a share of your
pay. One sentence, same weight as the free-to-join line — not a footnote.

**S-06 skill tags are optional and skippable.** `v2.2` `[P]` A worker with no tags must not feel
they have failed a step. Tags come from a configured list; no free text.

**S-07 referral code never blocks.** `v2.2` `[P]` The code field appears only when "referred by
someone" is chosen. A code that does not match a partner is accepted, stored and flagged to ops —
the worker sees no error. A worker who mistypes a code must not be locked out of joining, and must
not be told their referrer is "invalid".

**S-09 rejection is terminal and must read that way.** `[D]` No "contact support," no appeal
affordance, no wording implying ops can override. Design the copy so the refusal happens once, in
the app.

**S-10 is where this funnel most likely leaks.** `[P]` Vetting is a human step that may take a day.
The screen must state what happens next, roughly how long, and offer a **WhatsApp route to a
human**.

### 4.2 Shifts (home)

| ID | Screen | Purpose | States | Traces |
|---|---|---|---|---|
| S-11 | Shifts list | Offers and bookings | Empty · offers only · bookings only · mixed · loading · offline | OFFER-01 |
| S-12 | Offer detail | Accept or decline | Open · accepting · declining · expired · withdrawn · `v2.2` lead offer | OFFER-02/03, LEAD-02 `v2.2` |
| S-13 | Decline reason | Capture why | Default | OFFER-05 |
| S-14 | Booking detail | The confirmed shift | Upcoming · confirm-due · check-in-window-open · active · complete | CONF-01/02 |
| S-15 | Cancel booking | Early honest exit | Confirm · reason · submitting | CONF-05 |

**Offer card content and hierarchy** `[P]` — the single most-repeated element in the product:

1. **Pay** — largest element, tabular lining numerals, unit beneath in small muted text
2. **Role**
3. **Area** — never street address (BR-03, OFFER-09)
4. **Date and hours**, with **end time given its own weight** (OFFER-08)
5. **Duration badge** — short shift vs full day (OFFER-06)
6. **Headcount** — "You + 5 others booked" (OFFER-07)
7. **Requirements** as small pills, only if present
8. **Verified-venue mark** (SAFE-05)
9. **Women-only mark**, where flagged (SAFE-04)

**Lead offer variant.** `v2.2` `[P]` Behind `crew_lead_enabled`. The lead premium appears as its own
line directly under the pay figure ("+ ₹X lead premium"), never merged into one number, so the
worker can see what the extra duty is worth. Beneath it, the lead's duties in three short lines:
count the team at start, be the business's contact, tell ops if anyone is missing. A line states
that the lead cannot check anyone in, has no say over anyone's pay, and that each worker's own SOS
still works.

**Empty state matters more than it looks.** `[P]` At pilot there will frequently be no live offers.
The empty state must not read as abandonment: state plainly that offers arrive by notification,
confirm availability settings are active, and give a route to ops. Never pad with fake shifts.

### 4.3 Attendance

| ID | Screen | Purpose | States | Traces |
|---|---|---|---|---|
| S-16 | Check-in | Photograph + location capture | Too early · in window · capturing · **queued offline** · uploading · accepted · **outside geofence** · **integrity flagged** · permission denied | CHK-01/02/03/04 |
| S-17 | Check-in fallback | Business code entry, high-value shifts | Default · invalid | CHK-05 |
| S-18 | Check-out | End-of-shift capture | Available · capturing · queued · complete · `v2.2` lead: confirm team finish time | CHK-06, LEAD-04 `v2.2` |

**The queued-offline state is a success state, not an error.** `[D]` (CHK-04) Copy must say the
check-in is recorded and will send when signal returns. Neither the visual treatment nor the
wording should resemble the error states. `v2.2` Colour: amber status, never red (§9).

**The integrity-flagged state does not accuse.** `[P]` (CHK-03) The worker is told the check-in
needs review and ops has been notified — not that they were caught cheating. Ops adjudicates.
`v2.2` Copy also states that pay is not affected while the review happens (BR-23). Colour: amber,
never red.

**Outside-geofence offers a route, not a wall.** `[P]` Contact ops, since a venue's recorded
coordinates may simply be wrong.

**Lead check-out records time, not people.** `v2.2` `[P]` Behind `crew_lead_enabled`. After their
own check-out, the lead enters one finish time for the team. It is stored next to each worker's own
check-out and never replaces it; the lead cannot check out anyone else.

### 4.4 Safety

| ID | Screen | Purpose | States | Traces |
|---|---|---|---|---|
| S-19 | **SOS** | One-tap emergency | Confirm · sending · sent · failed-with-fallback-number | SAFE-01 |
| S-20 | **Trusted contact** | Nominate one number | Empty · set · editing | PROF-08, SAFE-02 |

**SOS needs one confirmation step, not zero.** `[P]` A control this prominent will be triggered
accidentally in a pocket. One large confirm, no more. On failure, show the ops number in plain
text so it can be dialled directly.

**The trusted-contact screen must explain what is sent and when.** `[P]` A worker who does not
understand that her contact receives her work location may nominate someone she'd rather not, or
skip it entirely.

### 4.5 Profile, availability, history

| ID | Screen | Purpose | States | Traces |
|---|---|---|---|---|
| S-21 | Profile home | Identity and standing | Default | PROF-01 |
| S-22 | **Availability pattern** | Recurring weekly windows | Default · none set | PROF-05 |
| S-23 | **Blackout windows** | Date ranges with no offers | Empty · one or more set · active now | PROF-06 |
| S-24 | Travel distance | Maximum willing | Default | PROF-07 |
| S-25 | Reliability standing | Score + plain-language explanation | **Inactive (pilot)** · active | PROF-09 |
| S-26 | History list | Completed and missed | Empty · populated | HIST-01/02 |
| S-27 | Shift record | One completed shift | Complete · no-show · disputed | HIST-04 |
| S-28 | Raise dispute | Contest a mark | Default · submitting · submitted | HIST-05 |
| S-29 | Language | Change anytime | Default | AUTH-03 |
| S-30 | Support | WhatsApp to ops | Default · `v2.2` money-demand report · report sent | SUP-01/02/03, SUP-04 `v2.2` |
| S-31 | Account deletion | Request removal | Explain · confirm · requested | AUTH-09 |

**S-22 and S-23 must be completable in under 30 seconds.** `[P]`

**S-25 needs an honest pilot state.** `[P]` During the pilot the score does nothing (BRD §3). State
plainly that standing builds as shifts are completed.

**S-30 surfaces the women's support route** (SUP-03) as a distinct, labelled option — not buried in
a general contact form. `v2.2` **"Someone asked me for money"** is a second distinct, labelled
option (SUP-04). It goes to the Area Coordinator, asks who and when in two fields, and confirms in
plain words that reporting will not affect the worker's offers (BR-19).

### 4.6 Crew lead `v2.2`

Behind `crew_lead_enabled`, off at pilot. Specified now so the build is ready if the pilot
supports it.

| ID | Screen | Purpose | States | Traces |
|---|---|---|---|---|
| S-32 | Lead shift view | Roll call and team status on a lead booking | Before start · roll call open · all arrived · someone missing · ops alerted · finish to confirm | LEAD-03, SAFE-07 |

**S-32 shows first names and arrival status only.** `[P]` No phone numbers, no surnames, no
photographs beyond what the team already sees on site, no history or ratings. The lead sees who has
checked in, not where anyone else is.

**"Someone's missing — tell ops" is one tap.** `[P]` It raises a routine alert to ops at the moment
the lead notices, which is the whole value of the role (BRD INST-09). A separate safety escalation
raises a priority alert (SAFE-07) and sits next to — never in place of — the global SOS.

---

## 5. Core journeys

| # | Journey | Path | Failure handling |
|---|---|---|---|
| J-1 | First-time registration | S-01 → S-10 | Any step resumable; partial profile survives app closure. `v2.2` Unrecognised referral code accepted and flagged, never blocking |
| J-2 | Offer to booking | Push → S-12 → accept → S-14 | Expiry and withdrawal both surface plainly |
| J-3 | Pre-shift confirmation | Push/SMS → S-14 → confirm | Non-response escalates to ops (CONF-04) |
| J-4 | Attendance | S-14 → S-16 → work → S-18 | Offline queue; integrity flag; geofence failure |
| J-5 | Safety escalation | Any screen → S-19 → ops alert | Fallback number shown on send failure |
| J-6 | Cancellation | S-14 → S-15 | Reason captured; ops notified in time to replace |
| J-7 | Dispute | S-27 → S-28 | Ops adjudicates in console |
| J-8 `v2.2` | Money-demand report | S-30 → report → Area Coordinator | Falls back to WhatsApp to ops if the report cannot send |
| J-9 `v2.2` | Lead roll call (flagged off) | S-14 → S-32 → missing → ops alert → S-18 lead finish time | A lead who cannot reach the app messages ops on WhatsApp, as at pilot |

---

## 6. Notification matrix `[P]`

| Trigger | Push | SMS/WhatsApp fallback | Traces |
|---|---|---|---|
| New offer | Yes | On non-engagement | NOTIF-01/02 |
| Offer expiring | Yes | No | OFFER-04 |
| Evening-before confirmation | Yes | Always | CONF-01/03 |
| Morning-of confirmation | Yes | Always | CONF-02/03 |
| Shift changed or cancelled | Yes | Yes | NOTIF-01 |
| Replacement request | Yes | Yes | NOTIF-01 |
| Verification approved/rejected | Yes | Yes | VET-04 |
| Trusted-contact notice | — | SMS to third party, server-triggered | SAFE-02 |
| `v2.2` Worker checked in → business | — | WhatsApp to business, one action by ops | OPS-15 |
| `v2.2` Close-out request → business | — | WhatsApp to business at scheduled end | OPS-16 |
| `v2.2` Crew lead named → business | — | WhatsApp to business before the shift | LEAD-05 |
| `v2.2` Lead reports missing worker → ops | Console alert | — | LEAD-03 |

Confirmation prompts always go out-of-app because a worker who has not opened the app is precisely
the one most likely to no-show. All worker content in the worker's selected language (NOTIF-03).
`v2.2` Business messages go in the language the business uses on WhatsApp; no business message ever
contains a worker's phone number or surname.

---

## 7. Operations console

The console is the product for everyone except the worker. Specified by surface rather than screen,
since the build target is function over polish.

### 7.1 Surfaces

| ID | Surface | Purpose | Traces |
|---|---|---|---|
| C-01 | Today | Every shift today with confirmation and check-in status; non-responders and unfilled shifts first | OPS-04 |
| C-02 | Shift board | Create, edit, staff shifts; grouped by date and area to make clusters visible | OPS-01 |
| C-03 | Matching | Candidate list for a shift, with availability, distance, history and flags. `v2.2` Also skill tags, recruitment source and crew-lead flag | OPS-02/03, OPS-19 `v2.2` |
| C-04 | Redeployment | Move an idle or checked-in worker from one shift to another mid-session | OPS-05 |
| C-05 | Replacement | Trigger and track a replacement to fill | OPS-06 |
| C-06 | Verification queue | Approve/reject registrations, with duplicate and device flags. `v2.2` Shows partner ID and flags unrecognised referral codes | OPS-07/08, PART-02 `v2.2` |
| C-07 | Priority alerts | SOS, missing-check-out and `v2.2` lead safety escalations, visually and audibly distinct from routine alerts | OPS-10, SAFE-01/03/07 |
| C-08 | Integrity review | Mock-location and duplicate flags for human adjudication | OPS-09, OPS-13 |
| C-09 | Businesses | Venues, contacts, vetting status, shift history | OPS-01 |
| C-10 | Repeat request log | Record when a business asks for a named worker again | OPS-11, INST-02 |
| C-11 | Fill timer | Record ops handling time per fill | OPS-12, INST-01 |
| C-12 | Disputes | Adjudicate contested no-shows and ratings. `v2.2` And money-demand reports (SUP-04) | HIST-05 |
| C-13 `v2.2` | Onboarding and exit export | Date range → file of worker onboarding, activation and exit records, including partner ID | OPS-14, OPS-18, LEG-06 |
| C-14 `v2.2` | Check-in notice | From C-01, send the business a WhatsApp line as each worker checks in (name and time) | OPS-15 |
| C-15 `v2.2` | Close-out | Record the business's confirmation of hours, open a 24-hour dispute window, log against the booking | OPS-16 |
| C-16 `v2.2` | Partners (flagged off) | Partner records, referred workers, first shifts, attendance, monthly payout export. Spreadsheet at pilot | PART-01/03/04 |
| C-17 `v2.2` | Crew lead | Set or clear the lead flag on a worker; at pilot that is all. Lead slot on a booking behind `crew_lead_enabled` | OPS-17, LEAD-01/02 |

### 7.2 Console design constraints

**C-01 is the screen ops lives in.** `[P]` It must answer one question at a glance: *which shift
today is at risk?* Ordering is by risk, not by time — unconfirmed and unfilled float to the top.

**C-07 must be impossible to miss.** `[P]` Distinct colour, distinct sound, and a persistent state
that requires acknowledgement rather than clearing on view. `v2.2` SOS red is used here and nowhere
else in the console (§9).

**C-04 exists because pooled standby needs it.** `[P]`

**C-10, C-11 and C-14 must be one action each.** `[P]` `v2.2` C-14 joins the rule. Instrumentation
and business updates that take effort during a busy shift do not get done. A single button, not a
form.

**C-13 is a file, not a report.** `v2.2` `[P]` No charts, no dashboard. The requirement is that the
records exist in a form the CA can hand to whatever portal applies (BRD Open Decision 11).

**C-16 stays a spreadsheet until the data says otherwise.** `v2.2` `[P]` It is switched on only if
the pilot shows referred workers turn up more reliably (BRD §3, INST-06).

---

## 8. Explicitly not built

From BRD §4.2: iOS, business app, in-app payments, worker–business chat, automated matching,
cascading re-offer, referrals, gamification, worker-to-worker features. Added by product decision:
no home dashboard, no leaderboard, no background location, **no self-service shift browse**, and —
pending Open Decision 4 — no in-app document capture. `v2.2` Also: no partner app, partner login or
partner dashboard; no business login (the AssuredCrew website is static and opens WhatsApp);
crew-lead and partner screens are specified but flagged off at pilot.

**The Work Passport is not in pilot scope.** `[O]` It is a strong idea, strongest for students, and
it sits on check-in data already being captured. But it serves none of the pilot's four questions,
so it belongs in the next phase unless the team decides otherwise deliberately.

---

## 9. Design system `v2.2`

**Colour System v1 (27 September 2026) governs both products.** The teal/amber system
(`#0F6E56` / `#EF9F27`) in PRD v2.0 is retired. Full tokens, dark theme and contrast checks are in
the Colour System document; this section records what the product must do with them.

### 9.1 Worker app — AssuredGig `[D]`

| Token | Light | Dark | Use |
|---|---|---|---|
| `primary` | `#1976D2` | `#8FAEFF` | Buttons, links, card band |
| `primaryPressed` | `#1565C0` | `#A9C1FF` | Hover, pressed, icons |
| `text` | `#0F2744` | `#E7ECFA` | Headings, body, pay figures |
| `textMuted` | `#4A5B75` | `#A9B3D1` | Labels, secondary copy |
| `surface` | `#FFFFFF` | `#152044` | Cards |
| `surfaceAlt` | `#EEF6FE` | `#111B3D` | Headers, empty states |
| Section tints | sky `#E6F2FD` · mint `#DDF4EA` · lilac `#ECE7FF` | see Colour System | Chips; safety section (mint); students / availability (lilac) |

**The shift card is identical in both themes.** `[D]` White body, `#1976D2` band across the top with
white text, ink text. The pay figure must be the brightest, clearest thing on the screen on any
handset and under night filters — which is why the card is white, not a warm tint. AssuredGig was
amber-forward in v2.0; amber no longer carries pay figures or primary actions.

### 9.2 Operations console — AssuredCrew `[P]`

Primary `#0E4C92`, pressed `#0A3D77`, ink `#0F2744` (also the table header fill), muted `#4A5B75`,
rows `#FFFFFF` striped with `#F4F7FB`, selected `#E7EEF8`, dividers `#E2E8F2`. **No pastel section
tints in the console** — thirty shift rows need colour that means something. Light theme only at
pilot `[O]`: the console is used on a laptop in an office during the day.

### 9.3 Shift status — shared by both `[P]`

| State | Text | Surface |
|---|---|---|
| Filled / confirmed / checked in | `#17784F` | `#DDF4EA` |
| At risk / queued offline / integrity flag | `#8A5300` | `#FFF0D6` |
| No-show / failed | `#B3161A` | `#FDE8E8` |
| Replaced | `#0E4C92` | `#E7EEF8` |
| Unconfirmed / pending | `#4A5B75` | `#EEF2F7` |

When ops and a worker discuss the same shift, a no-show is the same red on both screens. Never
redefine status colours per product.

**SOS red is reserved.** `[D]` `#C62021` (dark `#FF6B6B`) is used only for the SOS control and
safety escalations (S-19, C-07, SAFE-07). If it also marks an error or an unfilled shift, people
stop noticing it.

**Two states that are easy to get wrong.** `[D]` A queued offline check-in is **amber**, not red —
it is a success. An integrity flag is **amber**, not red — the copy does not accuse, so the colour
must not either.

### 9.4 Rules and type `[D]`

Every text and background pair at least 4.5:1, disabled text included. Pastels are surfaces, never
text. No warm pastels. No gradients. Follow the device's light/dark setting by default, with a
visible override. **Poppins 500/600 for display, Anek Latin for body, Anek Tamil for Tamil; load
only the current locale's script.**

**Nothing containing text has a fixed height** (NFR-04). Tamil strings run 30–50% longer than the
English source, and this is the single most common cause of layout breakage in a product like this.

---

## 10. Open decisions — product-surface impact

| # (BRD) | Decision | Screens affected | Default while unresolved |
|---|---|---|---|
| 4 | Documents in-app or offline | S-09, C-06 | Build offline; no capture screens |
| 5 | Geofence, windows, grace periods | S-16, S-18, C-07 | Config-served; no hardcoded values |
| 6 | Late-hour threshold | S-12, C-03 | Config-served |
| 7 | Ratings individual or aggregate | S-25, S-27 | Aggregate — less discouraging at pilot scale |
| 1, 2 | Labour-law opinions | C-03 matching rules | Ops guideline, not a system block |
| 3 `v2.2` | Payment timing — escrow earlier than Phase 2? | None at pilot; a later payment surface would touch S-14, S-18, S-26 | No payment surface. BR-01 stands |
| 9 `v2.2` | Wage bands and pay floor | C-02 (refuse below floor), S-12 | Config-served per state and role; ops judgement until set |
| 11 `v2.1` `v2.2` | Aggregator status and reporting | C-13 | Build the export anyway |
| 14 `v2.2` | Lead segment | S-06 role order, C-02 grouping | Roles are data; order served from config. No screen change either way |
| 15 `v2.2` | Partner payout amounts | C-16 | Flag off; spreadsheet |
| 16 `v2.2` | Crew-lead premium and team-size threshold | S-12 lead variant, S-32, C-17 | Flag off; premium stated in WhatsApp offer |
| 17 `v2.2` | Legal status of partners and leads | C-16, C-17, S-32 | Both flags stay off until answered |

Feature flags served from config — `reliability_visible`, `rating_display_mode`, `docs_in_app`,
`v2.2` `crew_lead_enabled` (off), `partner_console_enabled` (off) — keep these forks from stalling
the build. **`browse_enabled` is removed**, not defaulted off.

**Traceability.** `v2.1` The DPDP enforcement timeline (BRD LEG-04), aggregator registration
(LEG-06) and CERT-In incident reporting (LEG-07) are legal constraints without direct screen impact,
apart from C-13. Values live in the BRD and are not restated here.

---

## 11. Acceptance criteria

Inherited from BRD §14, with the product-surface additions:

- SOS is reachable in one tap from every screen, and shows a dialable number on failure.
- The offline check-in state is visually and verbally a success, not an error.
- The under-18 rejection contains no affordance implying appeal.
- Availability pattern and blackout window are each settable in under 30 seconds.
- The ops Today surface answers "which shift is at risk?" without filtering or scrolling.
- Logging a repeat request and recording a fill time are each one action.
- `v2.2` An unrecognised referral code never produces an error or blocks signup.
- `v2.2` The third-party no-charge line appears on S-02 before the number field, at the same weight
  as the free-to-join promise.
- `v2.2` "Someone asked me for money" is a labelled option on S-30, not inside a general form.
- `v2.2` Sending a check-in notice to a business is one action from C-01.
- `v2.2` C-13 produces an onboarding and exit file for any date range.
- `v2.2` SOS red appears nowhere except SOS and safety escalations; queued-offline and
  integrity-flag states are amber.
- `v2.2` With `crew_lead_enabled` on: S-32 shows no phone numbers, and a lead cannot check anyone in
  or out but themselves.
