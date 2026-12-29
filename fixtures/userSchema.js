// JSON schema describing what a valid "user" object must look like.
// When you give me your real APIs, we'll write one of these per resource
// (user, order, product, etc.) based on the actual API docs/response.
module.exports = {
  type: 'object',
  required: ['id', 'name', 'email'],
  properties: {
    id: { type: 'number' },
    name: { type: 'string', minLength: 1 },
    username: { type: 'string' },
    email: { type: 'string', format: 'email' },
    address: { type: 'object' },
    phone: { type: 'string' },
    website: { type: 'string' },
    company: { type: 'object' },
  },
  additionalProperties: true,
};
