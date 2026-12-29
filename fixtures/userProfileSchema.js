// Confirmed against a live 200 Success response from /user/profile.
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
      required: ['email', 'status', 'client_type', 'billing_cycle', 'expiry_date'],
      properties: {
        client_name: { type: 'string' },
        email: { type: 'string', format: 'email' },
        is_freemium: { type: 'boolean' },
        signup_date: { type: 'string' },
        billing_cycle: { type: 'string' },
        expiry_date: { type: 'string' },
        billing_plan: { type: 'string' },
        status: { type: 'string' },
        client_type: { type: 'string' },
        hosting_id: { type: 'string' },
        days_remaining: { type: 'number' },
        billing_system: { type: 'string' },
        plan_code: { type: 'string' },
        plan_type: { type: 'string' },
      },
    },
  },
};
