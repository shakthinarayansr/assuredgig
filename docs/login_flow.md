# Login flow — reference for porting to AssuredCrew

> **What this is.** A spec of the phone + OTP login as built in AssuredGig (the worker app).
> It's written so the same flow can be built in `../assuredcrew`, which uses **the same
> backend and the same auth endpoints**.
>
> **How to read it.** §1–§3 are the contract and the flow, and they stay the same across
> apps. §4–§8 describe how AssuredGig builds it. Copy the rules, and adapt the file layout.
> §9 covers what is *different* for AssuredCrew and must be decided before building.
> §10 lists what AssuredGig has **not** built yet. Do not copy those gaps.
>
> File paths are relative to the AssuredGig repo root. Snapshot as of 27 Sep 2026
> (commit `c2a4c10`).

---

## 1. The flow at a glance

```
 fresh install                                       returning user
      │                                                    │
      ▼                                                    │
 ┌──────────────┐  locale saved                            │
 │ S-01 Language│─────────────────┐                        │
 └──────────────┘                 ▼                        ▼
                         ┌─────────────────┐   POST /v1/auth/otp/request
                         │ S-02 Phone step │──────────────────────────────┐
                         └─────────────────┘                              │
                                  ▲   "Change my number"                  ▼
                                  │   (number kept)            ┌─────────────────┐
                                  └────────────────────────────│ S-03 Code step  │
                                                               └─────────────────┘
                                   3 wrong codes, or 429  ┌───────────┘   │
                                          ▼               │               │ POST /v1/auth/otp/verify
                                ┌──────────────────┐      │               ▼
                                │ Stuck / help view│──────┘     tokens → secure storage
                                └──────────────────┘  resend    destination → router
                                                                          │
                                         ┌────────────────┬───────────────┤
                                         ▼                ▼               ▼
                                       ready         onboarding     pendingVetting
```

- **S-01 Language** shows only until a language is picked. After that, cold start goes straight to S-02.
- **S-02 and S-03 are one route and one bloc.** The phone number from step 1 is the input to
  step 2. Splitting them means passing that number between two blocs and handling back
  navigation twice.
- **The server decides the destination.** The login screen emits it, and the router decides
  where each destination leads.

---

## 2. Backend contract (observed against the live backend, not taken from docs)

Base URL: `https://assuredgig-backend-6jox.onrender.com` (`lib/core/constants/api_endpoints.dart`).
No OpenAPI spec exists yet, so the providers are hand-written and shaped like generated ones.

### 2.1 `POST /v1/auth/otp/request` — no auth

```jsonc
// request
{ "phone": "+919003560015" }           // must be E.164
// 201
{ "expiresInSeconds": 300 }
```

The response does **not** include a code length or a resend cooldown. The client defaults to
**6 digits** and a **30 s** cooldown (`lib/data/repositories/otp_repository.dart`).

### 2.2 `POST /v1/auth/otp/verify` — no auth

```jsonc
// request
{ "phone": "+919003560015", "code": "123456", "deviceId": "<uuid v4>" }
// 200/201
{
  "accessToken": "…", "refreshToken": "…",
  "expiresIn": 900,                    // seconds — access token lives 15 min
  "issuedId": "…",                     // session id; client calls it sessionId
  "workerId": "…",
  "status": "PENDING_VETTING",
  "isNewWorker": true,
  "profileComplete": false
}
```

`deviceId` binds the session to the handset. Logging in with a different `deviceId`
**supersedes** the earlier session. A second session does not run alongside it.

### 2.3 `GET /v1/workers/me` — bearer auth

This is the first authenticated call after login. The home header uses it, and a 401 here
sends the user back to login.

### 2.4 Error envelope

```jsonc
{ "code": "VALIDATION_FAILED", "message": "…", "requestId": "…",
  "details": { "issues": ["code must be longer than or equal to 6 characters"] } }
```

`message` and `issues` are English text written for developers, and **sometimes wrong**.
Never show them to the user. `requestId` is the only field safe to log.

### 2.5 Behaviour you will hit, with evidence in `ai_tools/reasoning/`

