-- Phần A: Phân tích lỗi
-- 1. Câu lệnh UPDATE để tái hiện lỗi
UPDATE Appointments
SET appointment_date = '2025-01-10 08:00:00'
WHERE appointment_id = 104;
-- Lệnh trên sẽ dời lịch khám của bệnh nhân về quá khứ.
-- 2. Giải thích lỗi
-- OLD.appointment_date là ngày khám cũ đang tồn tại trước khi UPDATE.
-- NEW.appointment_date là ngày khám mới mà người dùng muốn cập nhật.
-- Trigger cũ đã so sánh NOW() với OLD.appointment_date nên nó chỉ kiểm tra lịch cũ có ở quá khứ hay không. Trong khi điều cần kiểm tra thực sự là giá trị mới (NEW.appointment_date). Vì vậy hệ thống vẫn cho phép cập nhật lịch khám về quá khứ.

-- Phần B: Sửa chữa mã nguồn
-- 1. Xóa trigger cũ
DROP TRIGGER IF EXISTS PreventPastAppointments;
-- 2. Tạo lại trigger đúng logic
DELIMITER $$

CREATE TRIGGER PreventPastAppointments
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- Kiểm tra ngày khám mới có nhỏ hơn thời gian hiện tại không
    IF NEW.appointment_date < NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Khong duoc doi lich kham ve qua khu';
    END IF;
END $$

DELIMITER ;
-- Kiểm thử sau khi sửa
-- Test lỗi phải bị chặn
UPDATE Appointments
SET appointment_date = '2025-01-10 08:00:00'
WHERE appointment_id = 104;

-- Kết quả:

-- ERROR 1644 (45000): Khong duoc doi lich kham ve qua khu
-- Test cập nhật hợp lệ
UPDATE Appointments
SET appointment_date = '2026-07-15 09:00:00'
WHERE appointment_id = 104;

-- Lệnh này sẽ được phép thực hiện vì ngày khám mới nằm trong tương lai.