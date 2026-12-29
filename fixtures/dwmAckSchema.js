// Generic envelope for DWM write-style endpoints (create/update/delete
// attribute, request OTP, toggle monitoring, breach viewed/resolved) --
// same { header, body } shape confirmed on the other Dialer API endpoints.
// Not yet confirmed against a live DWM response; tighten `body` once seen.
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
