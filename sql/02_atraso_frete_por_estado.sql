-- Atraso de entrega e frete por estado do cliente (somente pedidos entregues).
-- Views esperadas: orders, customers, order_items (CSVs da Olist, lidos com DuckDB).
WITH base AS (
  SELECT o.order_id, c.customer_state AS uf,
         o.order_delivered_customer_date > o.order_estimated_delivery_date AS atrasou
  FROM orders o
  JOIN customers c USING (customer_id)
  WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
),
atraso AS (
  SELECT uf, COUNT(*) AS pedidos,
         ROUND(100.0 * AVG(CASE WHEN atrasou THEN 1 ELSE 0 END), 1) AS pct_atraso
  FROM base GROUP BY uf
),
frete AS (
  SELECT b.uf,
         ROUND(SUM(i.freight_value) / COUNT(DISTINCT b.order_id), 2) AS frete_medio_pedido,
         ROUND(100.0 * SUM(i.freight_value) / SUM(i.price + i.freight_value), 1) AS pct_frete_receita
  FROM base b
  JOIN order_items i USING (order_id)
  GROUP BY b.uf
)
SELECT a.uf, a.pedidos, a.pct_atraso, f.frete_medio_pedido, f.pct_frete_receita
FROM atraso a
JOIN frete f USING (uf)
ORDER BY a.pct_atraso DESC;
