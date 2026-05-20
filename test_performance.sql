\echo '=== 1. Поиск пользователя по логину (среди 100) ==='
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, login, role FROM users WHERE login = 'user50';

\echo '=== 2. Поиск товаров по части названия (ILIKE) ==='
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM products WHERE name ILIKE '%50%';

\echo '=== 3. Поступления по товару (сортировка по дате) ==='
EXPLAIN (ANALYZE, BUFFERS)
WITH product_with_receipts AS (
    SELECT p.id, count(r.id) AS cnt
    FROM products p
    JOIN receipts r ON r.product_id = p.id
    GROUP BY p.id
    ORDER BY cnt DESC
    LIMIT 1
)
SELECT r.*
FROM receipts r, product_with_receipts pr
WHERE r.product_id = pr.id
ORDER BY r.receipt_date DESC;

\echo '=== 4. Списание товара (обновление остатка) ==='
EXPLAIN (ANALYZE, BUFFERS)
WITH candidate AS (
    SELECT id, quantity_on_hand
    FROM products
    WHERE quantity_on_hand > 10
    LIMIT 1
)
UPDATE products
SET quantity_on_hand = quantity_on_hand - 5,
    updated_at = NOW()
WHERE id = (SELECT id FROM candidate)
  AND quantity_on_hand >= 5;

\echo '=== 5. Отчёт: общее количество товаров и поступлений ==='
SELECT
    (SELECT COUNT(*) FROM users) AS users_count,
    (SELECT COUNT(*) FROM products) AS products_count,
    (SELECT COUNT(*) FROM receipts) AS receipts_count;