-- Conferência dos totais do Power BI (Receita, Pedidos, Ticket médio e Nota média).
-- Views esperadas: order_items, order_reviews (CSVs da Olist, lidos com DuckDB).
SELECT
    ROUND(SUM(price), 2)                                    AS receita_produtos,
    ROUND(SUM(freight_value), 2)                            AS frete_total,
    ROUND(SUM(price + freight_value), 2)                    AS receita,
    COUNT(DISTINCT order_id)                                AS pedidos,
    ROUND(SUM(price + freight_value) / COUNT(DISTINCT order_id), 2) AS ticket_medio,
    (SELECT ROUND(AVG(review_score), 2) FROM order_reviews) AS nota_media
FROM order_items;
