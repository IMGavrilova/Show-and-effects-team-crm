-- cities Города

CREATE TABLE cities ( --создание таблицы со списком городов
id INTEGER PRIMARY KEY, --id - первичный ключ
name TEXT NOT NULL, --название населенного пункта, не пустое
cost INTEGER NOT NULL --поле со стоимостью доставки, не пустое
);


-- component_types Типы составляющих для заказа

CREATE TABLE component_types (
id INTEGER PRIMARY KEY,
type_name TEXT NOT NULL UNIQUE, --тип 
is_comsumable BOOLEAN DEFAULT 0 --1=расходник, 0=инструмент
);


-- employees Работники

CREATE TABLE employees (
id INTEGER PRIMARY KEY,
name TEXT NOT NULL --имя
, phone_number TEXT); --номер телефона


-- people Контактные лица

CREATE TABLE people ( --создание таблицы со списком контактных лиц/заказчиков
id INTEGER PRIMARY KEY, --id - первичный ключ
name TEXT, --имя
phone_number TEXT NOT NULL, --номер телефона, не пустое
comment TEXT --поле комментария
);


-- positions Должности/навыки работников

CREATE TABLE positions (
id INTEGER PRIMARY KEY,
position TEXT NOT NULL UNIQUE); --название должности


-- services Услуги

CREATE TABLE services (
id INTEGER PRIMARY KEY,
name TEXT NOT NULL, --название
price INTEGER NOT NULL CHECK (price>=0) --цена >= 0
);


-- statuses Статусы заказов

CREATE TABLE statuses (
id INTEGER PRIMARY KEY,
status_name TEXT NOT NULL UNIQUE, --наззвание статуса
description TEXT, --описание
is_final BOOLEAN DEFAULT 0 --завершающий статус (done,cancelled)
);


-- components Составляющие для заказов

CREATE TABLE components (
id INTEGER PRIMARY KEY,
name TEXT NOT NULL, --название
cost_price INTEGER NOT NULL CHECK (cost_price>=0), --себестоимость
type_id INTEGER REFERENCES component_types(id), --тип составляющего
stock_quantity INTEGER DEFAULT 0, --количество в наличии
min_stock INTEGER DEFAULT 10); --минимальное количество


-- employee_positions Таблица-связка между работниками и должностями/навыками

CREATE TABLE employee_positions ( 
   id INTEGER PRIMARY KEY,
   position_id INTEGER NOT NULL, --id работника
   employee_id INTEGER NOT NULL, --id должности/навыка
   FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE,
   FOREIGN KEY (position_id) REFERENCES positions(id) ON DELETE CASCADE,
   UNIQUE (employee_id, position_id)
);


-- employees_cars Машины у работников

CREATE TABLE employees_cars (
id INTEGER PRIMARY KEY,
lisence_plate TEXT NOT NULL, --номер машины
employee_id INTEGER NOT NULL, --id работника
FOREIGN KEY (employee_id) REFERENCES employees(id)
);


-- locations Локации/площадки

CREATE TABLE locations ( --создание таблицы со списком площадок
id INTEGER PRIMARY KEY, --id - первичный ключ
name_location TEXT NOT NULL, --название площадки, не пустое
address TEXT NOT NULL, --адрес, не пустое
comment TEXT, --поле комментария
id_city INTEGER NOT NULL, --id города
FOREIGN KEY (id_city) REFERENCES cities(id)
);


-- orders Заказы

CREATE TABLE orders (
id INTEGER PRIMARY KEY,
comment TEXT, --комментаций
date DATE, --время
time TIME, --дата
sum INTEGER, --сумма заказа
location_id INTEGER --id локации
REFERENCES locations(id), contact_id INTEGER
REFERENCES people(id), status_id INTEGER REFERENCES statuses(id));


-- orders_employees Связь между заказами и работниками

CREATE TABLE orders_employees (
   id INTEGER PRIMARY KEY,
   order_id INTEGER NOT NULL, --id заказа
   employee_id INTEGER NOT NULL, --id работника
   FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE,
   FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
   UNIQUE (employee_id, order_id)
);


-- orders_services Связь между заказами и услугами

CREATE TABLE orders_services (
id INTEGER PRIMARY KEY,
order_id INTEGER NOT NULL, --id заказа
service_id INTEGER NOT NULL, --id услуги
quantity INTEGER NOT NULL DEFAULT 1 CHECK (quantity>0), --количество конкретной услуги в заказе
FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE,
UNIQUE (order_id, service_id) --защита от дублирования
);


-- services_components Компоненты/составляющие для услуги

CREATE TABLE services_components (
id INTEGER PRIMARY KEY,
service_id INTEGER NOT NULL, --id услуги
component_id INTEGER NOT NULL, --id компонента
quantity INTEGER NOT NULL DEFAULT 1 CHECK (quantity>0), --количество конкретного компонента в услуге
FOREIGN KEY (component_id) REFERENCES components(id) ON DELETE CASCADE,
FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE,
UNIQUE (component_id, service_id) --защита от дублирования
);


-- component_usage_log Логи использования компонентов заказа (в разработке)

CREATE TABLE component_usage_log (
id INTEGER PRIMARY KEY,
component_id INTEGER NOT NULL,
order_id INTEGER NOT NULL,
quantity_used INTEGER NOT NULL, --сколько использовано
usage_type TEXT CHECK(usage_type IN ("reserve","consume","return")), --вид использования
usage_date TIMESTAMP DEFAULT datetime('now'), --дата и время 
FOREIGN KEY (component_id) REFERENCES components(id),
FOREIGN KEY (order_id) REFERENCES orders(id)
);