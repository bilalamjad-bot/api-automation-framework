const crypto = require('crypto');

/**
 * Step 1 of the chain: exchanges client_id/secret for a short-lived Gateway
 * access token (client_credentials grant). Later calls send this token as-is
 * in the `Authorization` header (no "Bearer " prefix — that's how this API expects it).
 */
async function getGatewayAuthorizationToken(request, scope) {
  const response = await request.post(`${process.env.GATEWAY_AUTHORIZATION_URL}/oauth2/token`, {
    // Explicit Content-Type here because playwright.config.js sets a global
    // extraHTTPHeaders Content-Type: application/json that otherwise wins
    // over the header Playwright would normally add for `form`.
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    form: {
      grant_type: 'client_credentials',
      client_id: process.env.GATEWAY_AUTHORIZATION_CLIENT_ID,
      client_secret: process.env.GATEWAY_AUTHORIZATION_CLIENT_SECRET,
      scope,
    },
  });

  if (response.status() !== 200) {
    const body = await response.text().catch(() => '<no body>');
    throw new Error(`Failed to get gateway authorization token (scope: ${scope}). Status: ${response.status()}\n${body}`);
  }

  const body = await response.json();
  if (!body.access_token) {
    throw new Error(`Gateway token response did not include access_token:\n${JSON.stringify(body)}`);
  }
  return body.access_token;
}

/**
 * FusionAuth's refresh_token grant only works if a refresh token already
 * exists for the user. This "imports" one equal to the user's UUID so the
 * next call has something valid to redeem — mirrors what the collection's
 * "Fusion Auth Import Custom Refresh Token" request does.
 */
async function importFusionAuthRefreshToken(request, userUuid = process.env.FUSION_AUTH_USER_UUID) {
  const startInstant = Date.now() - 10000;
  const response = await request.post(`${process.env.FUSION_AUTH_URL}/api/user/refresh-token/import`, {
    headers: { Authorization: process.env.FUSION_AUTH_API_KEY },
    data: {
      refreshTokens: [{
        token: userUuid,
        startInstant,
        userId: userUuid,
        validateDbConstraints: true,
        applicationId: process.env.FUSION_AUTH_APPLICATION_CLIENT_ID_IOS,
      }],
    },
  });

  if (response.status() !== 200) {
    const body = await response.text().catch(() => '<no body>');
    throw new Error(`Failed to import FusionAuth refresh token. Status: ${response.status()}\n${body}`);
  }
}

/**
 * Exchanges the imported refresh token for a FusionAuth access token —
 * this is the `Authorization` header value the app-facing Dialer endpoints
 * (like Premium Signup, Get Profile) expect.
 */
async function getFusionAuthAccessToken(request, refreshToken = process.env.FUSION_AUTH_USER_UUID) {
  const basicAuth = Buffer.from(
    `${process.env.FUSION_AUTH_APPLICATION_CLIENT_ID_IOS}:${process.env.FUSION_AUTH_APPLICATION_CLIENT_SECRET_IOS}`
  ).toString('base64');

  const response = await request.post(`${process.env.FUSION_AUTH_URL}/oauth2/token`, {
    headers: {
      'Content-Type': 'application/x-www-form-urlencoded',
      Authorization: `Basic ${basicAuth}`,
    },
    form: {
      grant_type: 'refresh_token',
      refresh_token: refreshToken,
    },
  });

  if (response.status() !== 200) {
    const body = await response.text().catch(() => '<no body>');
    throw new Error(`Failed to get FusionAuth access token. Status: ${response.status()}\n${body}`);
  }

  const body = await response.json();
  if (!body.access_token) {
    throw new Error(`FusionAuth token response did not include access_token:\n${JSON.stringify(body)}`);
  }
  return body.access_token;
}

/**
 * Looks up a FusionAuth user by email — used to discover the account's
 * uuid (accountCode) and VPN username dynamically instead of hardcoding them.
 */
async function getFusionAuthUserByEmail(request, email) {
  const response = await request.get(`${process.env.FUSION_AUTH_URL}/api/user`, {
    params: { email },
    headers: { Authorization: process.env.FUSION_AUTH_API_KEY },
  });

  if (response.status() !== 200) {
    const body = await response.text().catch(() => '<no body>');
    throw new Error(`Failed to get FusionAuth user by email "${email}". Status: ${response.status()}\n${body}`);
  }

  const body = await response.json();
  const user = body.user || {};
  const uuid = user.data && user.data.accountCode;
  const username = user.data && user.data.subscription && user.data.subscription.b2c && user.data.subscription.b2c[0]
    ? user.data.subscription.b2c[0].vpnusername
    : undefined;

  if (!uuid) {
    throw new Error(`FusionAuth user response did not include data.accountCode:\n${JSON.stringify(body)}`);
  }

  return { email: user.email, uuid, username };
}

/**
 * Removes any existing custom refresh token for a user before importing a
 * fresh one — mirrors the collection's cleanup step so re-runs don't collide
 * with a token imported by a previous run.
 */
async function removeFusionAuthRefreshToken(request, userId) {
  const response = await request.delete(`${process.env.FUSION_AUTH_URL}/api/jwt/refresh`, {
    params: { userId },
    headers: { Authorization: process.env.FUSION_AUTH_API_KEY },
  });

  if (response.status() !== 200) {
    const body = await response.text().catch(() => '<no body>');
    throw new Error(`Failed to remove FusionAuth refresh token for userId "${userId}". Status: ${response.status()}\n${body}`);
  }
}

/**
 * Step 2 of the chain: the Dialer API also expects a `Token` header alongside
 * the gateway token. It isn't fetched from another API — it's md5(salt + id),
 * the same hash the mobile app itself computes, so we replicate it here.
 */
function computeFreemiumToken(deviceType, identifier) {
  // "website" is the DWM "-General" endpoints' device type — they use their
  // own salt, hardcoded in the source Postman collection rather than env-configured.
  const saltByDeviceType = {
    android: process.env.DIALER_ANDROID_SALT,
    website: process.env.DIALER_WEBSITE_SALT,
  };
  const salt = saltByDeviceType[deviceType] || process.env.DIALER_IOS_SALT;

  if (!salt) {
    throw new Error(`No salt configured for device_type "${deviceType}"`);
  }
  return crypto.createHash('md5').update(salt + identifier).digest('hex');
}

/**
 * Full FusionAuth session setup in one call: removes any refresh token left
 * over from a previous run before importing a fresh one, then exchanges it
 * for an access token. Importing without removing first fails with a 400
 * "unique key constraint" error on any run after the first.
 */
async function authenticateFusionAuthSession(request, userUuid = process.env.FUSION_AUTH_USER_UUID) {
  await removeFusionAuthRefreshToken(request, userUuid);
  await importFusionAuthRefreshToken(request, userUuid);
  return getFusionAuthAccessToken(request, userUuid);
}

module.exports = {
  getGatewayAuthorizationToken,
  computeFreemiumToken,
  importFusionAuthRefreshToken,
  getFusionAuthAccessToken,
  getFusionAuthUserByEmail,
  removeFusionAuthRefreshToken,
  authenticateFusionAuthSession,
};
