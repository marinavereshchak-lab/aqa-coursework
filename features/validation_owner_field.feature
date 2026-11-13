Feature: Validation owner name field

  Scenario Outline: Empty owner name
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with valid card
    When I clear the field "Владелец"
    When I click the button "Продолжить"
    Then I should see validation error "Поле обязательно для заполнения" under the "Владелец" field

    Examples:
      | payment_button_text |
      | Купить              |
      | Купить в кредит     |


  Scenario Outline: Valid owner name
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with valid card
    When I clear the field "Владелец"
    When I enter the value "<owner_value>" into the field "Владелец"
    When I click the button "Продолжить"
    Then I should see the message "Операция одобрена Банком"

    Examples:
      | payment_button_text | owner_value |
      | Купить              | Petrov       |
      | Купить в кредит     | Petrov       |
      | Купить              | Пётр       |
      | Купить в кредит     | Пётр     |
      | Купить              | Иван Петрович       |
      | Купить в кредит     | Иван Петрович       |
      | Купить              | Ф      |
      | Купить в кредит     | Ф      |
      | Купить              | Фа   |
      | Купить в кредит     | фа     |
      | Купить              | сан-жоли   |
      | Купить в кредит     | сан-жоли     |
      | Купить              | D`Artanyan    |
      | Купить в кредит     | D`Artanyan     |

  Scenario Outline: Invalid owner name
    Given I open the shop page
    When I click the button "<payment_button_text>"
    When I fill in card details with valid card
    When I clear the field "Владелец"
    When I enter the value "<owner_value>" into the field "Владелец"
    When I click the button "Продолжить"
    Then I should see validation error "Поле обязательно для заполнения" under the "Владелец" field

    Examples:
    | payment_button_text | owner_value |
      | Купить              | 123       |
      | Купить в кредит     | 123       |
      | Купить              | $%       |
      | Купить в кредит     | $%      |