| Behaviour | Consequence for the client |
|---|---|
| **Cold start of about 52 s** on the first call of the day (free-tier Render) | Timeouts: connect 30 s, receive 90 s, send 30 s. Show a "slow line" notice after 5 s. |
| **Wrong OTP returns 422 `INVALID_CODE`**, not 400. Its message says "expired" even for a mistyped code | Map 422 to `invalidOtp`. Wrong and expired cannot be told apart. |
| Code shorter than 6, or `deviceId` shorter than 8, returns 400 `VALIDATION_FAILED` | On verify, treat 400 as `invalidOtp` |
| **One identical 401 `UNAUTHENTICATED`** for a missing, malformed or expired token | The client can't tell "refresh" from "signed out", so it treats every 401 as `sessionExpired` |
| **No refresh endpoint exists** | With a 900 s token, the user has to log in again every 15 min. This is an open backend proposal. |
| A **9-digit** `+91` number is accepted with 201, and an SMS is attempted | Only the client's 10-digit check stops it. The server needs to fix this. |
| Only `PENDING_VETTING` has been seen as a `status` value | Every other status is a guess. Unknown values map to the *least* privileged reading. |

`AGE_INELIGIBLE`, `ACCOUNT_BLOCKED` and `ACCOUNT_DELETED` are **provisional** codes on
401/403. They are mapped but have never been observed.

---

## 3. Rules that carry over unchanged

These are decisions, each with a record in `ai_tools/memory/`. They apply to AssuredCrew
for the same reasons they apply here.

1. **Tokens stop in the data layer.** The verify use case writes tokens to secure storage
   and returns only a *destination*. No token goes in a bloc, a state object, a route
   argument or a log. An interceptor attaches the header by reading storage.
   (`2026-09-08-tokens-never-leave-the-data-layer.md`)
2. **Tokens are persisted before the destination is returned**, so navigation can never
   reach an authenticated screen before the token is on disk.
3. **`deviceId` is a generated v4 UUID** kept in secure storage. It is never IMEI,
   `ANDROID_ID` or an advertising ID. It is cached in a `Future` field so two first-launch
   callers can't create two IDs. (`2026-09-08-device-id-is-generated-not-collected.md`)
4. **State carries failure codes, never strings.** The `AuthFailure` enum lives in the
   domain, and exactly one extension maps it to `.arb` text.
   (`2026-09-08-state-carries-failure-codes-not-strings.md`)
5. **An unknown server state is never read as "cleared".** An unknown `status` means
   waiting, not ready. An unknown `missingFields` entry stays in the list.
   (`2026-09-08-unknown-server-state-is-never-eligible.md`)
6. **The server decides; the client only picks wording.** The 10-digit check, the 3-strikes
   counter and the resend cooldown only choose what to *show*. The server re-validates
   everything.
7. **Sign-out deletes the named auth keys only**, never `deleteAll()`. Other secure data
   (the device ID, and later the outbox) must survive re-auth.
8. **No PII in logs or crash reports.** No phone numbers, codes or tokens.
9. **The login bloc is the one bloc that awaits the network directly.** No session exists
   yet, so the outbox has nothing to authenticate as. Every other write goes through the
   outbox.

---

## 4. Architecture — who does what

Four layers, and imports only point downward.

