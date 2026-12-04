# AssuredGig worker app — API requirements for the Home, Jobs and Profile screens

> **For:** the backend team.
> **From:** the AssuredGig (worker app, Android) team. **Date:** 4 December 2026.
> **Status:** proposal. Field names, paths and codes below are what the app is built against
> today. Change anything you need to, but tell us, and put the final shape in the OpenAPI spec:
> the app's client is meant to be generated from it.

---

## 1. Summary

The worker app's Home screen, bottom navigation and Work history are built. Today only one
endpoint feeds them, `GET /v1/workers/me`, so every worker sees an empty Home whatever their real
state. This document lists what the app needs, in priority order.

| Priority | Endpoint | What it unblocks | Already in TRD §9? |
|---|---|---|---|
| **P1** | `GET /v1/shifts` | Today's shift, offers waiting for a reply, upcoming shifts, the Home tab badge | Yes ("List shifts") |
| **P1** | `GET /v1/workers/me/history` | Work history | Yes ("History") |
| **P1** | `GET /v1/config` | Call us, Help, WhatsApp, feature flags, attendance thresholds | Yes ("Fetch config") |
| **P1** | `GET /v1/workers/me`: add `createdAt` | "Registered on…" in the vetting card | Small addition |
| **P2** | `POST /v1/offers/{id}/accept` · `…/decline` | "Yes, I'll come" / "I can't" | Yes |
| **P2** | `POST /v1/bookings/{id}/confirmation` | Evening and morning attendance confirmation | Yes |
| **P3** | `POST /v1/uploads/presign` · `POST /v1/bookings/{id}/attendance` | Check-in and check-out | Yes |
| **Hold** | `GET /v1/workers/me/summary` | Earnings, jobs done, rating, streak on Home | **No.** Needs a product answer, §6 |
| **Hold** | `GET /v1/jobs` · `GET /v1/workers/me/applications` · `POST/DELETE /v1/jobs/{id}/applications` | Jobs tab | **No.** Needs a scope change, §6 |

**Please build P1 first.** It needs no product decision and turns Home from a placeholder into the
real screen. Please don't start the "Hold" rows until product records the decisions in §6.

---

## 2. Rules that apply to every endpoint

These come from the BRD/TRD. The app depends on every one of them.

### 2.1 Format

| Rule | Detail |
|---|---|
| Base path | `/v1`, as today |
| Auth | `Authorization: Bearer <access token>`, as for `/v1/workers/me` |
| Field names | `camelCase`, matching `/v1/workers/me`. Exception: feature-flag keys keep their `snake_case` names from the PRD (§3.3) |
| Timestamps | ISO-8601 **with an offset**, e.g. `2026-11-19T05:30:00+05:30`. Never a bare local time |
| Money | **Integer paise**: `75000` is ₹750. Never a float, never rupees |
| Distances | Kilometres as a number (`5.2`); metres for thresholds (`geofenceRadiusM`) |
| IDs | Strings |
| Enum values | `UPPER_SNAKE_CASE` strings |
| Display labels | Sent **already in the worker's language** (`languagePref` on the profile: `en` or `ta`). Roles, areas, requirements and no-show reasons are data, so the app has no translation table for them |
| Lists | `{ "items": [ … ], "nextCursor": "…" }` for paged lists; `nextCursor` is `null` on the last page |
| Unknown fields | The app ignores fields it doesn't know, so adding fields never breaks it |
| Unknown enum values | The app treats an unknown value as the cautious case (e.g. an unknown booking phase never opens check-in). Add new values freely, but tell us |

### 2.2 Errors

Keep the envelope the auth endpoints already use:

```json
{ "code": "SEAT_FILLED", "message": "…", "requestId": "req_…", "details": { "issues": [] } }
```

- The app reads **`code`** (machine-readable) and **`requestId`** (for support). It never shows
  `message` to a worker; the screen picks its own words in English or Tamil from `code`.
- Use the specific codes in §4 rather than a generic 400/422. Each one shows the worker a different
  next step.
- Status codes as today: 400 `VALIDATION_FAILED`, 401 `UNAUTHENTICATED`, 422 for refused on the
  merits, 429 with `Retry-After`.

### 2.3 Writes are idempotent

The app queues every write on the phone and sends it when there's signal. Workers are often offline
at venues, so a write can be sent more than once.

- Every `POST`/`DELETE` below carries an **`Idempotency-Key`** header (a UUID). The app generates it
  once and never changes it on retry.
