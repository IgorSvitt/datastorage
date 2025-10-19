# Итоговое задание по модулю 5

## Архитектура

Проект реализует архитектуру Data Vault для хранения данных о продажах:

![Схема базы данных](schema-db.png)

## 📁 Структура проекта

### Основные файлы

- **`config.py`** - Конфигурация 
  - Настройки подключения через переменные окружения
  - Схема базы данных: `store`

- **`load_data.py`** - Основной скрипт загрузки данных
  - Читает данные из CSV файла `data/sales.csv`
  - Генерирует хеш-ключи для Hub таблиц
  - Создает UUID для сущностей
  - Загружает данные в Hub, Link и Satellite таблицы

- **`init.sql`** - SQL скрипт создания схемы базы данных
  - Создание схемы `store`
  - Hub таблицы: H_SALES, H_CUSTOMER, H_PRODUCT, H_SHIPMENT
  - Link таблицы: LINK_SALE_CUSTOMER, LINK_SALE_PRODUCT, LINK_SALE_SHIPMENT
  - Satellite таблицы: S_CUSTOMER_DETAILS, S_PRODUCT_DETAILS, S_SHIPMENT_DETAILS, S_SALE_METRICS

### Данные

- **`data/sales.csv`** - Исходные данные о продажах
  - Содержит информацию о продажах, клиентах, продуктах и доставке
  - Колонки: Ship Mode, Segment, Country, City, State, Postal Code, Region, Category, Sub-Category, Sales, Quantity, Discount, Profit
  
## 🏗️ Архитектура Data Vault

### Hub таблицы
- **H_SALES** - Центральная таблица продаж
- **H_CUSTOMER** - Центральная таблица клиентов  
- **H_PRODUCT** - Центральная таблица продуктов
- **H_SHIPMENT** - Центральная таблица доставки

### Link таблицы
- **LINK_SALE_CUSTOMER** - Связь продаж с клиентами
- **LINK_SALE_PRODUCT** - Связь продаж с продуктами
- **LINK_SALE_SHIPMENT** - Связь продаж с доставкой

### Satellite таблицы
- **S_CUSTOMER_DETAILS** - Детали клиентов
- **S_PRODUCT_DETAILS** - Детали продуктов
- **S_SHIPMENT_DETAILS** - Детали доставки
- **S_SALE_METRICS** - Метрики продаж
