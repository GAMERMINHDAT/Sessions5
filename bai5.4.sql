CREATE DATABASE online_store_db;

CREATE SCHEMA onlinestore;

SET search_path TO onlinestore;

CREATE TABLE onlinestore.customers (
                                 customer_id SERIAL PRIMARY KEY,
                                 customer_name VARCHAR(100),
                                 city VARCHAR(50)
);

CREATE TABLE onlinestore.orders (
                              order_id SERIAL PRIMARY KEY,
                              customer_id INT REFERENCES onlinestore.customers(customer_id),
                              order_date DATE,
                              total_amount NUMERIC(10,2)
);

CREATE TABLE onlinestore.order_items (
                                   item_id SERIAL PRIMARY KEY,
                                   order_id INT REFERENCES onlinestore.orders(order_id),
                                   product_name VARCHAR(100),
                                   quantity INT,
                                   price NUMERIC(10,2)
);

-- Chèn dữ liệu với customer_id được chỉ định
INSERT INTO onlinestore.customers (customer_id, customer_name, city) VALUES
                                                                   (1, 'Nguyễn Văn An', 'Hà Nội'),
                                                                   (2, 'Trần Thị Bình', 'Đà Nẵng'),
                                                                   (3, 'Lê Văn Cường', 'Hồ Chí Minh'),
                                                                   (4, 'Phạm Thị Dung', 'Hà Nội'),
                                                                   (5, 'Hoàng Văn Đức', 'Hải Phòng'),
                                                                   (6, 'Vũ Thị Mai', 'Cần Thơ'),
                                                                   (7, 'Đặng Văn Phong', 'Đà Nẵng');

-- Chèn đơn hàng với customer_id từ 1-7
INSERT INTO onlinestore.orders (order_id, customer_id, order_date, total_amount) VALUES
                                                                               (101, 1, '2024-01-15', 2500000),
                                                                               (102, 2, '2024-01-20', 1800000),
                                                                               (103, 3, '2024-02-05', 3200000),
                                                                               (104, 1, '2024-02-15', 1500000),
                                                                               (105, 4, '2024-03-01', 2750000),
                                                                               (106, 5, '2024-03-10', 1200000),
                                                                               (107, 6, '2024-03-20', 1950000);

-- Chèn chi tiết đơn hàng với order_id từ 101-107
INSERT INTO onlinestore.order_items (item_id, order_id, product_name, quantity, price) VALUES
                                                                                     (1001, 101, 'Laptop Dell XPS 13', 1, 2200000),
                                                                                     (1002, 101, 'Chuột không dây', 2, 150000),
                                                                                     (1003, 102, 'iPhone 15 Pro', 1, 1800000),
                                                                                     (1004, 103, 'Samsung Galaxy S24', 2, 1600000),
                                                                                     (1005, 104, 'Tai nghe Sony WH-1000XM5', 1, 1500000),
                                                                                     (1006, 105, 'Máy ảnh Canon EOS R50', 1, 2750000),
                                                                                     (1007, 106, 'Bàn phím cơ', 1, 1200000),
                                                                                     (1008, 107, 'Apple Watch Series 9', 1, 1950000);
--Câu1
SELECT
    c.customer_name AS "Tên khách",
    o.order_date AS "Ngày đặt hàng",
    o.total_amount AS "Tổng tiền"
FROM onlinestore.customers c
         INNER JOIN onlinestore.orders o ON c.customer_id = o.customer_id
ORDER BY o.order_date DESC;
--Câu2
SELECT
    SUM(total_amount) AS "Tổng doanh thu",
    ROUND(AVG(total_amount), 2) AS "Trung bình giá trị đơn hàng",
    MAX(total_amount) AS "Đơn hàng lớn nhất",
    MIN(total_amount) AS "Đơn hàng nhỏ nhất",
    COUNT(order_id) AS "Số lượng đơn hàng"
FROM onlinestore.orders;
--Câu3
-- Tính tổng doanh thu theo từng thành phố
SELECT
    c.city AS "Thành phố",
    SUM(o.total_amount) AS "Tổng doanh thu",
    COUNT(o.order_id) AS "Số đơn hàng"
FROM onlinestore.customers c
         INNER JOIN onlinestore.orders o ON c.customer_id = o.customer_id
GROUP BY c.city
HAVING SUM(o.total_amount) > 10000  -- Chỉ hiển thị TP có doanh thu > 10.000
ORDER BY "Tổng doanh thu" DESC;
--Câu4
SELECT
    c.customer_name AS "Tên khách hàng",
    o.order_date AS "Ngày đặt hàng",
    oi.product_name AS "Tên sản phẩm",
    oi.quantity AS "Số lượng",
    oi.price AS "Đơn giá",
    (oi.quantity * oi.price) AS "Thành tiền"
FROM onlinestore.customers c
         INNER JOIN onlinestore.orders o ON c.customer_id = o.customer_id
         INNER JOIN onlinestore.order_items oi ON o.order_id = oi.order_id
ORDER BY o.order_date DESC, c.customer_name;
--Câu5
SELECT
    c.customer_name AS "Tên khách hàng",
    SUM(o.total_amount) AS "Tổng doanh thu"
FROM onlinestore.customers c
         INNER JOIN onlinestore.orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING SUM(o.total_amount) = (
    SELECT MAX(total_spent)
    FROM (
             SELECT SUM(o2.total_amount) AS total_spent
             FROM onlinestore.orders o2
             GROUP BY o2.customer_id
         ) AS customer_totals
);

--Câu6
--a. UNION: Hiển thị danh sách tất cả thành phố có khách hàng HOẶC có đơn hàng
SELECT city AS "Thành phố" FROM onlinestore.customers
UNION
SELECT DISTINCT c.city
FROM onlinestore.customers c
         INNER JOIN onlinestore.orders o ON c.customer_id = o.customer_id
ORDER BY "Thành phố";
--b.INTERSECT: Hiển thị các thành phố vừa có khách hàng vừa có đơn hàng
SELECT city AS "Thành phố" FROM onlinestore.customers
INTERSECT
SELECT DISTINCT c.city
FROM onlinestore.customers c
         INNER JOIN onlinestore.orders o ON c.customer_id = o.customer_id
ORDER BY "Thành phố";