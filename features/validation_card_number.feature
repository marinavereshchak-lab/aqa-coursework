Feature: Validation card number

  Scenario Outline: Empty card number
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with valid card
    When I clear the field "Номер карты"
    When  I click the button "Продолжить"
    Then I should see validation error "Неверный формат" under the "Номер карты" field

    Examples:
      | payment_button_text |
      | Купить              |
      | Купить в кредит     |

  Scenario Outline: Inalid card number
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with valid card
    When I clear the field "Номер карты"
    When I enter the value "<card_number_value>" into the field "Номер карты"
    When I click the button "Продолжить"
    Then I should see validation error "Неверный формат" under the "Номер карты" field

    Examples:
      | payment_button_text | card_number_value |
      | Купить              | 444444444444444       |
      | Купить в кредит     | 444444444444444       |
      | Купить              | 4       |
      | Купить в кредит     | 4     |
      | Купить              | 12       |
      | Купить в кредит     | 12   |
      | Купить              | $!       |
      | Купить в кредит     | $!   |


