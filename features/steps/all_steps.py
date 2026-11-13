import time
import allure
from behave import given, when, then
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait
from selenium.common.exceptions import TimeoutException
from factories.card_factory import get_valid_card, get_invalid_card
from selenium.webdriver.common.keys import Keys

FIELD_LABELS = {
    "card_number": "Номер карты",
    "month": "Месяц",
    "year": "Год",
    "owner": "Владелец",
    "cvc": "CVC/CVV"
}

def _wait_value(driver, element, expected_clean, timeout=3):
    def check(d):
        val = d.execute_script("return arguments[0].value;", element) or ""
        return val.replace(" ", "") == expected_clean
    try:
        WebDriverWait(driver, timeout).until(check)
    except TimeoutException:
        actual = (driver.execute_script("return arguments[0].value;", element) or "").replace(" ", "")
        raise AssertionError(
            f"Ожидалось значение '{expected_clean}', но поле содержит '{actual}'."
        )

def _find_input_by_label(context, label_text):
    label_text = label_text.strip()

    if label_text in ("CVC/CVV", "CVC", "CVV"):
        xpath = (
            "//input[contains(@class, 'input__control') "
            "and @maxlength='3' and contains(@placeholder, '999')]"
        )
    else:
        xpath = (
            f"//span[contains(@class,'input__top') and normalize-space(.)='{label_text}']"
            "/ancestor::*[.//input[contains(@class,'input__control')]][1]"
            "//input[contains(@class,'input__control')]"
        )

    return context.wait.until(
        EC.element_to_be_clickable((By.XPATH, xpath)),
        message=f"Не найдено поле с подписью '{label_text}'"
    )

def _fill_field_by_label(context, field_key, value):
    label_text = FIELD_LABELS.get(field_key)
    if not label_text:
        raise Exception(f"Не знаю текст подписи для ключа: {field_key}")

    input_field = _find_input_by_label(context, label_text)

    input_field.click()
    input_field.send_keys(Keys.CONTROL + "a")
    input_field.send_keys(Keys.BACKSPACE)

    if value:
        input_field.send_keys(str(value))

    expected_clean = str(value).replace(" ", "")
    _wait_value(context.driver, input_field, expected_clean)

def _wait_for_notification(context, timeout=15):
    """Ждёт появления плашки уведомления (любой). Возвращает текст плашки."""
    locator = (By.CSS_SELECTOR, "div.notification_visible")

    try:
        popup = WebDriverWait(context.driver, timeout).until(
            EC.visibility_of_element_located(locator),
            message=f"Плашка уведомления не появилась за {timeout} секунд."
        )
    except TimeoutException:
        # Плашка не появилась — снимаем скриншот и прикрепляем к Allure
        scenario_name = context.scenario.name.replace(" ", "_").replace("'", "")
        screenshot_name = f"notification_missing_{scenario_name}.png"

        try:
            context.driver.save_screenshot(screenshot_name)
            allure.attach.file(
                screenshot_name,
                name="Скриншот: плашка не появилась",
                attachment_type=allure.attachment_type.PNG,
            )
        except Exception:
            pass  # не роняем тест из-за проблем с аттачем

        raise

    content = popup.find_element(By.CSS_SELECTOR, ".notification__content")

    WebDriverWait(context.driver, timeout).until(
        lambda d: content.text.strip() != "",
        message="Плашка появилась, но текст в ней так и не появился."
    )

    return content.text.strip()
@given('I open the shop page')
def step_open_page(context):
    driver = context.driver
    driver.get("http://localhost:8080/")
    context.wait.until(EC.presence_of_element_located((By.TAG_NAME, "body")))

@given('the database is clean')
def step_clean_database(context):
    """Очищает payment_entity перед проверкой БД."""
    cursor = context.db_conn.cursor()
    try:
        cursor.execute("DELETE FROM payment_entity")
        context.db_conn.commit()
    finally:
        cursor.close()

@given('the credit table is clean')
def step_clean_credit_table(context):
    """Очищает credit_request_entity перед проверкой БД."""
    cursor = context.db_conn.cursor()
    try:
        cursor.execute("DELETE FROM credit_request_entity")
        context.db_conn.commit()
        cursor.execute("SELECT COUNT(*) FROM credit_request_entity")
        remaining = cursor.fetchone()[0]
        assert remaining == 0, (
            f"После DELETE в credit_request_entity осталось {remaining} записей."
        )
    finally:
        cursor.close()

@when('I click the button "{button_text}"')
def step_click_button(context, button_text):
    xpath = f"//button[contains(normalize-space(.), '{button_text}')]"
    locator = (By.XPATH, xpath)

    btn = context.wait.until(
        EC.element_to_be_clickable(locator),
        message=f"Не удалось найти кликабельную кнопку с текстом '{button_text}'."
    )
    btn.click()


