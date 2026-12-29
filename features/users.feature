Feature: Users API
  # Reference example against a free public demo API (jsonplaceholder.typicode.com).
  # Keep this as a working pattern reference for new feature files.

  @smoke
  Scenario: Get a single user returns a valid schema
    When I send a GET request to "/users/1"
    Then the response status should be 200
    And the response should match the "user" schema
    And the JSON path "id" should equal "1"
    And the JSON path "email" should exist
    And the response time should be under 2000ms

  @smoke
  Scenario: Get all users returns a list where every item matches the schema
    When I send a GET request to "/users"
    Then the response status should be 200
    And the response time should be under 2000ms
    And every item in the response array should match the "user" schema

  @smoke
  Scenario: Getting a non-existent user returns 404
    When I send a GET request to "/users/99999"
    Then the response status should be 404
    And the response time should be under 2000ms

  @smoke
  Scenario: Create a new user
    When I send a POST request to "/users" with body:
      """
      {
        "name": "John Doe",
        "username": "johndoe",
        "email": "john.doe@example.com"
      }
      """
    Then the response status should be 201
    And the response time should be under 2000ms
    And the JSON path "name" should equal "John Doe"
    And the JSON path "email" should equal "john.doe@example.com"
    And the JSON path "id" should exist

  @smoke
  Scenario: Update an existing user
    When I send a PUT request to "/users/1" with body:
      """
      {
        "id": 1,
        "name": "Jane Doe Updated",
        "username": "janedoe",
        "email": "jane.updated@example.com"
      }
      """
    Then the response status should be 200
    And the response time should be under 2000ms
    And the JSON path "name" should equal "Jane Doe Updated"

  @smoke
  Scenario: Delete a user
    When I send a DELETE request to "/users/1"
    Then the response status should be 200
    And the response time should be under 2000ms

  @smoke
  Scenario Outline: Fetching multiple users by id all succeed
    When I send a GET request to "/users/<id>"
    Then the response status should be 200
    And the response time should be under 2000ms

    Examples:
      | id |
      | 1  |
      | 2  |
      | 3  |
      | 4  |
      | 5  |
