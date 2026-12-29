/**
 * Small set of reusable helpers so test files stay clean and readable.
 */

/**
 * Asserts the response status code and returns the parsed JSON body.
 * Fails with a clear message (including the response body) if the status doesn't match.
 */
async function expectStatusAndJson(response, expectedStatus) {
  const actualStatus = response.status();
  if (actualStatus !== expectedStatus) {
    const body = await response.text().catch(() => '<no body>');
    throw new Error(
      `Expected status ${expectedStatus} but got ${actualStatus}.\nResponse body: ${body}`
    );
  }
  return response.json();
}

/**
 * Asserts that the response came back within an acceptable time (ms).
 * Playwright doesn't expose timing directly on APIResponse, so we measure
 * around the call site instead — see tests for the pattern.
 */
function assertMaxResponseTime(startTime, endTime, maxMs) {
  const elapsed = endTime - startTime;
  if (elapsed > maxMs) {
    throw new Error(`Response took ${elapsed}ms, expected under ${maxMs}ms`);
  }
}

module.exports = { expectStatusAndJson, assertMaxResponseTime };