- A repeat with the same key must **return the original result** (same status, same body) and do
  nothing a second time.
- Bodies may arrive **hours late**. Accept a check-in whose capture time is in the past; that is
  normal, not suspicious on its own (see §3.7).

### 2.4 Rules that shape the data

- **Never send a business name, venue name or street address for an offer or an open job** (BR-03,
  OFFER-09). Area only. The app's offer model has no field for one, so if you send it, it is
  dropped. Venue details belong in bookings only, after acceptance.
- **The server decides; the app only displays.** Eligibility, geofence pass/fail, no-show,
  earnings totals and ratings are computed server-side. The app never adds up pay or scores anyone.
- **Configuration, not constants.** Radii, windows, grace periods and phone numbers come from
  `GET /v1/config`. If a value is missing, the app hides the control rather than guessing.

---

## 3. Endpoints

### 3.1 `GET /v1/shifts` — offers and bookings · **P1**

One read for everything on Home: offers waiting for a reply, and booked shifts (today's and
upcoming). Please return bookings from today onward; past shifts belong in History.

**Response 200**

```json
{
  "serverTime": "2026-11-18T10:48:00+05:30",
  "offers": [
    {
      "id": "off_8f2c",
      "roleCode": "EVENT_SERVICE",
      "roleLabel": "Event and wedding service",
      "areaLabel": "Anna Nagar",
      "startsAt": "2026-11-19T05:30:00+05:30",
      "endsAt": "2026-11-19T13:30:00+05:30",
      "payPaise": 75000,
      "replyBy": "2026-11-18T20:00:00+05:30",
      "headcountBooked": 5,
      "shiftLength": "FULL_DAY",
      "verifiedVenue": true,
      "womenFlag": null,
      "requirements": ["Black trousers", "White shirt"],
      "transportTerms": null
    }
  ],
  "bookings": [
    {
      "id": "bkg_41aa",
      "roleCode": "KITCHEN_HELPER",
      "roleLabel": "Kitchen helper",
      "areaLabel": "Kottar",
      "venueName": "Hotel Saravana",
      "venueLat": 8.1781,
      "venueLng": 77.4345,
      "distanceKm": 5.2,
      "startsAt": "2026-11-18T11:00:00+05:30",
      "endsAt": "2026-11-18T19:00:00+05:30",
      "payPaise": 65000,
      "phase": "CHECK_IN_OPEN",
      "confirmation": "CONFIRMED",
      "confirmFrom": "2026-11-17T18:00:00+05:30",
      "checkedInAt": null,
      "checkedOutAt": null
    }
  ]
}
```

**Top level**

| Field | Type | Req. | Notes |
|---|---|---|---|
| `serverTime` | timestamp | yes | The server's clock. Countdowns ("Reply by", "Starts in 12 min") use this, not the phone's clock, which a worker can change |
| `offers` | Offer[] | yes | Soonest `replyBy` first. Empty array if none |
| `bookings` | Booking[] | yes | Soonest `startsAt` first. Empty array if none |

**Offer**: before acceptance, so **area only**.

| Field | Type | Req. | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `roleCode` | string | yes | Stable key, e.g. `KITCHEN_HELPER` |
| `roleLabel` | string | yes | In the worker's language |
| `areaLabel` | string | yes | Locality only, never an address (OFFER-09) |
| `startsAt` / `endsAt` | timestamp | yes | End time is shown prominently (OFFER-08) |
| `payPaise` | integer | yes | Pay for the shift |
| `replyBy` | timestamp | yes | Offer expiry (OFFER-04) |
| `headcountBooked` | integer | no | Others already booked: "You + 5 others" (OFFER-07). Omit if unknown; don't send 0 for unknown |
| `shiftLength` | enum | no | `SHORT` (3–4 h) · `FULL_DAY` (OFFER-06) |
| `verifiedVenue` | boolean | no | Venue vetting status (SAFE-05). Default `false` |
| `womenFlag` | enum | no | `WOMEN_ONLY` · `WOMEN_PREFERRED` · `null`. **Only as set by the business, never inferred** (SAFE-04, BR-14) |
| `requirements` | string[] | no | What to bring or wear, in the worker's language |
| `transportTerms` | string | no | For shifts past the late-hour threshold (SAFE-06), in the worker's language |

**Booking**: after acceptance, so venue details are allowed.

