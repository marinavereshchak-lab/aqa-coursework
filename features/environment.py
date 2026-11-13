
import mysql.connector

from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.support.ui import WebDriverWait


def before_all(context):
    options = Options()

    context.driver = webdriver.Chrome(options=options)

    context.wait = WebDriverWait(context.driver, 15)


    db_config = {
        "host": "localhost",
        "port": 3306,
        "user": "app",
        "password": "pass",
        "database": "app"
    }
    try:
        context.db_conn = mysql.connector.connect(**db_config)

    except Exception as e:

        raise e

def after_all(context):
    if hasattr(context, "driver"):
        context.driver.quit()
        print("✅ Браузер закрыт")


