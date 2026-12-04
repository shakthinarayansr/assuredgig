---
title: Backend endpoints the Home / Jobs / Profile UI needs to show real data
status: open
date: 2026-12-04
owner: backend
tags: [api, home, jobs, contract]
links: [2026-09-08-stub-openapi-spec.md, 2026-09-09-ops-support-number.md, ../../docs/backend_api_requirements.md]
---

## What

The Home tab, the bottom navigation and Work history are built (branch `home-bottom-nav`), but only
one endpoint feeds them: `GET /v1/workers/me`. Every other part of the screen currently gets an
empty input (`HomeFeed.empty`, an empty history list), so a real user sees only the "being checked"
or "nothing booked" state.

This is the list of what is missing, in the order that unblocks the most screen. Field names are
the app's model names (`lib/domain/entities/`). The server may call them anything, as long as the
OpenAPI spec says so.

### Already served

| Endpoint | Feeds | Fields used |
|---|---|---|
| `GET /v1/workers/me` | Brand card: name, area, vetting pill. Vetting card | `name`, `homeAreaLabel`, `status` |

Two gaps in it: **`createdAt`** (the design's vetting timeline shows "Registered · Today, 9:01 AM";
the app currently leaves the time out), and confirmation that `status` takes values other than
`PENDING_VETTING` (see `2026-09-08-confirm-worker-status-vocabulary.md`).

### Reads: needed to fill the screen

| # | Endpoint (indicative) | Feeds | Fields | In TRD §9? |
|---|---|---|---|---|
| 1 | `GET /v1/shifts` (offers + bookings) | Today card, **Needs your reply** cards, **Upcoming** list, the badge on the Home tab | **Offer:** `id`, `roleLabel` (localised), `areaLabel`, `startsAt`, `endsAt`, `payPaise`, `replyBy`. **No venue or business name before acceptance (BR-03).** **Booking:** `id`, `roleLabel`, `venueName`, `areaLabel`, `startsAt`, `endsAt`, `payPaise`, `distanceKm`, `confirmed`, `confirmFrom`, `checkedInAt`. Plus `serverTime`, so countdowns don't depend on a phone clock that's set wrong | Yes, "List shifts" |
| 2 | `GET /v1/workers/me/summary` | Brand card numbers, streak card | `monthEarnedPaise`, `jobsDone`, `rating` (nullable), `onTimeStreak` | **No.** The design adds it (CLAUDE.md §7 deviation) |
| 3 | `GET /v1/workers/me/history` | Work history (Profile → Work history) | Per `ShiftRecord`: `id`, `roleLabel`, `venueName`, `startsAt`, `endsAt`, `outcome` (`COMPLETED` / `NO_SHOW`), `payPaise`, `noShowReason` | Yes, "History" |
| 4 | `GET /v1/config` | Shows or hides Help, **Call us** and rating | `opsPhone`, `opsWhatsApp`, support hours; flags `rating_display_mode`, `reliability_visible` | Yes, "Fetch config" |
| 5 | `GET /v1/jobs` (open jobs near the worker) | Jobs tab → Open | Same shape as an offer (area only, no business name) plus `distanceKm` | **No.** Self-service browse, excluded by BRD §4.2 `[D]` |
| 6 | `GET /v1/workers/me/applications` | Jobs tab → Applied; **N jobs applied** strip on Home | `jobId`, role, date, area, pay, `status` (`WAITING` / `NOT_PICKED`) | **No.** Same as #5 |

### Writes: needed before the buttons do anything

All of these go through the outbox (CLAUDE.md §2), so every one must honour an `Idempotency-Key`
and return distinct error codes rather than a generic failure.

| # | Endpoint (indicative) | Button | Distinct errors the UI needs | In TRD §9? |
|---|---|---|---|---|
| 7 | `POST /v1/offers/{id}/accept` · `…/decline` (with reason) | **Yes, I'll come** / **I can't** | seat filled, offer withdrawn, offer expired | Yes |
| 8 | `POST /v1/bookings/{id}/confirmation` | The **Confirm Mon** tag becoming **Confirmed** | already confirmed, shift cancelled | Yes |
| 9 | `POST /v1/uploads/presign` + `POST /v1/bookings/{id}/check-in` | **Check in when you arrive** | outside geofence, outside window, integrity rejected | Yes (build phase 5) |
| 10 | `POST /v1/jobs/{id}/applications` · `DELETE …` | Apply / undo on Jobs | already applied, job closed, not yet vetted | **No.** Same as #5 |

### Where the detail lives

- **For the backend team:** `docs/backend_api_requirements.md` has full request and response
  examples, field tables, enum values and error codes.
- **In the app:** wire models are in `lib/sources/api/models/`, mappers in `lib/data/mappers/`, and
  domain entities in `lib/domain/entities/`. Tests are `test/sources/api/models_test.dart` and
  `test/data/mappers_test.dart`.

## Why now

The UI is done, and each of these is the only thing between a built screen and a working one. It is
also the moment to write them into the stub OpenAPI spec
(`2026-09-08-stub-openapi-spec.md`). Doing it while the list is ten endpoints long is far cheaper
than at thirty.

## Cost of not doing it

Home ships showing only "being checked" or "nothing booked", whatever the worker's real state. A
worker with an offer gets the push notification but sees nothing about it on Home, which is the
exact "the app is fake" moment PRD §4.1 warns about.

## Options

1. **Preferred: #1, #3 and #4 first.** They are already in the TRD contract, need no scope decision,
   and cover today's shift, offers, upcoming shifts, history, and the Call us / Help buttons. #7
   and #8 follow with the outbox (build phase 2).
2. **#2 (summary) needs a product answer first.** Rating display is Open Decision 7, the score is
   inactive during the pilot (BRD §3), and earnings sit close to "no payment surface" (Open
   Decision 3). The app already hides the rating when the field is null.
3. **#5, #6 and #10 (Jobs) need the scope change recorded first.** Browse is a decided exclusion,
   and building an endpoint for it before the BRD changes would lock in an unapproved decision. Until
   then the Jobs tab shows its empty state.

## Decision

<!-- Filled in on approval or rejection, with a date and a name. Then the file
     moves: approved → ../memory/ · rejected → ../archives/ -->
