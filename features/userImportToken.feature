Feature: User Import Token - Gateway auth chain
  # Chain: Gateway OAuth token -> device hash -> /user/importtoken (needs both).

  @smoke
  Scenario: Gateway token and device hash together authorize /user/importtoken
    Given I have a Gateway authorization token for scope "dialer-api/authorization"
    And I compute a device token for device type "{{DEVICE_TYPE}}" using "{{DEVICE_ID}}"
    When I send a POST request to "{{DIALER_URL}}/user/importtoken" with body:
      """
      {
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "username": "{{USERNAME}}",
        "app_version": "{{APP_VERSION}}",
        "device_id": "{{DEVICE_ID}}",
        "device_model": "{{DEVICE_MODEL}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_type": "{{DEVICE_TYPE}}",
        "locale": "{{LOCALE}}"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "importToken" schema
