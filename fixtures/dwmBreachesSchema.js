// Shape inferred from the Postman collection's own test script
// (pm.response.json().body.data[0].document_id). Not yet confirmed against a
// live response -- tighten the "data" item shape once we see one.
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
    body: {
      type: 'object',
      properties: {
        data: { type: 'array' },
      },
    },
  },
};
