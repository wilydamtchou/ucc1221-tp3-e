Feature: Transaction amount validation

  Scenario: Compliant amount
    Given a transaction amount of 5000
    When the compliance check is executed
    Then the transaction is accepted

  Scenario: Non-compliant amount
    Given a transaction amount of 20000
    When the compliance check is executed
    Then the transaction is rejected
