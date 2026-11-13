FROM openjdk:17-jdk-slim
WORKDIR /app

# Копируем твой готовый jar из корня проекта внутрь контейнера
COPY aqa-shop.jar /app/

# Запускаем приложение
CMD ["java", "-jar", "aqa-shop.jar"]