@when('I fill in card details with valid card')
def step_fill_valid_card(context):
    data = get_valid_card()
    for key, value in data.items():
        _fill_field_by_label(context, key, value)


@when('I fill in card details with invalid card')
def step_fill_invalid_card(context):
    data = get_invalid_card()
    for key, value in data.items():
        _fill_field_by_label(context, key, value)

@when('I clear the field "{label_text}"')
def step_clear_field(context, label_text):
    """Очищает поле, оставляя его пустым."""
    input_field = _find_input_by_label(context, label_text)
    input_field.click()
    input_field.send_keys(Keys.CONTROL + "a")
    input_field.send_keys(Keys.BACKSPACE)

    _wait_value(context.driver, input_field, "")

@when('I enter the value "{value}" into the field "{label_text}"')
def step_enter_value(context, value, label_text):
    """Вводит значение в поле (без предварительной очистки)."""
    input_field = _find_input_by_label(context, label_text)
    input_field.click()

    if value == "":
        raise ValueError(
            f"Пустое значение для поля '{label_text}' вводите через шаг I clear... "
        )

    input_field.send_keys(str(value))

@then('I should see the message "{expected_message}"')
def verify_success_message(context, expected_message):
    content_text = _wait_for_notification(context)

    if expected_message not in content_text:
        scenario_name = context.scenario.name.replace(" ", "_").replace("'", "")
        screenshot_name = f"note_mismatch_{scenario_name}.png"
        context.driver.save_screenshot(screenshot_name)
        allure.attach.file(
            screenshot_name,
            name="Скриншот при ошибке",
            attachment_type=allure.attachment_type.PNG
        )
        assert False, (
            f"Текст не совпадает. Ожидалось: '{expected_message}', а было: '{content_text}'. "
        )


@then('I should see validation error "{error_text}" under the "{field_name}" field')
def step_check_validation_error_under_field(context, error_text, field_name):
    wait = context.wait
    container_locator = (By.XPATH,
                         f"//span[contains(@class, 'input__top') and contains(text(), '{field_name}')]/ancestor::span[contains(@class, 'input')]")

    try:
        input_container = wait.until(EC.visibility_of_element_located(container_locator),
                                     message=f"Не удалось найти поле с заголовком '{field_name}'")
    except Exception:
        scenario_name = context.scenario.name.replace(" ", "_").replace("'", "")
        screenshot_name = f"validation_mismatch_{scenario_name}.png"
        context.driver.save_screenshot(screenshot_name)

        allure.attach.file(
            screenshot_name,
            name="Скриншот при ошибке",
            attachment_type=allure.attachment_type.PNG,
        )

        assert False, (
            f"Не удалось найти контейнер поля '{field_name}'. "
        )

    error_locator = (By.CSS_SELECTOR, ".input__sub")
    candidates = input_container.find_elements(*error_locator)

    for err in candidates:
        if err.is_displayed() and error_text in err.text:
            return

    scenario_name = context.scenario.name.replace(" ", "_").replace("'", "")
    screenshot_name = f"validation_mismatch_{scenario_name}.png"
    context.driver.save_screenshot(screenshot_name)
    allure.attach.file(
        screenshot_name,
        name="Скриншот при ошибке",
        attachment_type=allure.attachment_type.PNG,
    )
    assert False, (
        f"Ошибка не найдена под полем '{field_name}'. Ожидалось: '{error_text}'. "
    )


@then('There are an order with a status "{status}" in the database')
def verify_order_in_db(context, status):
    _wait_for_notification(context, timeout=15)

    conn = context.db_conn
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.execute("""
            SELECT id, status, created
            FROM payment_entity
            ORDER BY created DESC
            LIMIT 1
        """)
        row = cursor.fetchone()

        assert row is not None, (
            "Плашка появилась, но в payment_entity нет ни одного заказа. "
        )
        assert str(row["status"]) == status, (
            f"Статус не совпадает. Ожидалось: '{status}', а в БД: '{row['status']}'."
        )
    finally:
        cursor.close()

@then('There are a credit order with a status "{status}" in the database')
def verify_credit_order_in_db(context, status):
    _wait_for_notification(context, timeout=15)

    conn = context.db_conn
    cursor = conn.cursor(dictionary=True)

    def fetch_latest():
        conn.commit()
        cursor.execute("""
            SELECT id, status, created
            FROM credit_request_entity
            ORDER BY created DESC
            LIMIT 1
        """)
        return cursor.fetchone()

    try:
        row = fetch_latest()
        deadline = time.time() + 10
        attempts = 0
        while row is None and time.time() < deadline:
            attempts += 1
            time.sleep(0.5)
            row = fetch_latest()

        assert row is not None, (
            f"Плашка появилась, но заказ не записался в credit_request_entity "
        )
        assert str(row["status"]) == status, (
            f"Статус не совпадает. Ожидалось: '{status}', а в БД: '{row['status']}'."
        )
    finally:
        cursor.close()