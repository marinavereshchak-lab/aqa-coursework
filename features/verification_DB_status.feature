Feature: Verification DB order status by debit card


  Scenario: Approved payment is saved in DB
    Given I open the shop page
    And the database is clean
    When I click the button "Купить"
    When I fill in card details with valid card
    When I click the button "Продолжить"
    Then There are an order with a status "APPROVED" in the database



  Scenario: Declined payment is saved in DB
    Given I open the shop page
    And the database is clean
    When I click the button "Купить"
    When I fill in card details with invalid card
    When I click the button "Продолжить"
    Then There are an order with a status "DECLINED" in the database