| Field | Type | Req. | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `roleCode` / `roleLabel` | string | yes | As for offers |
| `areaLabel` | string | yes | |
| `venueName` | string | no | Revealed by acceptance (BR-03) |
| `venueLat` / `venueLng` | number | no | Used only to show the worker "you are 300 m away". The server still decides the geofence |
| `distanceKm` | number | no | From the worker's home area |
| `startsAt` / `endsAt` | timestamp | yes | |
| `payPaise` | integer | yes | |
| `phase` | enum | yes | `UPCOMING` · `CONFIRM_DUE` · `CHECK_IN_OPEN` · `ACTIVE` · `COMPLETE` (PRD S-14) |
| `confirmation` | enum | yes | `PENDING` · `CONFIRMED` · `DECLINED` (CONF-01/02) |
| `confirmFrom` | timestamp | no | When the confirmation prompt opens (the evening before) |
| `checkedInAt` / `checkedOutAt` | timestamp | no | The server's record, once received |

---

### 3.2 `GET /v1/workers/me/history` — past shifts · **P1**

Query: `?cursor=<nextCursor>&limit=20`. Newest first.

**Response 200**

```json
{
  "items": [
    {
      "id": "bkg_3901",
      "roleLabel": "Kitchen helper",
      "venueName": "Hotel Saravana",
      "startsAt": "2026-11-17T11:00:00+05:30",
      "endsAt": "2026-11-17T19:00:00+05:30",
      "outcome": "COMPLETED",
      "payPaise": 65000,
      "noShowReason": null
    },
    {
      "id": "bkg_3712",
      "roleLabel": "Retail assistant",
      "venueName": null,
      "startsAt": "2026-11-08T10:00:00+05:30",
      "endsAt": "2026-11-08T20:00:00+05:30",
      "outcome": "NO_SHOW",
      "payPaise": null,
      "noShowReason": "No check-in recorded"
    }
  ],
  "nextCursor": "eyJiZWZvcmUiOiIyMDI2LTExLTA4In0"
}
```

| Field | Type | Req. | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `roleLabel` | string | yes | |
| `venueName` | string | no | |
| `startsAt` / `endsAt` | timestamp | yes | The app shows hours worked from these |
| `outcome` | enum | yes | `COMPLETED` · `NO_SHOW` · `DISPUTED` |
| `payPaise` | integer | no | `null` for a no-show, or while being settled |
| `noShowReason` | string | no | Required when `NO_SHOW`. Shown to the worker (HIST-04), in their language |

---

### 3.3 `GET /v1/config` — server configuration · **P1**

Versioned, cacheable, and the same for every worker in a city. Each field is optional; a missing
value hides the control that needs it.

**Response 200**

```json
{
  "version": 7,
  "support": {
    "opsPhone": "+914652000000",
    "opsWhatsApp": "+914652000000",
    "womenSupportPhone": "+914652000001",
    "hoursLabel": "8 AM to 8 PM, every day"
  },
  "flags": {
    "reliability_visible": false,
    "rating_display_mode": "AGGREGATE",
    "docs_in_app": false,
    "crew_lead_enabled": false
  },
  "attendance": {
    "geofenceRadiusM": 150,
    "accuracyThresholdM": 50,
    "checkInOpensMinutesBefore": 30,
    "noShowGraceMinutes": 15,
    "checkOutGraceMinutes": 30
  }
}
```

| Field | Type | Notes |
|---|---|---|
| `version` | integer | Increase on every change |
| `support.opsPhone` | E.164 | **Also the number shown when SOS fails to send** (SAFE-01). Without it, Home's "Call us" stays hidden |
| `support.opsWhatsApp` | E.164 | In-app WhatsApp to ops (SUP-01) |
| `support.womenSupportPhone` | E.164 | Route staffed by a woman team member (SUP-03) |
| `support.hoursLabel` | string | In the worker's language |
| `flags.reliability_visible` | boolean | Default `false` at pilot (BRD §3) |
| `flags.rating_display_mode` | enum | `AGGREGATE` · `INDIVIDUAL` · `HIDDEN`. Default `AGGREGATE` (Open Decision 7) |
| `flags.docs_in_app` | boolean | Default `false` (Open Decision 4) |
| `flags.crew_lead_enabled` | boolean | Default `false` at pilot |
| `attendance.*` | integer | Pilot leans: 150 m / 50 m / 30 min / 15 min. The app uses these **only to choose a message**; the server re-checks every check-in |

There's no `browse_enabled` flag. PRD v2 removed it.

---

### 3.4 `GET /v1/workers/me` — add `createdAt` · **P1**

