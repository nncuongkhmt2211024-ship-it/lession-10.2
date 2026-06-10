-- Tạo bảng khách hàng
CREATE TABLE customers (
   id SERIAL PRIMARY KEY,
   name VARCHAR(255) NOT NULL,
   credit_limit NUMERIC(10, 2) NOT NULL
);

-- Tạo bảng đơn hàng
CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(id),
    order_amount NUMERIC(10, 2) NOT NULL
);

CREATE OR REPLACE FUNCTION check_credit_limit()
    RETURNS TRIGGER AS $$
DECLARE
    v_credit_limit NUMERIC(10, 2);
    v_current_total NUMERIC(10, 2);
BEGIN

    SELECT credit_limit INTO v_credit_limit
    FROM customers
    WHERE id = NEW.customer_id;


    SELECT COALESCE(SUM(order_amount), 0) INTO v_current_total
    FROM orders
    WHERE customer_id = NEW.customer_id;

    IF (v_current_total + NEW.order_amount) > v_credit_limit THEN
        RAISE EXCEPTION 'Lỗi: Thêm đơn hàng thất bại! Hạn mức của khách là %, nhưng tổng tiền (cũ + mới) lên tới %.', v_credit_limit, (v_current_total + NEW.order_amount);
    END IF;


    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_credit
    BEFORE INSERT ON orders
    FOR EACH ROW
EXECUTE FUNCTION check_credit_limit();


INSERT INTO customers (name, credit_limit) VALUES ('Nguyen Van A', 1000.00);
INSERT INTO customers (name, credit_limit) VALUES ('Tran Thi B', 500.00);
SELECT * FROM customers;

INSERT INTO orders (customer_id, order_amount) VALUES (1, 400.00);

INSERT INTO orders (customer_id, order_amount) VALUES (1, 500.00);

SELECT * FROM orders;


INSERT INTO orders (customer_id, order_amount) VALUES (1, 200.00);

/*

 Lỗi: Thêm đơn hàng thất bại! Hạn mức của khách là 1000.00, nhưng tổng tiền (cũ + mới) lên tới 1100.00.
  Where: Hàm PL/pgSQL check_credit_limit() dòng 17 tại RAISE
*/