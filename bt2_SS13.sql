DROP DATABASE IF EXISTS RikkeiClinicDB2;
CREATE DATABASE RikkeiClinicDB2;
USE RikkeiClinicDB2;

CREATE TABLE Appointments (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending'
);

INSERT INTO Appointments VALUES
(104, 1, 101, '2026-06-10 08:30:00', 'Pending'),
(105, 2, 102, '2026-05-01 09:00:00', 'Completed'),
(106, 3, 101, '2026-05-02 10:00:00', 'Cancelled');

-- TRIGGER CŨ BỊ SAI LOGIC

DELIMITER //
CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- Logic sai:
    -- Kiểm tra NEW.status thay vì OLD.status
    IF NEW.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Khong duoc thay doi lich kham da hoan thanh';
    END IF;
END //
DELIMITER ;


-- TÁI HIỆN LỖI

-- Đây là cập nhật hợp lệ:
-- Pending -> Completed
-- Nhưng vẫn bị trigger chặn

UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;

-- GIẢI THÍCH

-- OLD.status:
-- Trạng thái cũ trước khi UPDATE
-- NEW.status:
-- Trạng thái mới sau khi UPDATE
-- Muốn kiểm tra lịch khám ĐÃ hoàn thành hay chưa
-- phải dùng OLD.status
-- vì cần biết dữ liệu cũ trong database trước khi bị sửa.

-- XÓA TRIGGER CŨ
DROP TRIGGER IF EXISTS PreventStatusRevert;

-- TẠO TRIGGER MỚI ĐÚNG LOGIC

DELIMITER //
CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- Nếu dữ liệu cũ đã Completed
    -- thì cấm mọi cập nhật
    IF OLD.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Khong duoc thay doi lich kham da Completed';
    END IF;
END //
DELIMITER ;

-- KIỂM THỬ

-- Hợp lệ: Pending -> Completed
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;

-- Kiểm tra kết quả
SELECT * FROM Appointments;

-- Không hợp lệ: Đã Completed mà còn sửa tiếp
UPDATE Appointments
SET status = 'Cancelled'
WHERE appointment_id = 104;

-- Sẽ báo lỗi:
-- Khong duoc thay doi lich kham da Completed