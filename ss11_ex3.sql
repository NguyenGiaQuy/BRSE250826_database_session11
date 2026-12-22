USE bank_transaction;

INSERT INTO accounts (account_id, customer_name, balance)
VALUES
(4, 'Nguyễn Văn Tam', 2000000),
(5, 'Nguyễn Văn Tứ', 0);

DELIMITER $$

CREATE PROCEDURE transfer_money(
    IN p_sender_id INT,
    IN p_receiver_id INT,
    IN p_amount DECIMAL(12,2)
)
BEGIN
    DECLARE v_balance DECIMAL(12,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Chuyển tiền thất bại! Đã xảy ra lỗi hệ thống.' AS message;
    END;

    START TRANSACTION;

    SELECT balance INTO v_balance
    FROM accounts
    WHERE account_id = p_sender_id;

    IF v_balance IS NULL OR v_balance < p_amount THEN
        ROLLBACK;
        SELECT 'Chuyển tiền thất bại! Số dư không đủ.' AS message;
    ELSE
        UPDATE accounts
        SET balance = balance - p_amount
        WHERE account_id = p_sender_id;

        UPDATE accounts
        SET balance = balance + p_amount
        WHERE account_id = p_receiver_id;

        COMMIT;
        SELECT 'Chuyển tiền thành công!' AS message;
    END IF;
END $$

DELIMITER ;

CALL transfer_money(4, 5, 300000);

SELECT * FROM accounts WHERE account_id IN (4, 5);