| Layer | File | Responsibility |
|---|---|---|
| sources | `lib/sources/api/api_client.dart` | One shared `Dio`. `_AuthInterceptor` adds `Bearer` only when `extra['requiresAuth'] == true` (a flag, not path matching). `_ErrorMappingInterceptor` turns every `DioException` into an `ApiException`. |
| sources | `lib/sources/api/api_exception.dart` | `ApiFailureKind` (connection, timeout, validation, unauthorized, notFound, rejected, rateLimited, server, unexpected) plus `code`, `requestId` and `retryAfter` (parsed from the `Retry-After` header, seconds form only) |
| sources | `lib/sources/api/auth_api_provider.dart` | `requestOtp(phone)` and `verifyOtp(phone, code, deviceId)`: DTOs in and out, no logic. It stands in for a generated client. |
| sources | `lib/sources/secure/token_store.dart` | The **only** reader and writer of tokens. Five keys: `auth.access_token`, `auth.refresh_token`, `auth.access_expires_at` (absolute UTC ISO-8601), `auth.session_id`, `auth.worker_id`. An expiry it can't read counts as already expired. |
| sources | `lib/sources/device/device_id_provider.dart` | Key `device.id`, UUID v4, created on first use |
| data | `lib/data/repositories/otp_repository.dart` | `RequestOtpFromApi`: national number to E.164 (`+91`), transport failure to `AuthFailure`, returns `OtpChallenge` |
| data | `lib/data/repositories/verify_otp_repository.dart` | `VerifyOtpFromApi`: calls verify with the device ID, **saves the session**, maps the response to `AuthenticatedDestination` |
| data | `lib/data/mappers/worker_mappers.dart` | Wire `status` to `WorkerStatus`. Login and profile share it, so the two can't disagree. |
| domain | `lib/domain/usecases/request_otp.dart` | `abstract interface class RequestOtp` plus `OtpChallenge {codeLength, resendAfter, expiresIn}` |
| domain | `lib/domain/usecases/verify_otp.dart` | `abstract interface class VerifyOtp` plus `enum AuthenticatedDestination {ready, onboarding, pendingVetting}` |
| domain | `lib/domain/entities/auth_failure.dart` | `enum AuthFailure` plus `AuthException(failure, retryAfter)` |
| presentation | `lib/presentation/login/bloc/*` | `LoginBloc`, freezed events and a flat state (§5) |
| presentation | `lib/presentation/login/failure_copy.dart` | `AuthFailure` to `.arb` string. The only place this happens. |
| presentation | `lib/presentation/login/login_screen.dart` | `BlocConsumer`. Chooses phone step, code step or stuck view. Calls `onAuthenticated(destination)` exactly once. |
| presentation | `lib/presentation/login/language_screen.dart` | S-01 |
| presentation | `lib/presentation/login/widgets/*` | `PhoneStep`, `OtpStep`, `OtpStuckView`, `NumberPad`, `PillButton`, `StepHeader`, `NoticeBanner` |
| app | `lib/app/router.dart` | Initial route: `/language` if no language is chosen, otherwise `/login`. Maps destination to route. |
| app | `lib/app/di.dart` | `get_it` + `injectable`. Pre-resolves locale and theme before `runApp`. `Dio` and `FlutterSecureStorage` are singletons. |

**The point of this split:** `LoginBloc` depends only on the two abstract use cases. When the
OpenAPI spec arrives and the client is generated, only the repositories change. Tests
swap in fakes at the same seam.

---

## 5. State machine

### 5.1 State (`LoginState`, one flat freezed class)

| Field | Type | Notes |
|---|---|---|
| `step` | `phone \| code` | Which screen |
| `status` | `editing \| submitting \| authenticated` | Separate from step |
| `phone` | `String` | National digits only, e.g. `9003560015` |
| `code` | `String` | Digits only |
| `failure` | `AuthFailure?` | A code, never text |
| `codeLength` | `int` = 6 | From `OtpChallenge`. The number of OTP boxes follows it. |
| `phoneLength` | `int` = 10 | India pilot. Moves to server config later. |
| `resendAvailableAt` | `DateTime?` | An **absolute instant**. The widget only repaints each second, and the bloc has no Timer. |
| `destination` | `AuthenticatedDestination?` | Set only when authenticated |
| `wrongCodeAttempts` | `int` | Drives the stuck view |

Derived getters: `isBusy`, `isPhoneValid` (length only), `isCodeComplete`, `canRequestOtp`,
`canSubmitCode`, `canResendAt(now)` (takes `now` as a parameter so tests can control the clock), `isTerminal`
(`failure == underAge`), and `needsHelp` (code step, and either 3 or more wrong codes or
`tooManyAttempts`). `maxCodeAttempts = 3`.

### 5.2 Events and transitions

