CREATE TABLE transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT NOT NULL,                        
    amount DECIMAL(15, 2) NOT NULL,                 
    log_message VARCHAR(255),                    
    transaction_date DATETIME DEFAULT CURRENT_TIMESTAMP, 
    CONSTRAINT fk_account 
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);
DELIMITER //

CREATE PROCEDURE deposit_with_logging(
    IN p_account_id INT,
    IN p_amount DECIMAL(15, 2)
)
BEGIN
    -- Khai báo biến xử lý lỗi (Exception Handling)
	   DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK; -- Hủy bỏ toàn bộ thao tác nếu có lỗi xảy ra
        SELECT 'Transaction failed. Rolled back.' AS message;
    END;

    START TRANSACTION; -- Bắt đầu giao dịch
    -- Bước 1: Cập nhật số dư
    UPDATE accounts 
    SET balance = balance + p_amount 
    WHERE account_id = p_account_id;

    -- Bước 2: Ghi nhật ký giao dịch
    INSERT INTO transactions (account_id, amount, log_message, transaction_date)
    VALUES (p_account_id, p_amount, 'Nạp tiền vào tài khoản', NOW());

    COMMIT; -- Lưu thay đổi nếu mọi thứ suôn sẻ
END //

DELIMITER ;


