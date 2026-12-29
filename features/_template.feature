# Copy this file, rename it to match the resource (e.g. orders.feature), then
# fill in the real endpoint, payloads, and assertions.
#
# All the `Given`/`When`/`Then` lines below already exist in steps/*.steps.js
# -- write new scenarios by combining them. If you need a check that doesn't
# exist yet, add a new step to steps/common.steps.js (or a dedicated
# steps/<resource>.steps.js) and it becomes available to every feature file.

Feature: RESOURCE_NAME API

  Scenario: GET /endpoint - happy path
    When I send a GET request to "/endpoint"
    Then the response status should be 200
    # And the response should match the "mySchema" schema -- add fixtures/mySchemaSchema.js
    # and register it in fixtures/schemaRegistry.js first.

  Scenario: POST /endpoint - creates a resource
    When I send a POST request to "/endpoint" with body:
      """
      {
        "field": "value"
      }
      """
    Then the response status should be 201

  Scenario: GET /endpoint/invalid-id - returns 404
    When I send a GET request to "/endpoint/does-not-exist"
    Then the response status should be 404
