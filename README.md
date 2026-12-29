# API Automation Framework (Playwright + JavaScript)

A ready-to-use API test automation framework. Built so you can add new
endpoint tests just by copying a template — no need to touch config files.

## 1. Setup (one-time)

```bash
npm install
npx playwright install --with-deps   # downloads browser binaries Playwright needs internally
cp .env.example .env                 # then edit .env with your real BASE_URL / token
```

## 2. Run the tests

```bash
npm test                 # run everything -- also opens the visual report when it's done
npm run test:smoke       # run only tests tagged @smoke
npm run test:headed      # run with browser UI visible (rarely needed for API tests)
npm run report           # open the last Playwright HTML report (traces, screenshots)
npm run report:dashboard # regenerate + open the visual BDD dashboard without re-running tests
```

Every `npm test` / `npm run test:smoke` / `npm run test:headed` run ends by
building a visual dashboard at `cucumber-html-report/index.html` — a
feature/scenario tree with pass/fail status and charts — and opens it
automatically (skipped on CI). It's generated **even when tests fail**, so
you always have an up-to-date report after every run.

## 3. Folder structure

Tests are written in plain-English Gherkin (`.feature` files) so anyone can
read and extend them without touching JavaScript. `playwright-bdd` converts
them into real Playwright tests under `.features-gen/` on every run.

```
api-automation-framework/
├── features/                 # test scenarios, one file per resource
│   ├── users.feature         # WORKING DEMO — run this first to see it pass
│   ├── dwm.feature           # Dark Web Monitoring: attributes, OTP, breaches, preferences, notifications
│   └── _template.feature     # copy this when adding a new resource
├── steps/                    # the Given/When/Then implementations features use
│   ├── common.steps.js       # generic request/response/assertion steps (reusable everywhere)
│   ├── auth.steps.js         # Gateway/FusionAuth auth-chain setup steps
│   └── dwm.steps.js          # DWM-specific response-capturing steps
├── utils/
│   ├── apiHelper.js          # status/response assertion helpers
│   ├── schemaValidator.js    # JSON schema validation (catches "field renamed/removed" bugs)
│   ├── authChainHelper.js    # Gateway OAuth + FusionAuth chain + device-token hashing
│   └── templateHelper.js     # resolves {{VAR}} placeholders in feature files against env/scenario state
├── fixtures/
│   ├── schemaRegistry.js     # maps schema names used in feature files to the fixture modules below
│   └── userSchema.js         # example JSON schema — one file per resource
├── scripts/
│   ├── run-tests.js           # bddgen + playwright test, then always builds the visual report
│   └── generate-report.js     # cucumber-report/*.json -> cucumber-html-report/index.html
├── playwright.config.js      # baseURL, headers, reporters, retries, BDD config
├── .env.example               # copy to .env, never commit .env
├── .github/workflows/        # GitHub Actions CI pipeline
└── Jenkinsfile                # Jenkins CI pipeline (use whichever your org runs)
```

## 4. How to add a new API to automate

1. Copy `features/_template.feature` → `features/<resource>.feature`
2. Write scenarios using the existing steps (see `steps/common.steps.js` for
   the full list: send a request, assert status, assert schema, assert a JSON
   path, assert response time). Use `{{ENV_VAR}}` placeholders for anything
   from `.env`.
3. (Optional but recommended) create `fixtures/<resource>Schema.js` describing
   the expected response shape, register it in `fixtures/schemaRegistry.js`,
   and reference it with `the response should match the "<name>" schema`
4. If a scenario needs a check that doesn't exist yet, add a step to
   `steps/common.steps.js` (generic) or a new `steps/<resource>.steps.js`
   (resource-specific) — it becomes usable from any feature file immediately
5. Run `npm test` to confirm it passes

## 5. What's already covered by the demo (`features/users.feature`)

- GET single resource + schema validation
- GET list + validate every item in the list
- GET non-existent resource → expect 404
- POST create → validate response reflects what was sent
- PUT update
- DELETE
- Response time assertion
- Data-driven testing (same test run against multiple IDs)

## 6. CI/CD

Two pipelines are included — delete whichever you don't use:
- `.github/workflows/api-tests.yml` — GitHub Actions, runs on every push/PR + nightly
- `Jenkinsfile` — Jenkins declarative pipeline

Both publish the Playwright HTML report and the visual BDD dashboard
(`cucumber-html-report/`) as build artifacts so failures are easy to debug.

## 7. Next steps

Send me your real API list (endpoint, method, sample request/response, auth
type) and I'll write the actual test files + schemas for each one, following
these exact same patterns.
