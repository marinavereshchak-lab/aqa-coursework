Feature: Validation month field

  Scenario Outline: Empty month
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with valid card
    When I clear the field "Месяц"
    When I click the button "Продолжить"
    Then I should see validation error "Неверный формат" under the "Месяц" field

    Examples:
      | payment_button_text |
      | Купить              |
      | Купить в кредит     |

  Scenario Outline: Valid month
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with valid card
    When I clear the field "Месяц"
    When  I enter the value "<month_value>" into the field "Месяц"
    When I click the button "Продолжить"
    Then I should see the message "Операция одобрена Банком"

    Examples:
      | payment_button_text | month_value |
      | Купить              | 01       |
      | Купить в кредит     | 01       |
      | Купить              | 12       |
      | Купить в кредит     | 12       |
      | Купить              | 05       |
      | Купить в кредит     | 05       |

  Scenario Outline: Invalid month
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with valid card
    When I clear the field "Месяц"
    When  I enter the value "<month_value>" into the field "Месяц"
    When I click the button "Продолжить"
    Then I should see validation error "Неверно указан срок действия карты" under the "Месяц" field

    Examples:
      | payment_button_text | month_value |
      | Купить              | 00      |
      | Купить в кредит     | 00      |
      | Купить              | 13      |
      | Купить в кредит     | 13      |
      | Купить              | 99      |
      | Купить в кредит     | 99      |

  Scenario Outline: Invalid format in month
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with valid card
    When I clear the field "Месяц"
    When  I enter the value "<month_value>" into the field "Месяц"
    When I click the button "Продолжить"
    Then I should see validation error "Неверный формат" under the "Месяц" field

    Examples:
      | payment_button_text | month_value |
      | Купить              | ab      |
      | Купить в кредит     | ab      |
      | Купить              | ;$      |
      | Купить в кредит     | ;$      |
      | Купить              | 1       |
      | Купить в кредит     | 1       |

  Scenario Outline: Past month
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with valid card
    When I clear the field "Месяц"
    When  I enter the value "<month_value>" into the field "Месяц"
    When I clear the field "Год"
    When  I enter the value "<year_value>" into the field "Год"
    When I click the button "Продолжить"
    Then I should see validation error "Неверно указан срок действия карты" under the "Месяц" field

    Examples:
      | payment_button_text | month_value |year_value|
      | Купить              | 10      |        26    |
      | Купить в кредит      | 10       |      26    |

