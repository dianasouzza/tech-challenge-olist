# Tech Challenge Olist: análise de e-commerce para investidores

Projeto da Fase 1 da Pós-Graduação em Data Analytics (FIAP). O objetivo é transformar dados transacionais da Olist em uma narrativa executiva sobre desempenho comercial, logística e satisfação do cliente, com recomendações para investidores.

## Status

Em andamento. Entrega final prevista para 17/01/2027.

- [x] Exploração inicial da base (Python)
- [x] Escopo do projeto (trilhas e perguntas de negócio), em [`docs/`](docs/escopo_tech_challenge_v2_2026-11-16.pdf)
- [ ] Consultas SQL (em andamento: logística por mês e por estado feita; faltam satisfação, crescimento e recomendações)
- [ ] Modelo estrela e relatório no Power BI (em andamento: tipos, relações, Calendário e medidas prontos e conferidos com o SQL; faltam as páginas do relatório)
- [ ] Apresentação executiva
- [ ] Vídeo executivo

## Pergunta norteadora

**O que devemos priorizar para manter o crescimento de receita da Olist, sem perder ticket médio e nota da satisfação do cliente?**

Trilhas escolhidas (detalhes no PDF do escopo):

1. **Crescimento e receita:** evolução mensal da receita e do ticket médio, regiões e categorias que mais crescem, concentração por categoria, região e seller.
2. **Logística e SLA:** relação entre nota baixa e atraso, regiões com destaque nas entregas, prazo médio e % de pedidos atrasados.
3. **Satisfação dos clientes:** o que puxa a satisfação e a insatisfação (categoria, região e prazo de entrega).

Definições do escopo: receita é o valor pago pelo cliente mais o frete, apenas de pedidos entregues. Atraso é a entrega depois da data estimada.

## Dados

Fonte: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle). Cerca de 100 mil pedidos entre 2016 e 2018, em 9 tabelas. Confira a licença na página do dataset.

Os CSVs **não estão neste repositório**. Para reproduzir, baixe-os no Kaggle.

## Como reproduzir a exploração

1. Baixe os 9 CSVs no Kaggle.
2. Abra `notebooks/01_exploracao_base.ipynb` no Google Colab (botão "Open in Colab" no início do notebook).
3. Envie os CSVs para o painel de arquivos do Colab (ou ajuste a variável `PASTA` no início do notebook).
4. Execute todas as células.

## Conferência dos totais (Power BI x SQL)

O notebook `notebooks/00_conferencia_totais_pbi_sql.ipynb` calcula em SQL (DuckDB) os mesmos números das medidas do Power BI, direto nos CSVs. Ele lê os arquivos de uma pasta do Google Drive (`Tech Challenge/dados`) e recria as views em uma célula de preparação. O notebook `03_logistica_sql.ipynb` usa a mesma célula. Para reproduzir, ajuste a variável `PASTA` para a pasta onde estão os seus CSVs.

| Medida | Resultado (Power BI e SQL) |
|---|---|
| Receita de produtos | R$ 13.591.643,70 |
| Frete total | R$ 2.251.909,54 |
| Receita (produtos + frete) | R$ 15.843.553,24 |
| Pedidos (com itens) | 98.666 |
| Ticket médio | R$ 160,58 |
| Nota média | 4,09 |

Os tipos de coluna, as relações e as medidas do modelo estão em [`powerbi/README.md`](powerbi/README.md).

## Estrutura do repositório

```
├── notebooks/   Notebooks de exploração e análise (Python e SQL)
│   ├── 00_conferencia_totais_pbi_sql.ipynb   Conferência dos totais (Power BI x SQL)
│   ├── 01_exploracao_base.ipynb              Exploração das 9 tabelas
│   ├── 02_consultas_sql_duckdb.ipynb         Consultas SQL de aula (DuckDB)
│   └── 03_logistica_sql.ipynb                Atraso e frete por mês e por estado
├── sql/         Consultas SQL, uma por arquivo
├── docs/        Escopo (PDF), dicionário de dados e regras de limpeza (em construção)
└── powerbi/     Registro do modelo, imagens das páginas e relatório (em construção)
```

## Achados da exploração inicial

- Período: 04/09/2016 a 17/10/2018, com 99.441 pedidos (um por linha, sem duplicados).
- Cobertura: base sólida de jan/2017 a ago/2018 (20 meses). 2016 tem 329 pedidos e set/out de 2018 têm só 20.
- Status: 97,0% dos pedidos entregues.
- Entrega: 3,0% dos pedidos sem data de entrega ao cliente; 8 pedidos com status "delivered" sem data.
- Categorias: 73 em produtos e 71 na tabela de tradução (2 corrigidas); 1,4% dos itens sem categoria.
- Recompra: 3,1% dos clientes únicos compraram mais de uma vez (2.997 de 96.096).

## Achados de logística (SQL)

Base: pedidos entregues. Atraso = entrega ao cliente depois da data estimada.

- Por mês: os picos de atraso foram nov/2017 (14,3%), fev/2018 (16,0%) e mar/2018 (21,4%), e a nota média caiu nesses mesmos meses (3,99, 3,88 e 3,81).
- Por estado: o Nordeste lidera o atraso (AL 23,9%, MA 19,7%, PI 16,0%, CE 15,3%, SE 15,2% e BA 14,0%).
- Frete: Norte e Nordeste pagam mais frete por pedido (cerca de R$ 30 a R$ 49, contra R$ 17,33 em SP) e o frete pesa mais na receita (16% a 22%, contra 12,2% em SP).
- RJ é uma exceção: 13,5% de atraso com 12.350 pedidos e frete parecido com o de SP, MG e DF. A hipótese de último trecho da entrega e segurança na região ainda não foi testada.
- Estados com poucos pedidos (RR, AP, AC e AM) têm base pequena e exigem cautela.

## Decisões e regras de limpeza

- Cliente = `customer_unique_id` (o `customer_id` muda a cada pedido).
- Janela de análise sugerida: jan/2017 a ago/2018 (a confirmar).
- Análises de prazo usam apenas pedidos entregues com data de entrega.
- Itens sem categoria são mantidos e rotulados como "sem categoria".
- No Power BI, a tradução das categorias está ligada a `products` por relação. As 2 categorias sem tradução, corrigidas no Python, ainda não foram corrigidas no modelo.
- Receita = preço dos produtos + frete. Pedidos = pedidos com ao menos um item (98.666; os outros 775 de `orders` não têm item). Atenção: o escopo define receita apenas de pedidos entregues, e a medida base do Power BI ainda soma todos os pedidos com item. Falta criar a versão filtrada por pedidos entregues.

## Ferramentas

Python (pandas, Plotly), SQL e Power BI.

## Autora

Diana Souza
