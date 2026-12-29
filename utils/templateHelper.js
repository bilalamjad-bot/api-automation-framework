/**
 * Lets feature files reference values with {{VAR}} placeholders, the same
 * convention used in the source Postman collection (e.g. {{DEVICE_ID}}).
 * Placeholders resolve first against scenario state (set by previous steps,
 * e.g. {{FUSION_AUTH_ACCESS_TOKEN}}), then against process.env.
 */

const PLACEHOLDER = /{{\s*([A-Z0-9_]+)\s*}}/g;

function buildContext(world) {
  return {
    ...process.env,
    ...(world.generated || {}),
    FUSION_AUTH_USER_UUID: world.uuid || process.env.FUSION_AUTH_USER_UUID,
    USERNAME: world.username || process.env.USERNAME,
    FUSION_AUTH_ACCESS_TOKEN: world.fusionAuthAccessToken,
    GATEWAY_TOKEN: world.gatewayToken,
    FREEMIUM_TOKEN: world.freemiumToken,
    ATTRIBUTE_ID: world.attributeId,
    BREACH_DOCUMENT_ID: world.breachDocumentId,
  };
}

function renderTemplate(text, context) {
  if (typeof text !== 'string') return text;
  return text.replace(PLACEHOLDER, (match, key) => {
    const value = context[key];
    return value === undefined || value === null ? match : value;
  });
}

function renderJson(jsonText, context) {
  return JSON.parse(renderTemplate(jsonText, context));
}

/** Reads a dotted/bracketed path like "body.data[0].id" off an object. */
function getByPath(obj, path) {
  const parts = path
    .replace(/\[(\d+)\]/g, '.$1')
    .split('.')
    .filter(Boolean);
  return parts.reduce((value, key) => (value == null ? undefined : value[key]), obj);
}

module.exports = { buildContext, renderTemplate, renderJson, getByPath };
