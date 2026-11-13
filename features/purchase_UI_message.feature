Feature: Purchase — UI message

   Scenario Outline: I buy the tour by accepted card
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with valid card
    When  I click the button "Продолжить"
    Then I should see the message "Операция одобрена Банком"
#    Then There are an order with a status "APPROVED" in the database

    Examples:
      | payment_button_text |
      | Купить              |
      | Купить в кредит     |

  Scenario Outline: I try to buy the tour with a declined card
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with invalid card
    When  I click the button "Продолжить"
    Then I should see the message "Ошибка! Банк отказал в проведении операции."

    Examples:
      | payment_button_text |
      | Купить              |
      | Купить в кредит     |

