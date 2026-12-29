// Response envelope shared by the Dialer API — confirmed from a live call.
// The `body.token` field is only guaranteed once response_code indicates success;
// exact success code still needs confirming (see tests/userImportToken.spec.js).
module.exports = {
  type: 'object',
  required: ['header', 'body'],
  properties: {
    header: {
      type: 'object',
      required: ['response_code', 'message', 'api_version'],
      properties: {
        response_code: { type: 'number' },
        message: { type: 'string' },
        api_version: { type: 'string' },
      },
    },
    body: { type: 'object' },
  },
};
