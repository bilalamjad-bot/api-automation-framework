Feature: Dark Web Monitoring (DWM)
  # Covers the DWM section of "PREMIUM - APPSTORE - FLOW - DWM - Complete
  # Flow.postman_collection.json": attribute CRUD, OTP requests, breach
  # monitoring, user monitoring preferences, and notifications.
  #
  # All of these endpoints share the same FusionAuth access token + device
  # token setup, so it lives in a Background. Scenarios that need different
  # auth (the "General"/website OTP endpoints) override it explicitly.
  #
  # NOT covered: "Validate OTP" scenarios need a real one-time code from the
  # actual inbox/SMS tied to DWM_OTP_EMAIL / DWM_OTP_PHONE_NUMBER in .env --
  # there's no way to fetch that automatically. Fill in DWM_OTP_CODE right
  # before running those scenarios; they will fail otherwise.

  Background:
    Given I look up the FusionAuth user by email "{{DWM_TEST_EMAIL}}"
    And I authenticate as that FusionAuth user
    And I compute a device token for device type "{{DEVICE_TYPE}}" using "{{DEVICE_ID}}"
    And I set the resourcePath header to "{{RESOURCE_PATH}}"

  # ─────────────────────────── Attribute CRUD ───────────────────────────

  @smoke
  Scenario: Get the user's monitored attributes
    When I send a GET request to "{{DIALER_URL}}/user/dwm/getuserattributes/{{RESOURCE_PATH}}" with query params:
      | device_type  | {{DEVICE_TYPE}}           |
      | device_id    | {{DEVICE_ID}}             |
      | app_version  | {{APP_VERSION}}           |
      | release_type | {{RELEASE_TYPE}}          |
      | device_model | {{DEVICE_MODEL}}          |
      | uuid         | {{FUSION_AUTH_USER_UUID}} |
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmAttributes" schema

  @smoke
  Scenario: Create an email attribute to monitor
    # Unique per run -- a fixed email would collide with the one left on this
    # persistent test account by the previous run (21403 duplicate error).
    Given I generate a unique value for "NEW_EMAIL_SUFFIX"
    When I send a POST request to "{{DIALER_URL}}/user/dwm/createuserattribute/{{RESOURCE_PATH}}" with body:
      """
      {
        "locale": "{{LOCALE}}",
        "device_type": "ios",
        "device_model": "{{DEVICE_MODEL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "app_version": "{{APP_VERSION}}",
        "original_transaction_id": "{{DEVICE_ID}}",
        "dwm_email": "gttestingqa+dwm{{NEW_EMAIL_SUFFIX}}@purevpn.com"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmAck" schema

  @smoke
  Scenario: Create a phone number attribute to monitor
    # Unique per run -- a literal number would collide with the one left on
    # this persistent test account by the previous run (21403 duplicate error).
    Given I generate a unique value for "NEW_PHONE_SUFFIX"
    When I send a POST request to "{{DIALER_URL}}/user/dwm/createuserattribute/{{RESOURCE_PATH}}" with body:
      """
      {
        "locale": "{{LOCALE}}",
        "device_type": "ios",
        "device_model": "{{DEVICE_MODEL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "app_version": "{{APP_VERSION}}",
        "original_transaction_id": "{{DEVICE_ID}}",
        "dwm_phone_number": "+923{{NEW_PHONE_SUFFIX}}"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmAck" schema

  @smoke
  Scenario: Update an existing attribute
    # Operates on whatever attribute already exists rather than creating a
    # fresh one -- the account can't have two attributes with the same email,
    # so creating one here would collide with "Create an email attribute to
    # monitor" above and fail with a duplicate error (21403). Updates to a
    # freshly generated email too -- updating to the value it already has is
    # a no-op the API rejects (22077 "Unable to update user attributes").
    Given I generate a unique value for "UPDATED_EMAIL_SUFFIX"
    When I send a GET request to "{{DIALER_URL}}/user/dwm/getuserattributes/{{RESOURCE_PATH}}" with query params:
      | device_type  | {{DEVICE_TYPE}}           |
      | device_id    | {{DEVICE_ID}}             |
      | app_version  | {{APP_VERSION}}           |
      | release_type | {{RELEASE_TYPE}}          |
      | device_model | {{DEVICE_MODEL}}          |
      | uuid         | {{FUSION_AUTH_USER_UUID}} |
    Then the response status should be 200
    And the response time should be under 5000ms
    And I save the first attribute id for later requests
    When I send a POST request to "{{DIALER_URL}}/user/dwm/updateuserattribute/{{RESOURCE_PATH}}" with body:
      """
      {
        "locale": "{{LOCALE}}",
        "device_type": "ios",
        "device_model": "{{DEVICE_MODEL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "app_version": "{{APP_VERSION}}",
        "original_transaction_id": "{{DEVICE_ID}}",
        "id": "{{ATTRIBUTE_ID}}",
        "dwm_email": "gttestingqa+updated{{UPDATED_EMAIL_SUFFIX}}@purevpn.com"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmAck" schema

  @smoke
  Scenario: Delete an existing attribute
    # Creates its own disposable phone-number attribute (unique per run) so
    # it never collides with the email attribute other scenarios rely on,
    # and so deleting it doesn't remove something another scenario needs.
    Given I generate a unique value for "DISPOSABLE_PHONE_SUFFIX"
    When I send a POST request to "{{DIALER_URL}}/user/dwm/createuserattribute/{{RESOURCE_PATH}}" with body:
      """
      {
        "locale": "{{LOCALE}}",
        "device_type": "ios",
        "device_model": "{{DEVICE_MODEL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "app_version": "{{APP_VERSION}}",
        "original_transaction_id": "{{DEVICE_ID}}",
        "dwm_phone_number": "+923{{DISPOSABLE_PHONE_SUFFIX}}"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    When I send a GET request to "{{DIALER_URL}}/user/dwm/getuserattributes/{{RESOURCE_PATH}}" with query params:
      | device_type  | {{DEVICE_TYPE}}           |
      | device_id    | {{DEVICE_ID}}             |
      | app_version  | {{APP_VERSION}}           |
      | release_type | {{RELEASE_TYPE}}          |
      | device_model | {{DEVICE_MODEL}}          |
      | uuid         | {{FUSION_AUTH_USER_UUID}} |
    Then the response status should be 200
    And the response time should be under 5000ms
    And I save the first attribute id for later requests
    When I send a POST request to "{{DIALER_URL}}/user/dwm/deleteuserattribute/{{RESOURCE_PATH}}" with body:
      """
      {
        "locale": "{{LOCALE}}",
        "device_type": "ios",
        "device_model": "{{DEVICE_MODEL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "app_version": "{{APP_VERSION}}",
        "id": "{{ATTRIBUTE_ID}}"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmAck" schema

  # ─────────────────────────────── OTP ───────────────────────────────

  @smoke
  Scenario: Request an OTP for an email update
    When I send a POST request to "{{DIALER_URL}}/user/dwm/requestotp/{{RESOURCE_PATH}}" with body:
      """
      {
        "locale": "{{LOCALE}}",
        "device_type": "ios",
        "device_model": "{{DEVICE_MODEL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "app_version": "{{APP_VERSION}}",
        "request_otp_type": "email",
        "updated_email": "{{DWM_OTP_EMAIL}}"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmAck" schema

  @smoke
  Scenario: Request an OTP for a phone number update
    When I send a POST request to "{{DIALER_URL}}/user/dwm/requestotp/{{RESOURCE_PATH}}" with body:
      """
      {
        "locale": "{{LOCALE}}",
        "device_type": "ios",
        "device_model": "{{DEVICE_MODEL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "app_version": "{{APP_VERSION}}",
        "request_otp_type": "phone_number",
        "updated_phone_number": "{{DWM_OTP_PHONE_NUMBER}}"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmAck" schema

  @smoke
  Scenario: Request an OTP for an email update (general/website flow)
    Given I clear the Authorization header
    And I compute a device token for device type "website" using "{{DEVICE_ID}}"
    When I send a POST request to "{{DIALER_URL}}/user/dwm/request-otp-general/{{RESOURCE_PATH}}" with body:
      """
      {
        "device_type": "website",
        "device_id": "{{DEVICE_ID}}",
        "request_otp_type": "email",
        "updated_email": "{{DWM_OTP_EMAIL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmAck" schema

  @smoke
  Scenario: Request an OTP for a phone number update (general/website flow)
    Given I clear the Authorization header
    And I compute a device token for device type "website" using "{{DEVICE_ID}}"
    When I send a POST request to "{{DIALER_URL}}/user/dwm/request-otp-general/{{RESOURCE_PATH}}" with body:
      """
      {
        "device_type": "website",
        "device_id": "{{DEVICE_ID}}",
        "request_otp_type": "phone_number",
        "updated_phone_number": "{{DWM_OTP_PHONE_NUMBER}}"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmAck" schema

  Scenario: Validate an OTP for an email update
    # Requires a fresh DWM_OTP_CODE in .env from the real inbox at DWM_OTP_EMAIL
    # -- run "Request an OTP for an email update" first, then fill in the code.
    When I send a GET request to "{{DIALER_URL}}/user/dwm/getuserattributes/{{RESOURCE_PATH}}" with query params:
      | device_type  | {{DEVICE_TYPE}}           |
      | device_id    | {{DEVICE_ID}}             |
      | app_version  | {{APP_VERSION}}           |
      | release_type | {{RELEASE_TYPE}}          |
      | device_model | {{DEVICE_MODEL}}          |
      | uuid         | {{FUSION_AUTH_USER_UUID}} |
    Then the response status should be 200
    And the response time should be under 5000ms
    And I save the first attribute id for later requests
    When I send a POST request to "{{DIALER_URL}}/user/dwm/validateotp/{{RESOURCE_PATH}}" with body:
      """
      {
        "locale": "{{LOCALE}}",
        "device_type": "ios",
        "device_model": "{{DEVICE_MODEL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "app_version": "{{APP_VERSION}}",
        "request_otp_type": "email",
        "otp": "{{DWM_OTP_CODE}}",
        "attribute_id": "{{ATTRIBUTE_ID}}"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmAck" schema

  Scenario: Validate an OTP for a phone number update
    # Requires a fresh DWM_OTP_CODE in .env from the real SMS at DWM_OTP_PHONE_NUMBER
    # -- run "Request an OTP for a phone number update" first, then fill in the code.
    When I send a GET request to "{{DIALER_URL}}/user/dwm/getuserattributes/{{RESOURCE_PATH}}" with query params:
      | device_type  | {{DEVICE_TYPE}}           |
      | device_id    | {{DEVICE_ID}}             |
      | app_version  | {{APP_VERSION}}           |
      | release_type | {{RELEASE_TYPE}}          |
      | device_model | {{DEVICE_MODEL}}          |
      | uuid         | {{FUSION_AUTH_USER_UUID}} |
    Then the response status should be 200
    And the response time should be under 5000ms
    And I save the first attribute id for later requests
    When I send a POST request to "{{DIALER_URL}}/user/dwm/validateotp/{{RESOURCE_PATH}}" with body:
      """
      {
        "locale": "{{LOCALE}}",
        "device_type": "ios",
        "device_model": "{{DEVICE_MODEL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "app_version": "{{APP_VERSION}}",
        "request_otp_type": "phone_number",
        "otp": "{{DWM_OTP_CODE}}",
        "attribute_id": "{{ATTRIBUTE_ID}}",
        "updated_phone_number": "{{DWM_OTP_PHONE_NUMBER}}"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmAck" schema

  Scenario: Validate an OTP for an email update (general/website flow)
    # Requires a fresh DWM_OTP_CODE from "Request an OTP for an email update (general/website flow)".
    Given I clear the Authorization header
    And I compute a device token for device type "website" using "{{DEVICE_ID}}"
    When I send a POST request to "{{DIALER_URL}}/user/dwm/validate-otp-general/{{RESOURCE_PATH}}" with body:
      """
      {
        "device_type": "website",
        "device_id": "{{DEVICE_ID}}",
        "request_otp_type": "email",
        "otp": "{{DWM_OTP_CODE}}",
        "updated_email": "{{DWM_OTP_EMAIL}}"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmAck" schema

  Scenario: Validate an OTP for a phone number update (general/website flow)
    # Requires a fresh DWM_OTP_CODE from "Request an OTP for a phone number update (general/website flow)".
    Given I clear the Authorization header
    And I compute a device token for device type "website" using "{{DEVICE_ID}}"
    When I send a POST request to "{{DIALER_URL}}/user/dwm/validate-otp-general/{{RESOURCE_PATH}}" with body:
      """
      {
        "device_type": "website",
        "device_id": "{{DEVICE_ID}}",
        "request_otp_type": "phone_number",
        "otp": "{{DWM_OTP_CODE}}",
        "updated_phone_number": "{{DWM_OTP_PHONE_NUMBER}}"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmAck" schema

  # ───────────────────────── Breach monitoring ─────────────────────────

  @smoke
  Scenario: Find all breaches across every monitored attribute type
    When I send a POST request to "{{DIALER_URL}}/user/dwm/userbreaches/{{RESOURCE_PATH}}" with body:
      """
      {
        "locale": "{{LOCALE}}",
        "device_type": "ios",
        "device_model": "{{DEVICE_MODEL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "app_version": "{{APP_VERSION}}",
        "limit": 20,
        "page": 1,
        "since": "-1",
        "breach_type": ["email", "phone_number", "credit_card", "national_id", "passport_number", "social_security_number"],
        "plan_type": "max"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmBreaches" schema

  @smoke
  Scenario: Find only resolved breaches from the last 90 days
    When I send a POST request to "{{DIALER_URL}}/user/dwm/userbreaches/{{RESOURCE_PATH}}" with body:
      """
      {
        "locale": "{{LOCALE}}",
        "device_type": "ios",
        "device_model": "{{DEVICE_MODEL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "app_version": "{{APP_VERSION}}",
        "since": "90",
        "breach_status": ["resolved"]
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmBreaches" schema

  @smoke
  Scenario: Resolve all breaches for the email attribute
    When I send a POST request to "{{DIALER_URL}}/user/dwm/breachresolveattribute/{{RESOURCE_PATH}}" with body:
      """
      {
        "device_type": "ios",
        "device_model": "{{DEVICE_MODEL}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "app_version": "{{APP_VERSION}}",
        "attribute": "email"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmAck" schema

  Scenario: Mark the most recent breach as viewed
    # Requires the test account to have at least one breach from the last 90
    # days -- fails at the capture step otherwise.
    When I send a POST request to "{{DIALER_URL}}/user/dwm/userbreaches/{{RESOURCE_PATH}}" with body:
      """
      {
        "locale": "{{LOCALE}}",
        "device_type": "ios",
        "device_model": "{{DEVICE_MODEL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "app_version": "{{APP_VERSION}}",
        "since": "90"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And I save the first breach document id for later requests
    When I send a POST request to "{{DIALER_URL}}/user/dwm/breachviewed/{{RESOURCE_PATH}}" with body:
      """
      {
        "locale": "{{LOCALE}}",
        "device_type": "ios",
        "device_model": "{{DEVICE_MODEL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "app_version": "{{APP_VERSION}}",
        "document_id": "{{BREACH_DOCUMENT_ID}}"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmAck" schema

  Scenario: Resolve the most recent breach
    # Requires the test account to have at least one breach from the last 90
    # days -- fails at the capture step otherwise.
    When I send a POST request to "{{DIALER_URL}}/user/dwm/userbreaches/{{RESOURCE_PATH}}" with body:
      """
      {
        "locale": "{{LOCALE}}",
        "device_type": "ios",
        "device_model": "{{DEVICE_MODEL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "app_version": "{{APP_VERSION}}",
        "since": "90"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And I save the first breach document id for later requests
    When I send a POST request to "{{DIALER_URL}}/user/dwm/breachresolve/{{RESOURCE_PATH}}" with body:
      """
      {
        "locale": "{{LOCALE}}",
        "device_type": "ios",
        "device_model": "{{DEVICE_MODEL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "app_version": "{{APP_VERSION}}",
        "document_id": "{{BREACH_DOCUMENT_ID}}"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmAck" schema

  @smoke
  Scenario: Get breach recommendation details
    When I send a GET request to "{{DIALER_URL}}/user/dwm/breachrecommendationdetails/{{RESOURCE_PATH}}" with query params:
      | device_type    | {{DEVICE_TYPE}}           |
      | device_id      | {{DEVICE_ID}}             |
      | app_version    | {{APP_VERSION}}           |
      | release_type   | {{RELEASE_TYPE}}          |
      | device_model   | {{DEVICE_MODEL}}          |
      | uuid           | {{FUSION_AUTH_USER_UUID}} |
      | recommendations| ii                        |
      | version        | v2                        |
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmBreachRecommendation" schema

  # ───────────────────────── Monitoring preferences ─────────────────────────

  @smoke
  Scenario: Get the user's monitoring preferences
    When I send a GET request to "{{DIALER_URL}}/user/dwm/userpreferences/{{RESOURCE_PATH}}" with query params:
      | device_type  | {{DEVICE_TYPE}}           |
      | device_id    | {{DEVICE_ID}}             |
      | app_version  | {{APP_VERSION}}           |
      | release_type | {{RELEASE_TYPE}}          |
      | device_model | {{DEVICE_MODEL}}          |
      | uuid         | {{FUSION_AUTH_USER_UUID}} |
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmUserPreferences" schema

  @smoke
  Scenario: Disable user monitoring
    When I send a POST request to "{{DIALER_URL}}/user/dwm/toggleusermonitoring/{{RESOURCE_PATH}}" with body:
      """
      {
        "locale": "{{LOCALE}}",
        "device_type": "{{DEVICE_TYPE}}",
        "device_model": "{{DEVICE_MODEL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "app_version": "{{APP_VERSION}}",
        "enable": false
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmAck" schema

  @smoke
  Scenario: Enable user monitoring
    When I send a POST request to "{{DIALER_URL}}/user/dwm/toggleusermonitoring/{{RESOURCE_PATH}}" with body:
      """
      {
        "locale": "{{LOCALE}}",
        "device_type": "{{DEVICE_TYPE}}",
        "device_model": "{{DEVICE_MODEL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "app_version": "{{APP_VERSION}}",
        "enable": true
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmAck" schema

  # ─────────────────────────── Notifications ───────────────────────────

  @smoke
  Scenario: Get user notifications
    When I send a POST request to "{{DIALER_URL}}/user/dwm/usernotifications/{{RESOURCE_PATH}}" with body:
      """
      {
        "locale": "{{LOCALE}}",
        "device_type": "ios",
        "device_model": "{{DEVICE_MODEL}}",
        "uuid": "{{FUSION_AUTH_USER_UUID}}",
        "release_type": "{{RELEASE_TYPE}}",
        "device_id": "{{DEVICE_ID}}",
        "app_version": "{{APP_VERSION}}"
      }
      """
    Then the response status should be 200
    And the response time should be under 5000ms
    And the response should match the "dwmNotifications" schema
