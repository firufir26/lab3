-- 1. Нарушение ссылочной целостности данных: отключаем внешний ключ и добавляем тестовые записи без пары
ALTER TABLE mail_reception DROP CONSTRAINT mail_reception_track_number_fkey;

INSERT INTO correspondence (track_number, mail_type_code, weight, length, width, height, sender_code, stamps_amount)
VALUES ('55555555555555', 1, 200.0, 20.0, 15.0, 3.0, 110, 60.00)
ON CONFLICT (track_number) DO NOTHING;

INSERT INTO mail_reception (post_office_code, track_number, reception_datetime, declared_value, total_cost, is_paid, dispatch_datetime)
VALUES (101000, '99999999999999', '2026-11-29 10:00:00', 500.00, 150.00, TRUE, '2026-11-30 12:00:00');

-- 2. Вариант 26 (пункт 1): Вывести на экран информацию о корреспонденции и её приёме почтовыми отделениями при условии, что если корреспонденция не поступала ни на одно почтовое отделение, оставить пустое поле (LEFT JOIN).
SELECT c.*, mr.reception_id, mr.post_office_code, mr.reception_datetime, mr.declared_value, mr.total_cost, mr.is_paid, mr.dispatch_datetime
FROM correspondence c
LEFT JOIN mail_reception mr ON c.track_number = mr.track_number;

-- 3. Вариант 26 (пункт 2): Вывести на экран информацию о корреспонденции и её приёме почтовыми отделениями при условии, что если почтовое отделение принимало незарегистрированную корреспонденцию, оставить пустое поле (RIGHT JOIN).
SELECT c.*, mr.reception_id, mr.post_office_code, mr.reception_datetime, mr.declared_value, mr.total_cost, mr.is_paid, mr.dispatch_datetime
FROM correspondence c
RIGHT JOIN mail_reception mr ON c.track_number = mr.track_number;

-- 4. Запрос, выявляющий нарушение ссылочной целостности данных (выводит записи из приема, для которых нет корреспонденции в главной таблице).
SELECT mr.*
FROM mail_reception mr
LEFT JOIN correspondence c ON mr.track_number = c.track_number
WHERE c.track_number IS NULL;

-- 5. Восстановление ссылочной целостности данных: удаляем некорректную запись и возвращаем внешний ключ.
DELETE FROM mail_reception WHERE track_number = '99999999999999';

ALTER TABLE mail_reception
ADD CONSTRAINT mail_reception_track_number_fkey
FOREIGN KEY (track_number) REFERENCES correspondence(track_number)
ON DELETE CASCADE ON UPDATE CASCADE;
