Feature: APPSTORE Premium Signup - Recurly - First Time
  # Chain: FusionAuth access token -> device hash -> APPSTORE Premium Signup
  # (Recurly, first time), which needs the access token + device hash together.

  @smoke
  Scenario: FusionAuth token and device hash together authorize the Recurly signup
    Given I have a FusionAuth access token for the default test user
    And I compute a device token for device type "{{DEVICE_TYPE}}" using "{{DEVICE_ID}}"
    And I set the resourcePath header to "{{RESOURCE_PATH}}"
    And I generate a unique value for "PURCHASE_TOKEN"
    When I send a POST request to "{{DIALER_URL}}/payment/{{APPSTORE_URL}}/{{RESOURCE_PATH}}" with body:
      """
      {
        "locale": "{{LOCALE}}",
        "device_type": "ios",
        "device_model": "{{DEVICE_MODEL}}",
        "adjust_id": "2cd783aa7b6c70f94349ece947ce1288",
        "email": "{{FUSION_AUTH_EMAIL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "username": "",
        "push_token": "test-push-token",
        "app_version": "{{APP_VERSION}}",
        "product_sku": "pvpn.annually.plus.individual",
        "original_transaction_id": "{{DEVICE_ID}}",
        "purchase_token": "test-purchase-{{PURCHASE_TOKEN}}",
        "is_rc": true
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "premiumSignup" schema
