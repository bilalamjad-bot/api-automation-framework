// Shape inferred from the Postman collection's own test script assertions
// (jsonData.body.vpn_usernames[0].username/secret/expiry_date/hosting_uuid, jsonData.body.uuid).
// Not yet confirmed against a live success response — tighten once we see one.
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
        uuid: { type: 'string' },
        vpn_usernames: {
          type: 'array',
          items: {
            type: 'object',
            properties: {
              username: { type: 'string' },
              secret: { type: 'string' },
              expiry_date: { type: 'string' },
              hosting_uuid: { type: 'string' },
            },
          },
        },
      },
    },
  },
};
