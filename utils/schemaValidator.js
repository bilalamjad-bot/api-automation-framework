const Ajv = require('ajv');
const addFormats = require('ajv-formats');

const ajv = new Ajv({ allErrors: true, strict: false });
addFormats(ajv);

/**
 * Validates a JSON body against a JSON schema.
 * Throws a readable error listing every mismatch if validation fails.
 *
 * @param {object} data - the response body (already parsed JSON)
 * @param {object} schema - a JSON schema object
 */
function validateSchema(data, schema) {
  const validate = ajv.compile(schema);
  const valid = validate(data);
  if (!valid) {
    const errors = validate.errors
      .map(e => `  - ${e.instancePath || '(root)'} ${e.message}`)
      .join('\n');
    throw new Error(`Schema validation failed:\n${errors}`);
  }
  return true;
}

module.exports = { validateSchema };
