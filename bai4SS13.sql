-- Cần tạo 2 Trigger:

-- Trigger	Sự kiện
-- BEFORE INSERT	kiểm tra khi thêm lịch mới
-- BEFORE UPDATE	kiểm tra khi dời lịch cũ

-- Logic chống Double-booking
-- Điều kiện bị xem là trùng lịch
-- Cùng doctor_id
-- Cùng appointment_date
-- Và lịch cũ KHÔNG phải 'Cancelled'


-- Ngoại lệ 1
-- Các lịch:
-- status = 'Cancelled'
-- được xem là giờ trống.
-- Nên trong WHERE phải có:
-- status <> 'Cancelled'

-- Ngoại lệ 2
-- Khi UPDATE chính nó:
-- Ví dụ:
-- UPDATE Appointments
-- SET status = 'Completed'
-- WHERE appointment_id = 104;
-- Nếu không loại trừ chính nó thì trigger sẽ thấy:
-- đã tồn tại lịch này rồi và báo trùng với chính nó.
-- Nên trong UPDATE trigger phải thêm:
-- appointment_id <> OLD.appointment_id

-- kiem tra insert
DELIMITER //

CREATE TRIGGER PreventDoubleBooking_Insert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN

    IF EXISTS (
        SELECT 1
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
          AND appointment_date = NEW.appointment_date
          AND status <> 'Cancelled'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';

    END IF;

END //

DELIMITER ;

-- ktra update
DELIMITER //

CREATE TRIGGER PreventDoubleBooking_Update
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN

    IF EXISTS (
        SELECT 1
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
          AND appointment_date = NEW.appointment_date
          AND status <> 'Cancelled'
          AND appointment_id <> OLD.appointment_id
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';

    END IF;

END //

DELIMITER ;

-- th1
INSERT INTO Appointments (
    appointment_id,
    patient_id,
    doctor_id,
    appointment_date,
    status
)
VALUES (
    200,
    1,
    101,
    '2026-06-11 09:00:00',
    'Pending'
);
-- th2
INSERT INTO Appointments (
    appointment_id,
    patient_id,
    doctor_id,
    appointment_date,
    status
)
VALUES (
    201,
    2,
    101,
    '2026-06-10 08:30:00',
    'Pending'
);

-- th3
INSERT INTO Appointments
VALUES (
    202,
    1,
    102,
    '2026-07-01 10:00:00',
    'Cancelled'
);

INSERT INTO Appointments (
    appointment_id,
    patient_id,
    doctor_id,
    appointment_date,
    status
)
VALUES (
    203,
    2,
    102,
    '2026-07-01 10:00:00',
    'Pending'
);

-- th4 
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;