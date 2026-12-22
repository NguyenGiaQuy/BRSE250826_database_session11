CREATE DATABASE IF NOT EXISTS bank_transaction;
USE bank_transaction;

CREATE TABLE accounts (
    account_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100) NOT NULL,
    balance DECIMAL(12,2) NOT NULL
);

INSERT INTO accounts (customer_name, balance)
VALUES
('Nguyễn Văn An', 5000000),
('Nguyễn Văn Mão', 300000),
('Trần Thị Bình', 2000000);

DELIMITER $$

CREATE PROCEDURE withdraw_money(
    IN p_account_id INT,
    IN p_amount DECIMAL(12,2)
)
BEGIN
    DECLARE v_balance DECIMAL(12,2);

    START TRANSACTION;

    UPDATE accounts
    SET balance = balance - p_amount
    WHERE account_id = p_account_id;

    SELECT balance INTO v_balance
    FROM accounts
    WHERE account_id = p_account_id;

    IF v_balance < 0 THEN
        ROLLBACK;
        SELECT 'Giao dịch thất bại! Số dư không đủ. Tài khoản vẫn giữ nguyên số dư cũ.' AS message;
    ELSE
        COMMIT;
        SELECT 'Rút tiền thành công' AS message;
    END IF;
END $$

DELIMITER ;

CALL withdraw_money(2, 500000);
SELECT * FROM accounts WHERE account_id = 2;

CALL withdraw_money(2, 100000);
SELECT * FROM accounts WHERE account_id = 2;