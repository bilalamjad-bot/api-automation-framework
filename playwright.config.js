require('dotenv').config();
const { defineConfig } = require('@playwright/test');
const { defineBddConfig, cucumberReporter } = require('playwright-bdd');

// Generates real Playwright test files from features/*.feature + steps/*.steps.js
// into .features-gen before every run (see package.json "test" script).
const testDir = defineBddConfig({
  // _template.feature is a copy-paste starting point with fake paths, not a
  // real scenario -- excluded the same way _template.spec.js used to be.
  features: ['features/*.feature', '!features/_template.feature'],
  steps: 'steps/*.steps.js',
  outputDir: '.features-gen',
});

module.exports = defineConfig({
  testDir,
  timeout: 30000,
  retries: process.env.CI ? 1 : 0,
  // Most scenarios share one real FusionAuth test account and remove+import
  // its refresh token on every run (see authenticateFusionAuthSession). Two
  // scenarios doing that at the same time race and fail with a 400 unique-
  // constraint error, so this suite can't safely run in parallel.
  workers: 1,
  reporter: [
    ['list'],
    ['html', { open: 'never' }],
    ['json', { outputFile: 'test-results/results.json' }],
    // Cucumber-format JSON per feature file -- turned into the visual
    // dashboard (cucumber-html-report/index.html) by scripts/generate-report.js
    // after every "npm test" run, regardless of pass/fail.
    cucumberReporter('json', { outputFile: 'cucumber-report/report.json' }),
  ],
  use: {
    // Base URL so every step can just use relative paths like '/users'
    baseURL: process.env.BASE_URL || 'https://jsonplaceholder.typicode.com',
    ignoreHTTPSErrors: true,
    extraHTTPHeaders: {
      'Content-Type': 'application/json',
      // 'Authorization': `Bearer ${process.env.API_TOKEN}`, // uncomment when you have real auth
    },
  },
});