| Event | Guard | Effect |
|---|---|---|
| `phoneChanged(raw)` | not busy | Removes non-digits. **If `raw` starts with `+` and is too long, trims from the left** (a pasted `+91 98765-43210` becomes `9876543210`). Otherwise trims from the right. Clears `failure`. |
| `otpRequested` | `canRequestOtp` | Goes to `submitting` and calls `RequestOtp`. On success: `step=code`, `code=''`, `codeLength` from the challenge, `resendAvailableAt=now+resendAfter`, `wrongCodeAttempts=0`. On failure: back to `editing` with `failure` set, and `retryAfter` applied to `resendAvailableAt`. |
| `codeChanged(raw)` | not busy | Keeps digits only, capped at `codeLength`. Clears `failure`. |
| `codeSubmitted` | `canSubmitCode` | Goes to `submitting` and calls `VerifyOtp`. On success: `authenticated` and `destination`. On `invalidOtp`/`otpExpired`: clears the code and increments `wrongCodeAttempts`. On other failures, the code is **kept**, because a rate limit is not a typo. |
| `resendRequested` | `canResendAt(now)` | Same code path as `otpRequested`. One code path means the cooldown and the step change can't diverge. |
| `phoneEditRequested` | not busy | `step=phone`, **keeps the number**, clears the code, failure, cooldown and attempt count |
| `failureDismissed` | not terminal | Clears `failure`. `underAge` cannot be dismissed. |

An unexpected non-`AuthException` in either call sets `failure: unknown` and does not crash.

### 5.3 Destination mapping (`verify_otp_repository.dart`)

```
profileComplete == false             → onboarding
status PENDING_VETTING / PENDING     → pendingVetting
status ACTIVE / VERIFIED             → ready
status SUSPENDED/BLOCKED/REJECTED/DELETED → pendingVetting   (inactive)
anything else                        → pendingVetting   (unknown — never "ready")
```

In AssuredGig all three destinations currently lead to `/shifts`, because the onboarding and
vetting screens don't exist yet. The mapping is correct, but two of the three target screens
are missing.

---

## 6. Error mapping

| Transport (`ApiFailureKind`) | on `otp/request` | on `otp/verify` | on `workers/me` |
|---|---|---|---|
| connection / timeout | `network` | `network` | `network` |
| validation (400) | `invalidPhone` | `invalidOtp` | `unknown` |
| rejected (422) | `unknown` (not observed) | `invalidOtp` | `unknown` |
| rateLimited (429) | `tooManyAttempts` | `tooManyAttempts` | `tooManyAttempts` |
| unauthorized + `AGE_INELIGIBLE` | `underAge` | `underAge` | — |
| unauthorized + `ACCOUNT_BLOCKED`/`ACCOUNT_DELETED` | `accountUnavailable` | `accountUnavailable` | `accountUnavailable` |
| unauthorized, other code | `unknown` | `unknown` | **`sessionExpired`** |
| server / notFound / unexpected | `unknown` | `unknown` | `unknown` |

If a mapping is unknown, use `unknown`, not a confident guess. A wrong guess gives the user
a confident and wrong instruction.

**`underAge` is terminal** (AUTH-07). There is no retry, no appeal and no "contact support",
and the copy must not suggest otherwise.

---

## 7. UI behaviour that matters

- **No `TextField` and no system keyboard.** A custom `NumberPad` (58 dp keys) writes into
  bloc state, and the field is a drawing of that state with a caret drawn in. This avoids the
  IME, autocorrect and paste surprises on cheap phones.
- **`+91` is displayed, not typed**, so it can't be half-entered. The data layer adds it back
  as E.164.
- The phone number is shown grouped **5 + 5** (`90035 60015`), the way it's read aloud.
- **Number of OTP boxes = `state.codeLength`**, and the subtitle reads the same number. The
  design canvas shows 4, but the server requires 6. Render what the server sends.
- **The disabled button explains itself.** Its label changes: "Type your number", then
  "5 of 10 digits", then "Send me the code". Disabled is a change of fill, not of opacity,
  so it stays readable in sunlight.
- **Back is hidden while a request is in flight.** Abandoning a verify halfway is how a
  session ends up bound to the wrong device.
