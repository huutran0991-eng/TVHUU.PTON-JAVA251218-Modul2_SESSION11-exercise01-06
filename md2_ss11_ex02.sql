-- Tạo bảng accounts
CREATE TABLE accounts (
    id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    balance DECIMAL(15, 2) NOT NULL
);

-- Thêm tài khoản id = 2 với số dư 300,000 VNĐ
INSERT INTO accounts (id, customer_name, balance) VALUES
(2, 'Tran Thi B', 300000);
DELIMITER //

CREATE PROCEDURE withdraw_money(
    IN p_account_id INT, 
    IN p_amount DECIMAL(15,2)
)
BEGIN
    -- Khai báo biến lưu số dư hiện tại
    DECLARE current_balance DECIMAL(15,2);

    -- Bắt đầu giao dịch
    START TRANSACTION;

    -- 1. Thực hiện trừ tiền trước
    UPDATE accounts 
    SET balance = balance - p_amount 
    WHERE id = p_account_id;

    -- 2. Lấy số dư sau khi trừ để kiểm tra
    SELECT balance INTO current_balance 
    FROM accounts 
    WHERE id = p_account_id;

    -- 3. Kiểm tra điều kiện số dư
    IF current_balance < 0 THEN
        -- Nếu số dư âm -> Hoàn tác
        ROLLBACK;
        SELECT 'Số dư không đủ' AS Message;
    ELSE
        -- Nếu số dư hợp lệ -> Xác nhận
        COMMIT;
        SELECT 'Rút tiền thành công' AS Message;
    END IF;

END //

DELIMITER ;