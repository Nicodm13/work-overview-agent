Feature: Review service

  Scenario: Review returns evidence-based overview items
    When the review service reviews the selected mock evidence
    Then the review contains the titles "Archived chat record 15"
