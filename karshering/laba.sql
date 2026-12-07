-- Создание таблицы Моделей
CREATE TABLE MODEL (
    model_id SERIAL PRIMARY KEY,
    model_name VARCHAR(50) NOT NULL
);

-- Создание таблицы Статусов
CREATE TABLE STATUS (
    status_id SERIAL PRIMARY KEY,
    status_name VARCHAR(30) NOT NULL
);

-- Создание таблицы Клиентов
CREATE TABLE "USER" (
    user_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone_num VARCHAR(16) NOT NULL
);

-- Создание таблицы Машин
CREATE TABLE CAR (
    car_id SERIAL PRIMARY KEY,
    car_num VARCHAR(10) NOT NULL,
    model_id INT NOT NULL,
    status_id INT NOT NULL,
    FOREIGN KEY (model_id) REFERENCES MODEL(model_id),
    FOREIGN KEY (status_id) REFERENCES STATUS(status_id)
);

-- Создание таблицы Страховок
CREATE TABLE INSURANCE (
    insurance_id SERIAL PRIMARY KEY,
    car_id INT NOT NULL,
    policy_number VARCHAR(30) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    FOREIGN KEY (car_id) REFERENCES CAR(car_id)
);

-- Создание таблицы Аренд
CREATE TABLE RENTAL (
    rental_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL,
    car_id INT NOT NULL,
    start_time TIMESTAMP NULL,
    end_time TIMESTAMP NULL,
    FOREIGN KEY (user_id) REFERENCES "USER"(user_id),
    FOREIGN KEY (car_id) REFERENCES CAR(car_id)
);

-- Создание таблицы Оплат
CREATE TABLE PAYMENT (
    payment_id SERIAL PRIMARY KEY,
    rental_id INT NOT NULL,
    summa DECIMAL(10, 2) NOT NULL,
    payment_date TIMESTAMP NOT NULL,
    FOREIGN KEY (rental_id) REFERENCES RENTAL(rental_id)
);

-- Наполнение таблиц данными
INSERT INTO MODEL (model_name) VALUES
('Kia Rio'),
('Hyundai Solaris'),
('Volkswagen Polo');

INSERT INTO STATUS (status_name) VALUES
('Свободна'),
('В аренде'),
('На ремонте');

INSERT INTO "USER" (full_name, phone_num) VALUES
('Иванов Иван Иванович', '+79001112233'),
('Петрова Анна Сергеевна', '+79004445566'),
('Сидоров Алексей Петрович', '+79007778899');

INSERT INTO CAR (car_num, model_id, status_id) VALUES
('А111АА86', 1, 1),
('В222ВВ86', 2, 2),
('С333СС86', 3, 1);

INSERT INTO INSURANCE (car_id, policy_number, start_date, end_date) VALUES
(1, 'ХХХ 000111222', '2025-12-20', '2026-12-20'),
(2, 'ХХХ 000333444', '2026-01-15', '2027-01-15'),
(3, 'ХХХ 000555666', '2026-06-01', '2027-06-01');

INSERT INTO RENTAL (user_id, car_id, start_time, end_time) VALUES
(1, 1, '2026-12-01 10:00:00', '2026-12-01 10:30:00'),
(1, 1, '2026-12-02 14:00:00', '2026-12-02 15:00:00'),
(2, 2, '2026-12-03 09:00:00', '2026-12-03 14:00:00'),
(2, 1, '2026-12-05 18:00:00', '2026-12-05 18:45:00'),
(3, 3, '2026-12-07 12:00:00', NULL);

INSERT INTO PAYMENT (rental_id, summa, payment_date) VALUES
(1, 350.00,  '2026-12-01 10:31:00'),
(2, 600.00,  '2026-12-02 15:01:00'),
(3, 2500.00, '2026-12-03 14:02:00'),
(4, 450.00,  '2026-12-05 18:46:00');


--ЗАДАНИЯ
--Найти машину, которую чаще всего арендуют
SELECT
    c.car_num,
    m.model_name,
    COUNT(r.rental_id) AS rent_count
FROM CAR c
JOIN MODEL m ON c.model_id = m.model_id
JOIN RENTAL r ON c.car_id = r.car_id
GROUP BY c.car_num, m.model_name
ORDER BY rent_count DESC
LIMIT 1;
--Найти самую длинную по времени аренду
SELECT
    rental_id,
    user_id,
    car_id,
    start_time,
    end_time,
    (end_time - start_time)::TEXT AS duration
FROM RENTAL
WHERE (end_time - start_time) = (
    SELECT MAX(end_time - start_time)
    FROM RENTAL
    WHERE end_time IS NOT NULL
);

--Посчитать выручку за текущий месяц
SELECT
    SUM(summa) AS monthly_revenue
FROM PAYMENT
WHERE DATE_TRUNC('month', payment_date) = DATE_TRUNC('month', CURRENT_DATE);

--Найти машины, у которых страховка закончится в ближайшие 2 месяца
SELECT
    c.car_num,
    m.model_name,
    i.policy_number,
    i.end_date
FROM CAR c
JOIN MODEL m ON c.model_id = m.model_id
JOIN INSURANCE i ON c.car_id = i.car_id
WHERE i.end_date BETWEEN CURRENT_DATE AND (CURRENT_DATE + INTERVAL '2 months');

--Найти людей, которые арендовали машину 2 и более раз
SELECT
    u.full_name,
    COUNT(r.rental_id) AS trips_count
FROM "USER" u
JOIN RENTAL r ON u.user_id = r.user_id
GROUP BY u.full_name
HAVING COUNT(r.rental_id) >= 2;
