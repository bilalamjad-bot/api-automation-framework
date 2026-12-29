// Not yet confirmed against a live response -- tighten `body` once seen.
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
