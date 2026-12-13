# Power BI: tipos, modelo e medidas (base real)

Registro do que foi feito no arquivo do Tech Challenge em 13/12/2026. Os totais foram conferidos com o SQL em `notebooks/00_conferencia_totais_pbi_sql.ipynb`.

## Linhas por tabela

| Tabela | Linhas |
|---|---|
| category_translation | 71 |
| customers | 99.441 |
| geolocation | 1.000.163 |
| order_items | 112.650 |
| orders | 99.441 |
| payments | 103.886 |
| products | 32.951 |
| reviews | 99.224 |
| sellers | 3.095 |

## Tipos de coluna (Power Query)

- Decimais lidos com cultura `en-US`: `price` e `freight_value` (order_items), `payment_value` (payments), `geolocation_lat` e `geolocation_lng` (geolocation). Sem isso, o ponto decimal some e os valores ficam 100 vezes maiores (58,90 virava 5890). A correção foi usar `type number` e `"en-US"` no final de `Table.TransformColumnTypes`.
- CEP como texto em customers, sellers e geolocation, para manter o zero à esquerda.
- Ids como texto, datas como data e hora, `order_item_id` como inteiro.

## Modelo

- 8 relações ativas, todas muitos para um com filtro único, exceto customers e orders (1:1, nos dois sentidos).
- `products (product_category_name)` para `category_translation`: muitos para um.
- Tabela `Calendário` em DAX (1.096 dias, de 2016 a 2018), marcada como tabela de datas. Ligada a `orders` pela coluna `Data da compra` (data sem hora, criada em DAX).
- `geolocation` sem relação. Os nomes de cidade têm grafias diferentes (por exemplo, "sao paulo" e "são paulo").
- Chaves, colunas técnicas, `price` e `freight_value` ocultas.

## Medidas (tabela order_items)

```
Receita de produtos = SUM(order_items[price])
Frete total = SUM(order_items[freight_value])
Receita = [Receita de produtos] + [Frete total]
Pedidos = DISTINCTCOUNT(order_items[order_id])
Ticket médio = DIVIDE([Receita], [Pedidos])
Nota média = AVERAGE(reviews[review_score])
```

Calendário:

```
Calendário =
VAR Inicio = DATE(YEAR(MIN(orders[order_purchase_timestamp])), 1, 1)
VAR Fim = DATE(YEAR(MAX(orders[order_purchase_timestamp])), 12, 31)
RETURN
ADDCOLUMNS(
    CALENDAR(Inicio, Fim),
    "Ano", YEAR([Date]),
    "Mês nº", MONTH([Date]),
    "Mês", FORMAT([Date], "mmm"),
    "Ano-Mês", FORMAT([Date], "yyyy-mm")
)
```

## Pontos de atenção

- A medida `Receita` soma todos os pedidos com item. O escopo do projeto define receita apenas de pedidos entregues, então falta uma medida filtrada por `order_status = "delivered"` para as análises finais.
- `Pedidos` conta pedidos com itens (98.666). A tabela `orders` tem 99.441; a diferença (775) são pedidos sem item.
- A `Nota média` por categoria ou por vendedor precisa de ajuste na direção do filtro, porque o filtro de `order_items` não chega a `orders` e `reviews`.
- Para analisar por outra data (entrega, por exemplo), usar uma cópia da Calendário ou `USERELATIONSHIP`.
