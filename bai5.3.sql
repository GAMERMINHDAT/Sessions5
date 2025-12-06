CREATE DATABASE ecommerce_system;

CREATE SCHEMA ecommerce;

SET search_path TO ecommerce;

CREATE TABLE ecommerce.customers (
                                     customer_id INT PRIMARY KEY,
                                     customer_name VARCHAR(100) NOT NULL,
                                     city VARCHAR(50),
                                     registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE ecommerce.orders (
                                  order_id INT PRIMARY KEY,
                                  customer_id INT NOT NULL,
                                  order_date DATE NOT NULL,
                                  total_price DECIMAL(10, 2) NOT NULL CHECK (total_price >= 0),
                                  CONSTRAINT fk_order_customer
                                      FOREIGN KEY (customer_id)
                                          REFERENCES ecommerce.customers(customer_id)
                                          ON DELETE RESTRICT
);

CREATE TABLE ecommerce.order_items (
                                       item_id INT PRIMARY KEY,
                                       order_id INT NOT NULL,
                                       product_id INT NOT NULL,
                                       quantity INT NOT NULL CHECK (quantity > 0),
                                       price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
                                       CONSTRAINT fk_item_order
                                           FOREIGN KEY (order_id)
                                               REFERENCES ecommerce.orders(order_id)
                                               ON DELETE CASCADE
);

-- 6. Chèn dữ liệu mẫu vào bảng customers
INSERT INTO ecommerce.customers (customer_id, customer_name, city) VALUES
                                                                       (1, 'Nguyễn Văn A', 'Hà Nội'),
                                                                       (2, 'Trần Thị B', 'Đà Nẵng'),
                                                                       (3, 'Lê Văn C', 'Hồ Chí Minh'),
                                                                       (4, 'Phạm Thị D', 'Hà Nội');

-- 7. Chèn dữ liệu vào bảng orders
INSERT INTO ecommerce.orders (order_id, customer_id, order_date, total_price) VALUES
                                                                                  (101, 1, '2024-12-20', 3000.00),
                                                                                  (102, 2, '2025-01-05', 1500.00),
                                                                                  (103, 1, '2025-02-10', 2500.00),
                                                                                  (104, 3, '2025-02-15', 4000.00),
                                                                                  (105, 4, '2025-03-01', 800.00);

-- 8. Chèn dữ liệu vào bảng order_items
INSERT INTO ecommerce.order_items (item_id, order_id, product_id, quantity, price) VALUES
                                                                                       (1, 101, 1, 2, 1500.00),
                                                                                       (2, 102, 2, 1, 1500.00),
                                                                                       (3, 103, 3, 5, 500.00),
                                                                                       (4, 104, 2, 4, 1000.00);

-- 1a. Chỉ hiển thị khách hàng có tổng doanh thu > 2000
SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    SUM(o.total_price) AS total_revenue,
    COUNT(o.order_id) AS order_count
FROM ecommerce.customers c
INNER JOIN ecommerce.orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.city
HAVING SUM(o.total_price) > 2000
ORDER BY total_revenue DESC;

-- 2a. Tìm doanh thu trung bình của tất cả khách hàng (Subquery)
SELECT ROUND(AVG(customer_total), 2) AS average_revenue
FROM (
         SELECT SUM(o.total_price) AS customer_total
         FROM ecommerce.orders o
         GROUP BY o.customer_id
     ) AS customer_totals;

-- 2b. Hiển thị những khách hàng có doanh thu lớn hơn mức trung bình đó
SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    SUM(o.total_price) AS total_revenue,
    COUNT(o.order_id) AS order_count,
    (SELECT ROUND(AVG(customer_total), 2)
     FROM (SELECT SUM(o2.total_price) AS customer_total
           FROM ecommerce.orders o2
           GROUP BY o2.customer_id) AS avg_table) AS average_revenue_all
FROM ecommerce.customers c
         INNER JOIN ecommerce.orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.city
HAVING SUM(o.total_price) > (
    SELECT AVG(customer_total)
    FROM (SELECT SUM(o2.total_price) AS customer_total
          FROM ecommerce.orders o2
          GROUP BY o2.customer_id) AS avg_table
)
ORDER BY total_revenue DESC;

-- 3. Dùng HAVING + GROUP BY để lọc ra thành phố có tổng doanh thu cao nhất
SELECT
    c.city,
    SUM(o.total_price) AS total_revenue,
    COUNT(o.order_id) AS total_orders,
    COUNT(DISTINCT c.customer_id) AS total_customers
FROM ecommerce.customers c
         INNER JOIN ecommerce.orders o ON c.customer_id = o.customer_id
GROUP BY c.city
HAVING SUM(o.total_price) = (
    SELECT MAX(city_total)
    FROM (
             SELECT SUM(o2.total_price) AS city_total
             FROM ecommerce.customers c2
                      INNER JOIN ecommerce.orders o2 ON c2.customer_id = o2.customer_id
             GROUP BY c2.city
         ) AS city_totals
)
ORDER BY total_revenue DESC;

-- 4. INNER JOIN giữa customers, orders, order_items để hiển thị chi tiết
SELECT
    c.customer_name,
    c.city,
    SUM(oi.quantity) AS total_products_purchased,
    SUM(oi.quantity * oi.price) AS total_spent
FROM ecommerce.customers c
         INNER JOIN ecommerce.orders o ON c.customer_id = o.customer_id
         INNER JOIN ecommerce.order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.customer_name, c.city
ORDER BY total_spent DESC;
