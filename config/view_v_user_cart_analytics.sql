CREATE OR REPLACE VIEW hibrido.v_user_cart_analytics AS
WITH
-- 1) Quantos carrinhos por usuário
cart_counts AS (
  SELECT c.user_id, COUNT(*) AS total_carts
  FROM hibrido.carts c
  GROUP BY c.user_id
),
-- 2) Itens (linhas) de carrinho com preço e categoria
lineitems AS (
  SELECT
    c.user_id,
    ci.cart_id,
    ci.product_id,
    p.price,
    p.category
  FROM hibrido.carts c
  JOIN hibrido.cart_items ci ON ci.cart_id = c.id
  JOIN hibrido.products p ON p.id = ci.product_id
),
-- 3) Produtos distintos por usuário (em todos os carrinhos)
distinct_products AS (
  SELECT user_id, COUNT(DISTINCT product_id) AS total_products
  FROM lineitems
  GROUP BY user_id
),
-- 4) Categorias distintas por usuário
distinct_categories AS (
  SELECT user_id, COUNT(DISTINCT category) AS distinct_categories
  FROM lineitems
  GROUP BY user_id
),
-- 5) Média de produtos por carrinho (contagem de linhas por carrinho)
per_cart_counts AS (
  SELECT user_id, cart_id, COUNT(*) AS products_in_cart
  FROM lineitems
  GROUP BY user_id, cart_id
),
avg_products_per_user AS (
  SELECT user_id, AVG(products_in_cart) AS avg_products_per_cart
  FROM per_cart_counts
  GROUP BY user_id
),
-- 6) Produto mais caro (preço) por usuário
max_price AS (
  SELECT user_id, MAX(price) AS most_expensive_product
  FROM lineitems
  GROUP BY user_id
),
-- 7) Valor total = soma dos preços das linhas (assumindo 1 unidade)
total_value AS (
  SELECT user_id, SUM(price) AS total_value
  FROM lineitems
  GROUP BY user_id
)
SELECT
  u.id AS user_id,
  COALESCE(cc.total_carts, 0)                    AS total_carts,
  COALESCE(dp.total_products, 0)                 AS total_products,
  COALESCE(ap.avg_products_per_cart, 0)          AS avg_products_per_cart,
  COALESCE(dc.distinct_categories, 0)            AS distinct_categories,
  mp.most_expensive_product                      AS most_expensive_product,
  COALESCE(tv.total_value, 0)                    AS total_value
FROM hibrido.users u
LEFT JOIN cart_counts           cc ON cc.user_id = u.id
LEFT JOIN distinct_products     dp ON dp.user_id = u.id
LEFT JOIN avg_products_per_user ap ON ap.user_id = u.id
LEFT JOIN distinct_categories   dc ON dc.user_id = u.id
LEFT JOIN max_price             mp ON mp.user_id = u.id
LEFT JOIN total_value           tv ON tv.user_id = u.id;