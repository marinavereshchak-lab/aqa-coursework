Feature: Validation year field

  Scenario Outline: Empty year
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with valid card
    When I clear the field "Год"
    When I click the button "Продолжить"
    Then I should see validation error "Неверный формат" under the "Год" field

    Examples:
      | payment_button_text |
      | Купить              |
      | Купить в кредит     |

  Scenario Outline: Valid year
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with valid card
    When I clear the field "Год"
    When  I enter the value "<year_value>" into the field "Год"
    When I click the button "Продолжить"
    Then I should see the message "Операция одобрена Банком"

    Examples:
      | payment_button_text | year_value |
      | Купить              | 26       |
      | Купить в кредит     | 26       |
      | Купить              | 27       |
      | Купить в кредит     | 27       |
      | Купить              | 31       |
      | Купить в кредит     | 31       |

  Scenario Outline: Invalid year
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with valid card
    When I clear the field "Год"
    When  I enter the value "<year_value>" into the field "Год"
    When I click the button "Продолжить"
    Then I should see validation error "Неверно указан срок действия карты" under the "Год" field

    Examples:
      | payment_button_text | year_value |
      | Купить              | 32      |
      | Купить в кредит     | 32      |
      | Купить              | 33      |
      | Купить в кредит     | 33      |
      | Купить              | 99      |
      | Купить в кредит     | 99      |


  Scenario Outline: Past year
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with valid card
    When I clear the field "Год"
    When  I enter the value "<year_value>" into the field "Год"
    When I click the button "Продолжить"
    Then I should see validation error "Истёк срок действия карты" under the "Год" field

    Examples:
      | payment_button_text | year_value |
      | Купить              | 25      |
      | Купить в кредит     | 25      |
      | Купить              | 24      |
      | Купить в кредит     | 24      |
      | Купить              | 00      |
      | Купить в кредит     | 00      |

  Scenario Outline: Invalid format in year
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with valid card
    When I clear the field "Год"
    When  I enter the value "<year_value>" into the field "Год"
    When I click the button "Продолжить"
    Then I should see validation error "Неверный формат" under the "Год" field

    Examples:
      | payment_button_text | year_value |
      | Купить              | 0      |
      | Купить в кредит     | 0      |
      | Купить              | 1      |
      | Купить в кредит     | 1      |
      | Купить              | ab      |
      | Купить в кредит     | ab      |
      | Купить              | :$      |
      | Купить в кредит     | :$      |