Add one field to the existing response:

| Field | Type | Notes |
|---|---|---|
| `createdAt` | timestamp | When the account was created. Shown as "Registered · Today, 9:01 AM" while the worker waits for vetting |

Please also confirm the full list of `status` values. The app has only ever seen
`PENDING_VETTING`. It is ready for `ACTIVE`, `SUSPENDED`, `BLOCKED`, `REJECTED` and `DELETED`, and
treats anything else as *not eligible*.

---

### 3.5 Offer replies · **P2**

`POST /v1/offers/{offerId}/accept`

- Headers: `Idempotency-Key`. No body.
- **200** → the new **Booking** (§3.1 shape), including `venueName`.
- Errors: `SEAT_FILLED`, `OFFER_WITHDRAWN`, `OFFER_EXPIRED`, `NOT_VETTED`.

`POST /v1/offers/{offerId}/decline`

- Headers: `Idempotency-Key`.
- Body (optional): `{ "reasonCode": "TOO_FAR" }`. `reasonCode` comes from a fixed list (OFFER-05),
  which we'd like served in config. Declining with no reason must work.
- **204**.
- Errors: `OFFER_WITHDRAWN`, `OFFER_EXPIRED`.

Ops must be notified of a decline immediately, so they can replace the worker early (CONF-04 spirit).

---

### 3.6 Attendance confirmation · **P2**

`POST /v1/bookings/{bookingId}/confirmation`

```json
{ "prompt": "EVENING", "answer": "YES" }
```

| Field | Values | Notes |
|---|---|---|
| `prompt` | `EVENING` · `MORNING` | CONF-01 / CONF-02 |
| `answer` | `YES` · `NO` | `NO` must reach ops **immediately** (CONF-04). It is not a cancellation |

- **200** → the updated Booking.
- Errors: `ALREADY_CONFIRMED` (the app treats this as success), `SHIFT_CANCELLED`.

---

### 3.7 Check-in and check-out · **P3**

The photo never goes through the API. The sequence (TRD §7.6):

1. `POST /v1/uploads/presign` → a URL for one object.
2. The app `PUT`s the JPEG (≤ 200 KB) straight to storage.
3. `POST /v1/bookings/{bookingId}/attendance` with the object key and the evidence.

Steps 1–3 can run hours after the capture, when the phone gets signal.

**`POST /v1/uploads/presign`**

```json
{ "purpose": "CHECK_IN_PHOTO", "bookingId": "bkg_41aa", "byteLength": 148213, "contentType": "image/jpeg" }
```

→ **200**

```json
{
  "uploadUrl": "https://…r2.cloudflarestorage.com/…",
  "objectKey": "attendance/bkg_41aa/9b1e….jpg",
  "expiresAt": "2026-11-18T05:31:00Z",
  "headers": { "Content-Type": "image/jpeg" }
}
```

`purpose` is `CHECK_IN_PHOTO` or `CHECK_OUT_PHOTO`.

**`POST /v1/bookings/{bookingId}/attendance`** (with `Idempotency-Key`)

```json
{
  "kind": "CHECK_IN",
  "photoObjectKey": "attendance/bkg_41aa/9b1e….jpg",
  "location": {
    "lat": 8.17812, "lng": 77.43441, "accuracyM": 12.0,
    "provider": "fused", "fixAt": "2026-11-18T05:21:00.000Z"
  },
  "timing": { "deviceWallClock": "2026-11-18T05:21:03.000Z", "elapsedSinceBootMs": 987654 },
  "integrity": {
    "isMockReading": false, "mockAppSelected": false,
    "developerOptionsOn": true, "fusedVsGpsDeltaM": 8.5
  },
  "businessCode": null,
  "blockedOnDevice": false
}
```

| Field | Notes |
|---|---|
| `kind` | `CHECK_IN` · `CHECK_OUT` |
| `photoObjectKey` | From presign. Absent only when the phone blocked the attempt before taking a photo |
| `location` | The reading as taken. The server re-applies the accuracy gate and decides the geofence |
| `timing.deviceWallClock` | **Untrusted.** Sent so you can measure skew |
| `timing.elapsedSinceBootMs` | Monotonic. Together with your receipt time it gives the true capture instant (TRD §7.4) |
| `integrity.*` | Evaluated **server-side**. A missing secondary signal means "couldn't read it", not "clean" |
| `businessCode` | Only on high-value shifts (CHK-05) |
| `blockedOnDevice` | `true` when the phone refused the check-in because of a mock-location reading **and still reported it**, so ops sees the attempt (TRD §7.2) |

