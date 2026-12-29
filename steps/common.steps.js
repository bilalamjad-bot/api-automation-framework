const { createBdd } = require('playwright-bdd');
const { expectStatusAndJson, assertMaxResponseTime } = require('../utils/apiHelper');
const { validateSchema } = require('../utils/schemaValidator');
const { buildContext, renderTemplate, renderJson, getByPath } = require('../utils/templateHelper');
const schemas = require('../fixtures/schemaRegistry');

const { Given, When, Then } = createBdd();

async function performRequest(world, request, method, rawPath, options = {}) {
  const url = renderTemplate(rawPath, buildContext(world));
  const headers = { ...(world.authHeaders || {}) };
  const start = Date.now();
  world.response = await request.fetch(url, { method, headers, ...options });
  world.requestStartTime = start;
  world.requestEndTime = Date.now();
}

Given('I generate a unique value for {string}', function ({}, name) {
  this.generated = this.generated || {};
  // Fixed 9-digit numeric string -- unique enough to avoid collisions, and
  // short enough to drop into a phone number placeholder too.
  this.generated[name] = String(Date.now() % 1_000_000_000).padStart(9, '0');
});

When('I send a {word} request to {string}', async function ({ request }, method, path) {
  await performRequest(this, request, method, path);
});

When('I send a {word} request to {string} with body:', async function ({ request }, method, path, bodyDocString) {
  const data = renderJson(bodyDocString, buildContext(this));
  await performRequest(this, request, method, path, { data });
});

When('I send a {word} request to {string} with query params:', async function ({ request }, method, path, dataTable) {
  const context = buildContext(this);
  const params = {};
  for (const [key, value] of dataTable.raw()) {
    params[key] = renderTemplate(value, context);
  }
  await performRequest(this, request, method, path, { params });
});

Then('the response status should be {int}', async function ({}, status) {
  this.responseBody = await expectStatusAndJson(this.response, status);
});

Then('the response status should not be {int}', function ({}, status) {
  if (this.response.status() === status) {
    throw new Error(`Expected status to not be ${status}, but it was.`);
  }
});

Then('the response should match the {string} schema', function ({}, schemaName) {
  const schema = schemas[schemaName];
  if (!schema) {
    throw new Error(`Unknown schema "${schemaName}" -- add it to fixtures/schemaRegistry.js.`);
  }
  validateSchema(this.responseBody, schema);
});

Then('every item in the response array should match the {string} schema', function ({}, schemaName) {
  const schema = schemas[schemaName];
  if (!schema) {
    throw new Error(`Unknown schema "${schemaName}" -- add it to fixtures/schemaRegistry.js.`);
  }
  for (const item of this.responseBody) {
    validateSchema(item, schema);
  }
});

Then('the response time should be under {int}ms', function ({}, maxMs) {
  assertMaxResponseTime(this.requestStartTime, this.requestEndTime, maxMs);
});

Then('the JSON path {string} should equal {string}', function ({}, path, expected) {
  const actual = getByPath(this.responseBody, path);
  if (String(actual) !== expected) {
    throw new Error(`Expected JSON path "${path}" to equal "${expected}" but got "${actual}"`);
  }
});

Then('the JSON path {string} should exist', function ({}, path) {
  const actual = getByPath(this.responseBody, path);
  if (actual === undefined) {
    throw new Error(`Expected JSON path "${path}" to exist, but it was undefined.`);
  }
});
