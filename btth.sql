
-- PHẦN A: PHÂN TÍCH & THIẾT KẾ

-- 1. PHÂN TÍCH INPUT / OUTPUT
-- INPUT:
-- p_patient_id 
-- p_medicine_id  
-- p_quantity     
-- p_discount_code

-- OUTPUT:
-- p_message    

-- Sử dụng OUT parameter cho p_message
-- Vì:Procedure cần trả kết quả xử lý ra ngoài cho Backend / Frontend hiển thị.


-- 2. THIẾT KẾ LUỒNG XỬ LÝ
-- B1: Nhận dữ liệu đầu vào
--
-- B2: Kiểm tra tồn kho thuốc
--      -> Nếu không đủ:
--             Báo lỗi
--             Dừng xử lý
--
-- B3: Lấy đơn giá thuốc
--
-- B4: Tính thành tiền
--
-- B5: Kiểm tra mã giảm giá
--      -> NV-RIKKEI => giảm 50%
--      -> Mã khác hoặc NULL => giữ nguyên giá
-- B6: Trừ tồn kho thuốc
-- B7: Cộng tiền vào công nợ bệnh nhân
-- B8: Trả thông báo thành công

-- PHẦN B: TRIỂN KHAI CODE

DROP TABLE Medicines;
DROP TABLE Patient_Invoices;


CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    name VARCHAR(100),
    price DECIMAL(18,2),
    stock INT
);

CREATE TABLE Patient_Invoices (
    patient_id INT PRIMARY KEY,
    total_due DECIMAL(18,2)
);

INSERT INTO Medicines VALUES
(1, 'Panadol Extra', 5000, 100),
(2, 'Amoxicillin 500mg', 15000, 5);

INSERT INTO Patient_Invoices VALUES
(1, 0),
(2, 100000);

DROP PROCEDURE ProcessPrescription;

DELIMITER //

CREATE PROCEDURE ProcessPrescription(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    IN p_discount_code VARCHAR(50),
    OUT p_message VARCHAR(200)
)
BEGIN

    DECLARE v_price DECIMAL(18,2);
    DECLARE v_stock INT;
    DECLARE v_total DECIMAL(18,2);
    DECLARE v_final_amount DECIMAL(18,2);

    SELECT price, stock
    INTO v_price, v_stock
    FROM Medicines
    WHERE medicine_id = p_medicine_id;
    IF p_quantity > v_stock THEN

        SET p_message = 'Thất bại: Kho không đủ thuốc';

    ELSE
        SET v_total = p_quantity * v_price;

        IF p_discount_code = 'NV-RIKKEI' THEN

            SET v_final_amount = v_total * 0.5;

        ELSE
            SET v_final_amount = v_total;

        END IF;
        UPDATE Medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;
        UPDATE Patient_Invoices
        SET total_due = total_due + v_final_amount
        WHERE patient_id = p_patient_id;

        SET p_message = 'Thành công: Đã xử lý đơn thuốc';

    END IF;

END //

DELIMITER ;

-- KIỂM THỬ
CALL ProcessPrescription(1,1,2,NULL,@msg);
SELECT @msg;

CALL ProcessPrescription(1,1,4,'NV-RIKEI',@msg);
SELECT @msg;
CALL ProcessPrescription(1,2,10,NULL,@msg);
SELECT @msg;