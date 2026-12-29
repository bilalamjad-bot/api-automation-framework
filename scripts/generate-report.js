// Turns the Cucumber JSON that playwright.config.js's cucumberReporter writes
// (cucumber-report/report.json) into a visual dashboard -- feature/scenario
// tree, pass-rate charts -- at cucumber-html-report/index.html.
//
// multiple-cucumber-html-reporter ships as ESM-only, so it's loaded with a
// dynamic import() even though this file itself stays CommonJS like the rest
// of the project.

const path = require('path');
const { execSync } = require('child_process');

async function main() {
  const { generate } = await import('multiple-cucumber-html-reporter');

  generate({
    jsonDir: path.join(__dirname, '..', 'cucumber-report'),
    reportPath: path.join(__dirname, '..', 'cucumber-html-report'),
    pageTitle: 'API Automation Report',
    reportName: 'API Automation Framework',
    displayDuration: true,
    humanReadableDuration: true,
    displayReportTime: true,
    metadata: {
      executionPlatform: 'local',
    },
  });

  const reportFile = path.join(__dirname, '..', 'cucumber-html-report', 'index.html');
  console.log(`\nVisual report: ${reportFile}`);

  // Skip auto-opening on CI runners -- there's no browser/display to open into.
  if (process.env.CI) return;

  const opener = process.platform === 'win32' ? 'start ""'
    : process.platform === 'darwin' ? 'open'
    : 'xdg-open';
  try {
    execSync(`${opener} "${reportFile}"`, { stdio: 'ignore' });
  } catch {
    // Opening the browser is a convenience, not a requirement -- ignore failures.
  }
}

main().catch((err) => {
  console.error('Failed to generate the visual report:', err.message);
  // Never fail the overall npm test run just because the report step broke.
  process.exit(0);
});
