USE online_shop;

ALTER TABLE orders
ADD COLUMN status VARCHAR(20) DEFAULT 'Completed';

UPDATE orders
SET status = 'Completed'
WHERE id > 0;

DELIMITER $$

CREATE PROCEDURE cancel_order(
    IN p_order_id INT
)
BEGIN
    DECLARE v_product_id INT;
    DECLARE v_quantity INT;
    DECLARE v_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Hủy đơn hàng thất bại: Đã xảy ra lỗi hệ thống!' AS message;
    END;

    SELECT product_id, quantity, status
    INTO v_product_id, v_quantity, v_status
    FROM orders
    WHERE id = p_order_id;

    IF v_status IS NULL THEN
        SELECT 'Hủy đơn hàng thất bại: Đơn hàng không tồn tại!' AS message;
    ELSEIF v_status = 'Cancelled' THEN
        SELECT 'Hủy đơn hàng thất bại: Đơn hàng đã bị hủy trước đó!' AS message;
    ELSE
        START TRANSACTION;

        UPDATE orders
        SET status = 'Cancelled'
        WHERE id = p_order_id;

        UPDATE products
        SET stock = stock + v_quantity
        WHERE id = v_product_id;

        COMMIT;
        SELECT 'Hủy đơn hàng thành công! Đã hoàn tồn kho.' AS message;
    END IF;
END $$

DELIMITER ;

CALL place_order(1, 3);

SELECT * FROM products WHERE id = 1;
SELECT * FROM orders;

SET @order_id = (SELECT MAX(id) FROM orders);
CALL cancel_order(@order_id);

SELECT * FROM orders WHERE id = @order_id;
SELECT * FROM products WHERE id = 1;