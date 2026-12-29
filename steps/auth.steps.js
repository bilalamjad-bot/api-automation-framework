const { createBdd } = require('playwright-bdd');
const {
  getGatewayAuthorizationToken,
  authenticateFusionAuthSession,
  getFusionAuthUserByEmail,
  computeFreemiumToken,
} = require('../utils/authChainHelper');
const { buildContext, renderTemplate } = require('../utils/templateHelper');

const { Given } = createBdd();

Given('I have a Gateway authorization token for scope {string}', async function ({ request }, scope) {
  this.gatewayToken = await getGatewayAuthorizationToken(request, scope);
  this.authHeaders = { ...(this.authHeaders || {}), Authorization: this.gatewayToken };
});

Given('I have a FusionAuth access token for the default test user', async function ({ request }) {
  this.fusionAuthAccessToken = await authenticateFusionAuthSession(request);
  this.authHeaders = { ...(this.authHeaders || {}), Authorization: this.fusionAuthAccessToken };
});

Given('I look up the FusionAuth user by email {string}', async function ({ request }, emailTemplate) {
  const email = renderTemplate(emailTemplate, buildContext(this));
  const user = await getFusionAuthUserByEmail(request, email);
  this.uuid = user.uuid;
  this.username = user.username;
});

Given('I authenticate as that FusionAuth user', async function ({ request }) {
  this.fusionAuthAccessToken = await authenticateFusionAuthSession(request, this.uuid);
  this.authHeaders = { ...(this.authHeaders || {}), Authorization: this.fusionAuthAccessToken };
});

Given('I compute a device token for device type {string} using {string}', function ({}, deviceTypeTemplate, identifierTemplate) {
  const context = buildContext(this);
  const deviceType = renderTemplate(deviceTypeTemplate, context);
  const identifier = renderTemplate(identifierTemplate, context);
  this.freemiumToken = computeFreemiumToken(deviceType, identifier);
  this.authHeaders = { ...(this.authHeaders || {}), Token: this.freemiumToken };
});

Given('I set the resourcePath header to {string}', function ({}, resourcePathTemplate) {
  const resourcePath = renderTemplate(resourcePathTemplate, buildContext(this));
  this.authHeaders = { ...(this.authHeaders || {}), resourcePath };
});

Given('I clear the Authorization header', function () {
  if (this.authHeaders) delete this.authHeaders.Authorization;
});
