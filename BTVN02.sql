DELIMITER //

CREATE PROCEDURE TransferBed(IN p_patient_id INT, IN p_new_bed_id INT)
BEGIN
	-- Thao tác 1: Giải phóng giường cũ
	UPDATE Beds SET patient_id = NULL WHERE patient_id = p_patient_id;

	-- Thao tác 2: Gán giường mới
	UPDATE Beds SET patient_id = p_patient_id WHERE bed_id = p_new_bed_id;
END //

DELIMITER ;

-- Việc bệnh nhân bị mất giường vi phạm tính Atomicity vì cả hai bước chuyển giường phải thành công cùng lúc nếu không sẽ phải hoàn nguyên toàn bộ.

-- PHẦN B 
DROP PROCEDURE IF EXISTS TransferBed;

DELIMITER //

CREATE PROCEDURE TransferBed(
    IN p_patient_id INT,
    IN p_new_bed_id INT
)
BEGIN

    -- Nếu có lỗi thì rollback
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;

    -- Bước 1: Giải phóng giường cũ
    UPDATE Beds
    SET patient_id = NULL
    WHERE patient_id = p_patient_id;

    -- Giả lập lỗi hệ thống
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Loi: Mat ket noi may chu!';

    -- Bước 2: Gán giường mới
    UPDATE Beds
    SET patient_id = p_patient_id
    WHERE bed_id = p_new_bed_id;

    COMMIT;

END //

DELIMITER ;

SELECT * FROM Beds;

CALL TransferBed(1, 201);

SELECT * FROM Beds;
