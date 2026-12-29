Feature: Get Profile of USER - full FusionAuth chain
  # Chain: look up user by email -> remove any existing refresh token -> import
  # a fresh one -> exchange it for an access token -> device hash -> Get
  # Profile of USER, which needs the access token + device hash together.

  @smoke
  Scenario: Email lookup, refresh token reset, access token, device hash, then profile
    # KNOWN BUG (found via this scenario): GET_USER_INFO_EMAIL's account has
    # several active subscriptions under one email, which is a supported
    # feature -- but FusionAuth embeds all of them into the access token,
    # making it ~9.3KB. Sent as the Authorization header below, this has been
    # observed to either connection-reset before any response (confirmed
    # outside Playwright too, so it's server/proxy side, likely a header-size
    # limit on gateway.dialertoserver.com's infra) OR succeed but take 6s+ to
    # respond, well past the 5000ms budget below -- same root cause, two
    # symptoms. This scenario is expected to stay red until that's fixed.
    Given I look up the FusionAuth user by email "{{GET_USER_INFO_EMAIL}}"
    And I authenticate as that FusionAuth user
    And I compute a device token for device type "ios" using "{{USERNAME}}"
    And I set the resourcePath header to "{{RESOURCE_PATH}}"
    When I send a GET request to "{{DIALER_URL}}/user/profile/{{RESOURCE_PATH}}" with query params:
      | app_version  | {{APP_VERSION}}           |
      | device_id    | {{DEVICE_ID}}             |
      | device_model | {{DEVICE_MODEL}}          |
      | release_type | {{RELEASE_TYPE}}          |
      | device_type  | ios                       |
      | locale       | {{LOCALE}}                |
      | username     | {{USERNAME}}              |
      | uuid         | {{FUSION_AUTH_USER_UUID}} |
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "userProfile" schema
