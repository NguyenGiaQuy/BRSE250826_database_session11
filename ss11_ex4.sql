CREATE DATABASE IF NOT EXISTS online_shop;
USE online_shop;

CREATE TABLE products (
    id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100),
    price DECIMAL(10,2),
    stock INT
);

CREATE TABLE orders (
    id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT,
    quantity INT,
    total_price DECIMAL(10,2),
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(id)
);

INSERT INTO products (product_name, price, stock)
VALUES ('Laptop Gaming', 20000000, 10);

DELIMITER $$

CREATE PROCEDURE place_order(
    IN p_product_id INT,
    IN p_quantity INT
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Đặt hàng thất bại: Đã xảy ra lỗi hệ thống!' AS message;
    END;

    START TRANSACTION;

    SELECT stock, price INTO v_stock, v_price
    FROM products
    WHERE id = p_product_id;

    IF v_stock IS NULL OR v_stock < p_quantity THEN
        ROLLBACK;
        SELECT 'Đặt hàng thất bại: Kho không đủ hàng!' AS message;
    ELSE
        UPDATE products
        SET stock = stock - p_quantity
        WHERE id = p_product_id;

        INSERT INTO orders (product_id, quantity, total_price)
        VALUES (p_product_id, p_quantity, v_price * p_quantity);

        COMMIT;
        SELECT 'Đặt hàng thành công!' AS message;
    END IF;
END $$

DELIMITER ;

SELECT * FROM products;

CALL place_order(1, 2);
SELECT * FROM products;
SELECT * FROM orders;

CALL place_order(1, 20);
SELECT * FROM products;
SELECT * FROM orders;