CREATE SCHEMA store;

-- Định hướng schema mặc định
SET search_path TO store;

-- Bảng products
CREATE TABLE store.products (
                                product_id SERIAL PRIMARY KEY,
                                product_name VARCHAR(100),
                                category VARCHAR(50)
);

-- Bảng orders
CREATE TABLE store.orders (
                              order_id SERIAL PRIMARY KEY,
                              product_id INT REFERENCES store.products(product_id),
                              quantity INT,
                              total_price NUMERIC(10,2)
);

-- Thêm dữ liệu
INSERT INTO store.products (product_name, category) VALUES
                                                        ('Laptop Dell', 'Electronics'),
                                                        ('IPhone 15', 'Electronics'),
                                                        ('Bàn học gỗ', 'Furniture'),
                                                        ('Ghế xoay', 'Furniture');

INSERT INTO store.orders (product_id, quantity, total_price) VALUES
                                                                 (1, 2, 2200),
                                                                 (2, 3, 3300),
                                                                 (3, 5, 2500),
                                                                 (4, 4, 1600),
                                                                 (1, 1, 1100);

-- Truy vấn theo yêu cầu
--Câu1
SELECT
    p.category,
    SUM(o.total_price) AS total_sales,
    SUM(o.quantity) AS total_quantity
FROM store.orders o
         JOIN store.products p
              ON o.product_id = p.product_id
GROUP BY p.category;
--Câu2
SELECT
    p.category,
    SUM(o.total_price) AS total_sales,
    SUM(o.quantity) AS total_quantity
FROM store.orders o
         JOIN store.products p
              ON o.product_id = p.product_id
GROUP BY p.category
HAVING SUM(o.total_price) > 2000;
--Câu3
SELECT
    p.category,
    SUM(o.total_price) AS total_sales,
    SUM(o.quantity) AS total_quantity
FROM store.orders o
         JOIN store.products p
              ON o.product_id = p.product_id
GROUP BY p.category
HAVING SUM(o.total_price) > 2000
ORDER BY total_sales DESC;