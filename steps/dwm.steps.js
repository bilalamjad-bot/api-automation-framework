const { createBdd } = require('playwright-bdd');

const { Then } = createBdd();

Then('I save the first attribute id for later requests', function () {
  const first = this.responseBody && this.responseBody.body && this.responseBody.body.data && this.responseBody.body.data[0];
  if (!first) {
    throw new Error('No attributes found in the response -- create one first with a "Create ... attribute" scenario.');
  }
  this.attributeId = first.id;
});

Then('I save the first breach document id for later requests', function () {
  const first = this.responseBody && this.responseBody.body && this.responseBody.body.data && this.responseBody.body.data[0];
  if (!first) {
    throw new Error('No breaches found in the response -- this scenario needs the test account to have at least one matching breach.');
  }
  this.breachDocumentId = first.document_id;
});
