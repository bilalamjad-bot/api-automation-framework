# API Automation Framework — Project Context for Claude Code

## Who's working on this
The person is a QA engineer with basic JS/Python scripting experience — not a
professional developer. This is their organization's first-ever API test
automation initiative. Explain non-obvious decisions briefly when you make
them. Don't assume deep JS/testing jargon knowledge.

## What this project is
An API test automation framework built on **Playwright (JavaScript, not
TypeScript)** with **Gherkin feature files** (via `playwright-bdd` +
`@cucumber/cucumber`) on top. It tests REST APIs only — there is no
UI/browser testing here. Tests are written in plain-English `.feature` files
so they're readable and extensible without deep JS knowledge; `playwright-bdd`
converts them into real Playwright tests before every run.

## Tech stack
- Playwright Test (`@playwright/test`) — underlying test runner, assertions, reporting
- `playwright-bdd` + `@cucumber/cucumber` — Gherkin `.feature` files compiled to Playwright tests
- `multiple-cucumber-html-reporter` — visual dashboard built from the Cucumber JSON output after every run
- Ajv (`ajv`, `ajv-formats`) — JSON schema validation of API responses
- dotenv — environment config (`.env`, based on `.env.example`)
- Plain JavaScript (CommonJS `require`/`module.exports`) — no TypeScript, no ESM
  (`multiple-cucumber-html-reporter` is itself ESM-only; it's consumed via a
  dynamic `import()` inside `scripts/generate-report.js`, which is otherwise
  a normal CommonJS file — don't convert the rest of the project to ESM to "match" it)

## Folder structure & conventions
```
features/                One file per API resource: <resource>.feature
  _template.feature        Copy-paste starting point — excluded from runs (see "features" glob in playwright.config.js)
  users.feature             Reference example — demo API, keep as a working pattern reference
  dwm.feature               Dark Web Monitoring: attribute CRUD, OTP, breach monitoring, preferences, notifications
steps/
  common.steps.js           Generic steps every feature file can use: send a request, assert status/schema/JSON-path/response-time
  auth.steps.js             Gateway OAuth + FusionAuth auth-chain setup steps (Given steps only)
  dwm.steps.js              DWM-specific response-capturing steps (save attribute id / breach document id)
utils/
  apiHelper.js              expectStatusAndJson() and assertMaxResponseTime() — used internally by steps/common.steps.js
  schemaValidator.js        validateSchema(body, schema) — wraps ajv
  authChainHelper.js        Gateway OAuth token, FusionAuth refresh/access token chain, device-token (freemium) hashing
  templateHelper.js         Resolves {{VAR}} placeholders in feature files against env vars + scenario state
fixtures/
  schemaRegistry.js         Maps schema names used in feature files (`the response should match the "X" schema`) to fixture modules
  <resource>Schema.js       One JSON schema file per API resource
scripts/
  run-tests.js              bddgen + playwright test, then ALWAYS builds the visual report (even on failure), exits with the real test status
  generate-report.js        Cucumber JSON (cucumber-report/) -> visual dashboard (cucumber-html-report/index.html), auto-opens it unless CI is set
playwright.config.js        baseURL, headers, reporters (incl. cucumberReporter for the dashboard), BDD config (defineBddConfig) — ignoreHTTPSErrors: true is REQUIRED (see "Known environment quirks")
.env / .env.example         BASE_URL and per-integration secrets — never hardcode real tokens in feature/step files
```

## Conventions to follow for every new feature file
1. Copy `features/_template.feature`, rename to `features/<resource>.feature`.
2. Write scenarios by composing existing steps from `steps/common.steps.js`
   (send GET/POST/PUT/DELETE, assert status, assert schema, assert a JSON
   path, assert response time) — don't write a new step if a generic one
   already covers it.
3. Use `{{ENV_VAR}}` placeholders (same convention as the source Postman
   collections) for anything from `.env`; `{{SOME_SCENARIO_VALUE}}` for
   values a prior step captured onto scenario state (see `utils/templateHelper.js`
   for what's available: FUSION_AUTH_ACCESS_TOKEN, GATEWAY_TOKEN, FREEMIUM_TOKEN,
   ATTRIBUTE_ID, BREACH_DOCUMENT_ID, plus anything from `I generate a unique
   value for "X"`).
4. Create a matching JSON schema in `fixtures/<resource>Schema.js`, register
   it in `fixtures/schemaRegistry.js`, and reference it with
   `the response should match the "<name>" schema` on every response where
   the shape matters.
5. Cover at minimum: happy path (200/201), a not-found case (404), and any
   validation/error case the API is known to return. Ask the user for the
   error-case behavior if it's not documented — don't guess.
5a. Every `When I send a ... request` must be followed by both
   `Then the response status should be <code>` AND
   `And the response time should be under <N>ms` — status and timing are
   validated together on every call, no exceptions. Use 2000ms for the fast
   public demo API (`users.feature`) and 5000ms for the real Dialer/FusionAuth
   APIs (observed individual call latency is 1-4s over the VPN; 5000ms gives
   headroom without masking a real regression).
6. Tag smoke-critical scenarios with `@smoke` so `npm run test:smoke` picks
   them up.
7. Auth: reuse the existing `Given` steps in `steps/auth.steps.js`
   (`I have a Gateway authorization token for scope "..."`, `I have a
   FusionAuth access token for the default test user`, etc.) rather than
   writing new fetch calls — they already handle the known pitfalls (see
   below).
8. If a scenario needs a check or setup step that doesn't exist yet, add it
   to `steps/common.steps.js` (generic) or a new `steps/<resource>.steps.js`
   (resource-specific) — never inline fetch/assertion logic directly in a
   feature file.
9. Several of the real accounts this suite hits (e.g. the DWM test user) are
   **persistent, shared, real accounts**, not reset between runs. Never write
   (create/update) a fixed literal value (email, phone number, etc.) — the
   second run will collide with what the first run left behind and fail with
   a duplicate/no-op error from the API. Use `Given I generate a unique value
   for "X"` and reference it as `{{X}}` instead (see `dwm.feature`'s
   "Create an email attribute to monitor" for the pattern).

## Known environment quirks (don't "fix" these — they're intentional)
- `ignoreHTTPSErrors: true` in `playwright.config.js` is required because the
  company network does SSL inspection (re-signs certs with its own CA).
  Removing this will break every test on this network.
- `workers: 1` in `playwright.config.js` is required because most real
  scenarios share one FusionAuth test account and remove+import its refresh
  token on every run (`authenticateFusionAuthSession` in
  `utils/authChainHelper.js`). Two scenarios doing that at the same time race
  and fail with a 400 "unique key constraint" error — this isn't a bug to
  chase, it's why parallelism is off.
- `features/_template.feature` is intentionally excluded from test runs via
  the `features` glob in `playwright.config.js`'s `defineBddConfig` call — it
  has fake `/endpoint` paths and is a template only, not a real scenario.
- `gateway.dialertoserver.com` and `auth2.dialertoserver.com` (the Dialer
  API / Gateway OAuth hosts) have been intermittently or fully unreachable
  from this network during development — `purevpn.fusionauth.io` works
  reliably. If every Dialer-dependent scenario fails with ECONNRESET or
  "socket disconnected before secure TLS connection was established", check
  network/VPN connectivity to those two hosts specifically before assuming
  the test code is wrong (`curl -v https://gateway.dialertoserver.com` is a
  quick way to confirm).
- The DWM "Validate OTP" scenarios in `dwm.feature` need a real one-time code
  from the actual inbox/SMS tied to `DWM_OTP_EMAIL` / `DWM_OTP_PHONE_NUMBER`
  in `.env` — there is no way to fetch that automatically. Fill in
  `DWM_OTP_CODE` right before running those scenarios.
- Requesting an OTP (`requestotp`) for the same phone number/email repeatedly
  in a short window gets rejected by the backend with a generic `21201
  "Oops! Something went wrong"` — this is the real API rate-limiting repeat
  requests, not a bug. If "Request an OTP for a phone number update" fails
  with that error, it's probably just been run too many times recently against
  the same `DWM_OTP_PHONE_NUMBER`.
- `dwm.feature`'s Background authenticates as `DWM_TEST_EMAIL` in `.env`
  (looked up via FusionAuth), not the default `FUSION_AUTH_USER_UUID` used by
  the other feature files — this is a dedicated DWM test account requested by
  the user. If DWM scenarios start failing with "user not found", check that
  email is still valid.
- `gateway.dialertoserver.com` / `auth2.dialertoserver.com` / FusionAuth are
  all reached directly (no browser needed), but `gateway.dialertoserver.com`
  and `auth2.dialertoserver.com` specifically require an active **OpenVPN
  Connect** connection on this machine — without it, requests hang until
  timeout or reset (ECONNRESET / "socket disconnected before secure TLS
  connection was established") even though general internet and
  `purevpn.fusionauth.io` work fine. Check `ipconfig` for the "OpenVPN
  Connect DCO Adapter" media state before assuming the test code is wrong.

## How to run things
```
npm test               # run everything (bddgen -> playwright test -> always rebuild the visual report)
npm run test:smoke     # run only @smoke tagged scenarios (same report behavior)
npm run report         # open the last Playwright HTML report (traces, screenshots)
npm run report:dashboard  # rebuild + open the visual BDD dashboard without re-running tests
```
The visual dashboard (`cucumber-html-report/index.html`) is rebuilt after
every `npm test` / `test:smoke` / `test:headed` run — including failed runs —
via `scripts/run-tests.js`, and opens automatically outside of CI.

## Standard workflow when the user gives you a new API to automate
The user will typically paste one of: a Postman collection, an OpenAPI/Swagger
spec, a curl command, plain text describing the endpoint, or a screenshot.
When that happens:
1. Write the feature file + schema file following the conventions above.
2. Run `npm test` yourself and read the actual output.
3. If something fails, diagnose and fix it yourself first (e.g. schema
   mismatch, wrong status code assumption) before reporting back.
4. Only surface it to the user if you're genuinely blocked — e.g. you need
   a real auth token/credential you don't have, the API's actual behavior
   contradicts what they described and you need them to confirm which is
   right, or (as happened with the Dialer API hosts above) the backend isn't
   reachable from this network at all.
5. Report back concisely: what was added, what passed, what needs the user's
   input (if anything).

## CI/CD
Both `.github/workflows/api-tests.yml` (GitHub Actions) and `Jenkinsfile`
exist — the org hasn't finalized which one it'll actually use yet. Don't
delete either without being asked. Both just call `npm test`, so the BDD
generation step runs automatically in CI too.
