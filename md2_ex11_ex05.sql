-- 1. 商品テーブル (Products Table)
CREATE TABLE IF NOT EXISTS products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

-- 2. 注文テーブル (Orders Table)
CREATE TABLE IF NOT EXISTS orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    total_price DECIMAL(10, 2) NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_product FOREIGN KEY (product_id) REFERENCES products(id)
);

-- 3. 初期データの投入 (Insert Sample Data)
INSERT INTO products (product_name, price, stock) 
VALUES ('Laptop Gaming', 20000000.00, 10);
DELIMITER //

CREATE PROCEDURE place_order(
    IN p_product_id INT,
    IN p_quantity INT
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10, 2);

    -- エラーハンドリング：何らかのSQLエラーで即座にロールバック
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Order failed due to system error.' AS message;
    END;

    START TRANSACTION;

    -- 在庫と単価の取得（FOR UPDATEでロックをかける）
    SELECT stock, price INTO v_stock, v_price 
    FROM products WHERE id = p_product_id FOR UPDATE;

    IF v_stock >= p_quantity THEN
        -- 在庫の更新
        UPDATE products SET stock = stock - p_quantity WHERE id = p_product_id;
        
        -- 注文の登録
        INSERT INTO orders (product_id, quantity, total_price, order_date)
        VALUES (p_product_id, p_quantity, v_price * p_quantity, NOW());
	
        COMMIT;
        SELECT 'Order successful' AS message;
    ELSE
        -- 在庫不足の場合はロールバック
        ROLLBACK;
        SELECT 'Insufficient stock' AS message;
    END IF;
END //

DELIMITER ;
-- 2台購入（在庫 10 -> 8）
CALL place_order(1, 2);

CALL place_order(1, 20);

-- 結果確認
SELECT stock FROM products WHERE id = 1; -- 期待値: 8
SELECT * FROM orders; -- データが1件挿入されていること
