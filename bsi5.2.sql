--Câu1
SELECT
    p.product_name,
    t.total_revenue
FROM store.products p
         JOIN (
    SELECT
        product_id,
        SUM(total_price) AS total_revenue
    FROM store.orders
    GROUP BY product_id
    ORDER BY total_revenue DESC
    LIMIT 1
) AS t
              ON p.product_id = t.product_id;
--Câu2
SELECT
    p.category,
    SUM(o.total_price) AS total_sales
FROM store.orders o
         JOIN store.products p
              ON o.product_id = p.product_id
GROUP BY p.category;
--Câu3
-- Category chứa sản phẩm doanh thu cao nhất
SELECT category
FROM store.products
WHERE product_id = (
    SELECT product_id
    FROM store.orders
    GROUP BY product_id
    ORDER BY SUM(total_price) DESC
    LIMIT 1
)

INTERSECT

-- Category có tổng doanh thu > 3000
SELECT p.category
FROM store.orders o
         JOIN store.products p
              ON o.product_id = p.product_id
GROUP BY p.category
HAVING SUM(o.total_price) > 3000;