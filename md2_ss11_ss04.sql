DELIMITER //

CREATE PROCEDURE transfer_money(
    IN p_sender_id INT,
    IN p_receiver_id INT,
    IN p_amount DECIMAL(15, 2)
)
BEGIN
    DECLARE v_sender_balance DECIMAL(15, 2);

    -- 例外処理：エラー発生時は全てロールバック
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Transaction failed: Rollback executed.' AS message;
    END;

    START TRANSACTION;

    -- 送金元の残高確認
    SELECT balance INTO v_sender_balance 
    FROM accounts WHERE account_id = p_sender_id FOR UPDATE;

    IF v_sender_balance >= p_amount THEN
        -- 送金元から減額
        UPDATE accounts SET balance = balance - p_amount WHERE account_id = p_sender_id;
        -- 送金先へ加算
        UPDATE accounts SET balance = balance + p_amount WHERE account_id = p_receiver_id;
        
        COMMIT;
        SELECT 'Transfer success' AS message;
    ELSE
        -- 残高不足
        ROLLBACK;
        SELECT 'Insufficient balance' AS message;
    END IF;
END //

DELIMITER ;
-- 1. 手順の呼び出し (Calling the procedure)
CALL transfer_money(4, 5, 300000);

-- 2. 結果の確認 (Verifying the results)
-- ID 4 (送信元) と ID 5 (受信先) の残高を確認する
SELECT account_id, balance 
FROM accounts 
WHERE account_id IN (4, 5);