- **Slow-line notice** after 5 s busy (`_SlowLineNotice` in `login_screen.dart`). It is an
  amber banner, not red, because it describes a state, not an error. **Use a cancellable
  `Timer` held in a field, not `Future.delayed`.** The delayed future outlives the widget and
  fails widget tests (`reasoning/2026-09-09-future-delayed-outlives-the-widget.md`).
- **Resend countdown:** `OtpStep` runs a 1 s `Timer.periodic` that only calls `setState`.
  It computes time remaining from `resendAvailableAt`.
- **Stuck view** after 3 wrong codes or a 429 offers "Send a new code" and "Change my number".
  The designed **"Call our team"** button is deliberately missing because no ops number exists
  yet (`proposals/2026-09-09-ops-support-number.md`).
- **Step header** shows "Step 1 / 6" and "Step 2 / 6". The bar covers the whole of worker
  onboarding. Adjust it for AssuredCrew's onboarding (§9).
- **The language screen** is always dark, whatever the theme. Each language is written in its
  own script (தமிழ் / English), whatever the current locale.
- **Nothing containing text has a fixed height.** Use `minHeight`, never `height`, because Tamil
  runs 30–50 % longer. No `maxLines: 1` on actions. Touch targets are at least 48 dp.

### 7.1 Localisation keys (`lib/l10n/app_en.arb`, `app_ta.arb`)

Copy both files' entries for these keys. `test/l10n_parity_test.dart` keeps en and ta in sync.

```
languageEnglish languageTamil chooseLanguage languageChangeableLater
stepOf commonBack noticeSlowLine keypadDelete
phoneTitle phoneSubtitle{count} phoneHintEmpty{count} phoneHintProgress{typed,total}
phoneCtaEmpty phoneCtaReady
otpTitle otpSentTo{phone} otpResendIn{seconds} otpResendNow otpResendAction
otpCtaIncomplete{count} otpCtaReady otpCtaWaiting otpChecking otpChangeNumber
otpStuckTitle otpStuckBody otpStuckFooter
errorNetwork errorInvalidPhone errorInvalidOtp errorOtpExpired errorTooManyAttempts
errorUnderAge{brand} errorAccountUnavailable errorSessionExpired errorUnknown
```

`otpStuckBody` currently says "Call us…" although there is no call button. Reword it for
AssuredCrew until the ops number exists.

---

## 8. Tests to port

`test/presentation/login/login_flow_test.dart` drives the real bloc with fake `RequestOtp`
and `VerifyOtp`:

1. phone → OTP → authenticated, driven entirely by the number pad
2. three wrong codes reach the help screen
3. renders in Tamil without overflow
4. every tap target is at least 48 dp
5. follows dark mode (dark background, palette primary on the CTA)

Also worth adding in AssuredCrew, since AssuredGig doesn't have these yet: a pasted
`+91 98765-43210` gives `9876543210`; `underAge` can't be dismissed; tokens are on disk
before `authenticated` is emitted; the device ID is stable across calls and across
concurrent first calls.

---

## 9. What is different for AssuredCrew — decide before building

### 9.1 Who is logging in? ⚠ this blocks the port

The verify response is **worker-shaped**: `workerId`, `isNewWorker`, a vetting `status`. The
first authenticated call is `GET /v1/workers/me`. AssuredCrew's stack doc describes
**RBAC roles `partner` / `company` / `admin`** and flavours for each.

Before writing code, probe the backend (the `endpoint-probe` skill does this) with a phone
number that belongs to a **Company** user:

- Does `otp/verify` return a role, or a `companyId`, or does it always create a worker?
- Is there a `/v1/companies/me` (or similar) endpoint for the post-login read?
- What `status` values does a Company account have?

If the backend has no company identity yet, AssuredCrew login would create **worker**
accounts for business owners. That's a backend change, not something the client should
work around.

### 9.2 Admin does not use this flow

`assuredcrew_mvp_tech_stack.md` says admin uses **email + password + 2FA**. OTP login is for
the `partner` and `company` flavours only.

### 9.3 What to reuse as-is and what to change