→ **200**

```json
{ "verdict": "UNDER_REVIEW", "reasonCode": "MOCK_LOCATION", "booking": { "…": "Booking, §3.1" } }
```

| `verdict` | Meaning |
|---|---|
| `ACCEPTED` | Recorded |
| `UNDER_REVIEW` | Recorded and flagged for ops. **Not a rejection:** pay is not affected while ops reviews (BR-23) |
| `REJECTED` | Not recorded. `reasonCode` says why (`OUTSIDE_GEOFENCE`, `OUTSIDE_WINDOW`, `INTEGRITY_REJECTED`) |

Never drop an attendance event because it is late, flagged or rejected. Blocked and rejected
attempts are what lets ops tell a spoofing attempt from a shop with bad GPS.

---

## 4. Error codes the app handles

| `code` | Returned by | What the worker is told |
|---|---|---|
| `SEAT_FILLED` | accept | Someone else took the last place |
| `OFFER_WITHDRAWN` | accept, decline | Ops withdrew the offer |
| `OFFER_EXPIRED` | accept, decline | The reply time passed |
| `SHIFT_CANCELLED` | confirmation, attendance | The business cancelled |
| `ALREADY_CONFIRMED` | confirmation | Treated as success |
| `OUTSIDE_GEOFENCE` | attendance | Too far from the venue, plus a route to ops, since the venue pin may be wrong |
| `OUTSIDE_WINDOW` | attendance | Too early or too late |
| `INTEGRITY_REJECTED` / `MOCK_LOCATION` | attendance | Needs review. The wording never accuses |
| `NOT_VETTED` | accept, apply | Not verified yet |
| `SESSION_SUPERSEDED` | any | Signed in on another phone (AUTH-05) |
| `ALREADY_APPLIED` · `JOB_CLOSED` | apply (Hold) | |

None of these should be retried by the app, and none is a 5xx.

---

## 5. Endpoints on hold

The app has models for these, but **please don't build them until product records the decisions
in §6.**

### 5.1 `GET /v1/workers/me/summary`

```json
{ "month": "2026-11", "monthEarnedPaise": 840000, "jobsDone": 12, "rating": 4.8, "onTimeStreak": 5 }
```

`month` is `YYYY-MM`. `rating` is **omitted** (not `0`) whenever `rating_display_mode` hides it.
All figures are server-computed.

### 5.2 Jobs tab

`GET /v1/jobs` → `{ "items": [OpenJob] }`. An OpenJob has the same fields as an Offer (§3.1),
**area only**, plus `distanceKm`, `days` (consecutive days, default 1) and `applied` (boolean).

`GET /v1/workers/me/applications` → `{ "items": [Application] }`. An Application has `id`, `jobId`,
`roleLabel`, `areaLabel`, `startsAt`, `endsAt`, `payPaise`, and `status`: `WAITING` · `PICKED` ·
`NOT_PICKED` · `WITHDRAWN`. A picked application becomes an offer in `GET /v1/shifts`.

`POST /v1/jobs/{jobId}/applications` → 201 Application. `DELETE` the same path → 204 (undo).
Both carry `Idempotency-Key`.

---

## 6. Decisions needed before the "Hold" endpoints

| Question | Why it blocks | Owner |
|---|---|---|
| Is a self-service **Jobs** tab in pilot scope? | BRD v2.2 §4.2 and PRD §8 exclude browse as **decided**. The new Home design adds it; that needs a recorded scope change first | Product |
| Should Home show **earnings and a rating**? | PRD §3 decides "no home dashboard"; the rating display is Open Decision 7, and the score is inactive in the pilot | Product |

## 7. Open questions for the backend team

1. **Language of labels:** use the profile's `languagePref`, or the `Accept-Language` header?
   (The app can send both.)
2. **Decline reasons and roles:** can the fixed decline-reason list (OFFER-05) and the role list
   live in `GET /v1/config`, so adding one needs no app release?
3. **Token refresh:** there's still no refresh endpoint. Long offline periods plus queued writes
   make this pressing (the outbox must survive re-login).
4. **Push payloads:** please include the `offerId`/`bookingId` so a notification can open the
   right card.
5. **Paging size limits** for history: is `limit` capped?

---

*Contact: the AssuredGig app team. App-side models matching this document live in
`lib/sources/api/models/` of the AssuredGig repo, if you want to check a field against the code.*
