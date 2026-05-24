-- 既存のordersテーブルにstatusカラムを追加

ALTER TABLE orders ADD COLUMN status VARCHAR(20) DEFAULT 'Completed';
SET SQL_SAFE_UPDATES = 0;
-- 既存データの更新
UPDATE orders SET status = 'Completed';
DELIMITER //

CREATE PROCEDURE cancel_order(IN p_order_id INT)
BEGIN
    DECLARE v_product_id INT;
    DECLARE v_quantity INT;
    DECLARE v_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Lỗi hệ thống: Đã Rollback giao dịch.' AS message;
    END;

    START TRANSACTION;	
    -- Lấy thông tin đơn hàng và KHÓA DÒNG đó lại (FOR UPDATE) để tránh người khác thao tác cùng lúc
    SELECT product_id, quantity, status 
    INTO v_product_id, v_quantity, v_status
    FROM orders 
    WHERE id = p_order_id 
    FOR UPDATE;

    -- Kiểm tra điều kiện: Đơn hàng phải tồn tại VÀ chưa bị hủy
    IF v_product_id IS NOT NULL AND v_status != 'Cancelled' THEN
        
        -- Bước 1 & 2: Đổi trạng thái thành Đã hủy
        UPDATE orders 
        SET status = 'Cancelled' 
        WHERE id = p_order_id;
        
        -- Bước 3: Khôi phục lại số lượng tồn kho cho sản phẩm
        UPDATE products 
        SET stock = stock + v_quantity 
        WHERE id = v_product_id;
        
        COMMIT;
        SELECT 'Hủy đơn hàng thành công, đã hoàn trả tồn kho.' AS message;
        
    ELSE
        -- Nếu đơn hàng không tồn tại hoặc đã hủy rồi thì không làm gì cả
        ROLLBACK;
        SELECT 'Lỗi: Đơn hàng không hợp lệ hoặc đã bị hủy trước đó.' AS message;
    END IF;

END //

DELIMITER ;
-- Giả sử ID sản phẩm Laptop là 1, tồn kho ban đầu là 10.

-- 1. Tạo đơn hàng mới (Mua 2 Laptop)
CALL place_order(1, 2); 
-- (Lúc này kho còn 8, order_id mới sinh ra giả sử là ID = 1)

-- 2. Gọi thủ tục hủy đơn hàng số 1
CALL cancel_order(1);

-- 3. Kiểm tra lại kho (Kỳ vọng: Tồn kho quay về 10)
SELECT stock FROM products WHERE id = 1;

-- 4. Kiểm tra lại đơn hàng (Kỳ vọng: Trạng thái là 'Cancelled')
SELECT id, status FROM orders WHERE id = 1;

-- 5. Cố tình gọi hủy lần 2 cho cùng đơn hàng đó (Kỳ vọng: Báo lỗi, kho vẫn là 10)
CALL cancel_order(1);