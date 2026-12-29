// Runs bddgen + playwright test, then ALWAYS regenerates the visual report
// (even if tests fail), then exits with the real test exit code so CI still
// fails properly on test failures.

const { spawnSync } = require('child_process');

function run(command, args) {
  const result = spawnSync(command, args, { stdio: 'inherit', shell: true });
  return result.status ?? 1;
}

const bddgenStatus = run('npx', ['bddgen']);
if (bddgenStatus !== 0) process.exit(bddgenStatus);

const extraArgs = process.argv.slice(2);
const testStatus = run('npx', ['playwright', 'test', ...extraArgs]);

run('node', ['scripts/generate-report.js']);

process.exit(testStatus);
