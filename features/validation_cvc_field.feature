Feature: Validation CVC/CVV field

  Scenario Outline: Valid CVC/CVV
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with valid card
    When I clear the field "CVC/CVV"
    When  I enter the value "<cvc_value>" into the field "CVC/CVV"
    When I click the button "Продолжить"
    Then I should see the message "Операция одобрена Банком"

    Examples:
      | payment_button_text | cvc_value |
      | Купить              | 000      |
      | Купить в кредит      | 000       |
      | Купить              | 999       |
      | Купить в кредит      | 999       |
      | Купить              | 1234       |
      | Купить в кредит      | 1234       |

Scenario Outline: Invalid CVC/CVV
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with valid card
    When I clear the field "CVC/CVV"
    When  I enter the value "<cvc_value>" into the field "CVC/CVV"
    When I click the button "Продолжить"
    Then I should see validation error "Неверный формат" under the "CVC/CVV" field

    Examples:
      | payment_button_text | cvc_value |
      | Купить              | 1         |
      | Купить в кредит      | 1         |
      | Купить              | 12        |
      | Купить в кредит      | 12        |
      | Купить              | abc       |
      | Купить в кредит      | abc       |
      | Купить              | a;$       |
      | Купить в кредит      | a;$       |

Scenario Outline: Empty CVC/CVV
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with valid card
    When I clear the field "CVC/CVV"
    When I click the button "Продолжить"
    Then I should see validation error "Неверный формат" under the "CVC/CVV" field

   Examples:
    | payment_button_text |
    | Купить              |
    | Купить в кредит     |