| Reuse unchanged | Adapt |
|---|---|
| `api_client.dart` (both interceptors, timeouts) | `AuthenticatedDestination` values and the destination mapping, per role |
| `api_exception.dart` | `StoredSession.workerId` → a role-neutral `subjectId` + `role` |
| `token_store.dart` (key names can stay) | `VerifyOtpResponse` fields, once §9.1 is answered |
| `device_id_provider.dart` | Step-header total (6 is worker onboarding) |
| `auth_failure.dart`, `failure_copy.dart` | `Brand.name` → `AssuredCrew` |
| `LoginBloc` / events / state, as they are | Profile read endpoint and mapper |
| All login widgets | File layout: AssuredCrew uses `lib/features/<feature>/`, so put this under `lib/features/auth/{data,domain,presentation}`, or adopt the layered layout. Pick one and apply it everywhere. |

### 9.4 Dependencies AssuredCrew doesn't have yet

AssuredCrew has `flutter_bloc`, `go_router`, `intl` and Firebase. For this flow it also needs:

```yaml
dependencies:
  dio: ^5.11.0
  flutter_secure_storage: 10.3.1   # pinned: 11.x needs compileSdk 37, which Gradle can't find yet
  uuid: ^4.6.0
  get_it: ^9.2.1
  injectable: ^3.0.0
  freezed_annotation: ^3.1.0
  shared_preferences: ^2.5.5       # locale choice (not sensitive, so not secure storage)
dev_dependencies:
  build_runner: ^2.15.1
  freezed: ^4.0.0-dev.3            # prerelease on purpose — see AssuredGig CLAUDE.md §5
  injectable_generator: ^3.1.1
```

Generated files aren't committed. On a fresh checkout, 57 "missing `copyWith`" errors
mean `dart run build_runner build` hasn't been run
(`reasoning/2026-09-09-missing-codegen-reads-as-57-errors.md`).

`equatable` is already in AssuredCrew. Choose between it and freezed for bloc state. Don't
use both.

---

## 10. Not built in AssuredGig yet — build these in both apps, don't copy their absence

| Gap | Where | What to build |
|---|---|---|
| **The phone number is printed to the console** | `lib/sources/api/auth_api_provider.dart:100`, `print("requestOtp: $phone")` | Delete it. It breaks the no-PII rule. |
| **No session restore on cold start** | `router.dart` always starts at `/language` or `/login` | Read `TokenStore` in `main` before `runApp`. If a session exists, start at home and let the first 401 send the user back to login. |
| **No sign-out** | `TokenStore.clear()` has no caller | A sign-out action that calls `clear()`. Keys only, never `deleteAll()`. |
| **Session expiry doesn't clear tokens** | `HomeShell.onSessionExpired` only navigates | Call `TokenStore.clear()` before routing to login |
| **No silent refresh** | `_AuthInterceptor` has a marked spot | Waiting on the backend (`proposals/2026-09-08-token-refresh-endpoint.md`). When it lands, add single-flight refresh on 401. |
| **`+91` is hardcoded in three places** | `otp_repository.dart`, `verify_otp_repository.dart`, `phone_step.dart` / `otp_step.dart` | Keep it in one constant now. Move it to served config when a second country exists. |
| **`_toE164` is duplicated** | both repositories | Share one helper |
| **Onboarding and vetting screens** | all destinations → `/shifts` | Per-app screens |
| **No "Call our team" button** | `otp_stuck_view.dart` | Waiting on an ops number from config |

## 11. Open backend items affecting both apps

All in `ai_tools/proposals/`, owned by the backend:

- `2026-09-08-token-refresh-endpoint.md`: **blocker**, forces a re-login every 15 min
- `2026-09-08-distinguish-expired-from-wrong-otp.md`
- `2026-09-08-server-side-phone-length.md`
- `2026-09-09-canvas-says-four-digit-otp-server-wants-six.md`: also asks for `codeLength`
  in the `otp/request` response
- `2026-09-08-confirm-worker-status-vocabulary.md`: for AssuredCrew, add the company status
  vocabulary to it
- `2026-09-09-ops-support-number.md`
