-- Desafio 04

-- Pergunta de negócio: O dia da semana do festival influencia o valor médio do ingresso vendido?
-- Métrica: fato_ingresso.valor
-- Categoria da tabela nova: dim_dia_festival.dia_semana
-- Decisão que o resultado apoiaria: avaliar se é necessário ajustar os preços dos ingressos conforme o dia da semana.atrações fortes em certos dias da semana

USE db_festival_musica;
SHOW TABLES;

DESCRIBE fato_ingresso;
DESCRIBE dim_atracao;
DESCRIBE dim_dia_festival;

SELECT 'dim_atracao' AS tabela, COUNT(*) AS linhas FROM dim_atracao
UNION ALL
SELECT 'dim_dia_festival', COUNT(*) FROM dim_dia_festival
UNION ALL
SELECT 'fato_ingresso', COUNT(*) FROM fato_ingresso;

SELECT COUNT(*) AS linhas, COUNT(DISTINCT atracao_id) AS ids_distintos
FROM dim_atracao;

SELECT COUNT(*) AS linhas, COUNT(DISTINCT dia_festival_id) AS ids_distintos
FROM dim_dia_festival;

SELECT COUNT(*) AS linhas, COUNT(DISTINCT venda_id) AS ids_distintos
FROM fato_ingresso;

SELECT
    SUM(CASE WHEN f.atracao_id IS NULL THEN 1 ELSE 0 END) AS fk_vazia,
    SUM(CASE WHEN f.atracao_id IS NOT NULL AND d.atracao_id IS NULL THEN 1 ELSE 0 END) AS fk_sem_cadastro
FROM fato_ingresso f
LEFT JOIN dim_atracao d
    ON f.atracao_id = d.atracao_id;
 
SELECT
    SUM(CASE WHEN f.dia_festival_id IS NULL THEN 1 ELSE 0 END) AS fk_vazia,
    SUM(CASE WHEN f.dia_festival_id IS NOT NULL AND d.dia_festival_id IS NULL THEN 1 ELSE 0 END) AS fk_sem_cadastro
FROM fato_ingresso f
LEFT JOIN dim_dia_festival d
    ON f.dia_festival_id = d.dia_festival_id;

SELECT COUNT(*) AS total,
       COUNT(valor) AS preenchidos,
       COUNT(*) - COUNT(valor) AS ausentes
FROM fato_ingresso;

SELECT COUNT(*) AS total,
       COUNT(data_hora_venda) AS preenchidos,
       COUNT(*) - COUNT(data_hora_venda) AS ausentes
FROM fato_ingresso;

-- Leitura da conferência

-- - dim_atracao = 10.100 linhas / dim_dia_festival= 144 linhas / fato_ingresso: 55.000 linhas e todas as chaves primárias são únicas
-- - As chaves estrangeiras da tabela fato_ingresso correspondem aos registros das dimensões, sem valores vazios ou IDs sem cadastro.
-- - A métrica fato_ingresso.valor não possui valores ausentes.
-- - A coluna data_hora_venda também não possui valores ausentes. Nas colunas verificadas, não foram identificados problemas de preenchimento.

SELECT atracao_id, COUNT(*) AS registros
FROM fato_ingresso
GROUP BY atracao_id
ORDER BY registros DESC
LIMIT 5;

SELECT dia_festival_id, COUNT(*) AS registros
FROM fato_ingresso
GROUP BY dia_festival_id
ORDER BY registros DESC
LIMIT 5; 

SELECT
    (SELECT COUNT(*) FROM fato_ingresso) AS linhas_fato,
    (SELECT COUNT(*)
     FROM fato_ingresso f
     INNER JOIN dim_atracao d ON f.atracao_id = d.atracao_id) AS linhas_depois_do_join;
     
SELECT
    (SELECT COUNT(*) FROM fato_ingresso) AS linhas_fato,
    (SELECT COUNT(*)
     FROM fato_ingresso f
     INNER JOIN dim_dia_festival d ON f.dia_festival_id = d.dia_festival_id) AS linhas_depois_do_join;
     
-- Leitura da cardinalidade

-- A relação entre dim_atracao e fato_ingresso é 1:N. A fato_ingresso possui 55.000 linhas e, após o INNER JOIN com dim_atracao, permanece com 55.000 linhas. Isso confirma que cada registro da fato possui um dia correspondente na dimensão.
-- Os resultados são compatíveis com o DER desenhado, não sendo preciso corrigir o desenho.

SELECT n.dia_semana AS grupo,
       COUNT(*) AS registros,
       ROUND(AVG(f.valor), 2) AS media,
       ROUND(STDDEV_SAMP(f.valor), 2) AS desvio_padrao
FROM fato_ingresso f
INNER JOIN dim_dia_festival n ON f.dia_festival_id = n.dia_festival_id
GROUP BY n.dia_semana
ORDER BY media DESC;

-- Generated-by: AI (ChatGPT GPT-6)
-- AI-Generated-Date: 2026-12-10
-- SPDX-SnippetCopyrightText: AI-Assisted Code
-- SPDX-License-Identifier: MIT

-- Insight da primeira consulta
-- Quarta-feira teve a maior média de valor de ingresso (R$ 475,49),enquanto sábado teve a menor média (R$ 465,13).
-- A diferença de R$ 10,36 indica uma variação pequena entre as médias.
-- O desvio padrão de quarta-feira foi R$ 465,63, com 6.937 registros, mostrando que os valores dos ingressos apresentam grande variação.
-- Decisão: avaliar se vale ajustar os preços dos ingressos conforme o dia da semana, considerando a pequena diferença entre as médias.


SELECT
    d.atracao_id,
    d.nome_artista,
    COUNT(f.venda_id) AS registros
FROM dim_atracao d
LEFT JOIN fato_ingresso f
    ON f.atracao_id = d.atracao_id
GROUP BY d.atracao_id, d.nome_artista
HAVING COUNT(f.venda_id) = 0;

SELECT
    d.dia_festival_id,
    d.dia_semana,
    COUNT(f.venda_id) AS registros
FROM dim_dia_festival d
LEFT JOIN fato_ingresso f
    ON f.dia_festival_id = d.dia_festival_id
GROUP BY d.dia_festival_id, d.dia_semana
HAVING COUNT(f.venda_id) = 0;

-- Consulta 11A: atrações sem registros usando RIGHT JOIN
SELECT
    d.atracao_id,
    d.nome_artista,
    COUNT(f.venda_id) AS registros
FROM fato_ingresso f
RIGHT JOIN dim_atracao d
    ON f.atracao_id = d.atracao_id
GROUP BY d.atracao_id, d.nome_artista
HAVING COUNT(f.venda_id) = 0;

-- Generated-by: AI (ChatGPT GPT-6)
-- AI-Generated-Date: 2026-12-10
-- SPDX-SnippetCopyrightText: AI-Assisted Code
-- SPDX-License-Identifier: MIT
-- Consulta 12: múltiplos JOINs e HAVING
SELECT
    d.genero_musical AS grupo_1,
    n.dia_semana AS grupo_2,
    COUNT(*) AS registros,
    ROUND(AVG(f.valor), 2) AS media,
    ROUND(STDDEV_SAMP(f.valor), 2) AS desvio_padrao
FROM fato_ingresso f
INNER JOIN dim_atracao d
    ON f.atracao_id = d.atracao_id
INNER JOIN dim_dia_festival n
    ON f.dia_festival_id = n.dia_festival_id
GROUP BY d.genero_musical, n.dia_semana
HAVING COUNT(*) >= 10
ORDER BY media DESC;

-- Consulta 13: média e mediana por dia da semana
SELECT
    grupo,
    COUNT(*) AS registros,
    ROUND(AVG(x), 2) AS media,
    ROUND(
        AVG(
            CASE
                WHEN rn IN (FLOOR((qtd + 1) / 2), CEIL((qtd + 1) / 2))
                THEN x
            END
        ), 2
    ) AS mediana
FROM (
    SELECT
        n.dia_semana AS grupo,
        f.valor AS x,
        ROW_NUMBER() OVER (
            PARTITION BY n.dia_semana
            ORDER BY f.valor
        ) AS rn,
        COUNT(*) OVER (
            PARTITION BY n.dia_semana
        ) AS qtd
    FROM fato_ingresso f
    INNER JOIN dim_dia_festival n
        ON f.dia_festival_id = n.dia_festival_id
    WHERE f.valor IS NOT NULL
) AS t
GROUP BY grupo
ORDER BY media DESC;


SELECT f.venda_id, f.valor
FROM fato_ingresso f
WHERE f.valor > (SELECT AVG(valor) FROM fato_ingresso)
ORDER BY f.valor DESC
LIMIT 10;

SELECT g.grupo, g.registros, g.media
FROM (
    SELECT n.dia_semana AS grupo,
           COUNT(*) AS registros,
           ROUND(AVG(f.valor), 2) AS media
    FROM fato_ingresso f
    INNER JOIN dim_dia_festival n ON f.dia_festival_id = n.dia_festival_id
    GROUP BY n.dia_semana
) AS g
WHERE g.media > (SELECT AVG(valor) FROM fato_ingresso)
ORDER BY g.media DESC;

-- Generated-by: AI (ChatGPT GPT-6)
-- AI-Generated-Date: 2026-12-10
-- SPDX-SnippetCopyrightText: AI-Assisted Code
-- SPDX-License-Identifier: MIT

-- Leitura das consultas ampliadas
-- - Consultas 10 e 11: foram encontrados itens da dimensão atração com zero registros. Os resultados do LEFT JOIN e RIGHT JOIN foram iguais, confirmando
--   que os dois comandos identificaram os mesmos itens sem vendas.
-- - Consulta 12: forró na terça-feira apresentou a maior média, de R$ 515,54, com 358 registros. A mediana da terça-feira na Consulta 13 foi R$ 291,39, mas não permite confirmar diretamente
--   esse grupo, pois considera todos os gêneros musicais.
-- - Consulta 12: reggae na quarta-feira apresentou o maior desvio padrão, de R$ 536,81, com 166 registros, indicando grande variação nos valores.
-- - Consultas 14 e 15: os 10 ingressos da Consulta 14 possuem valores acima da média geral. Na Consulta 15, quarta, domingo, sexta e terça
--   também apresentaram médias acima da média geral.


SELECT f.venda_id,
       f.data_hora_venda,
       f.valor,
       f.tipo_ingresso,
       d.genero_musical,
       n.dia_semana
FROM fato_ingresso f
LEFT JOIN dim_atracao d ON f.atracao_id = d.atracao_id
LEFT JOIN dim_dia_festival n ON f.dia_festival_id = n.dia_festival_id;

SELECT (SELECT COUNT(*) FROM fato_ingresso) AS linhas_fato,
       (SELECT COUNT(*)
        FROM fato_ingresso f
        LEFT JOIN dim_atracao d ON f.atracao_id = d.atracao_id
        LEFT JOIN dim_dia_festival n ON f.dia_festival_id = n.dia_festival_id) AS linhas_analise;

SELECT a.dia_semana AS grupo,
       COUNT(*) AS registros,
       ROUND(AVG(a.valor), 2) AS media
FROM (
    SELECT f.venda_id,
           f.data_hora_venda,
           f.valor,
           f.tipo_ingresso,
           d.genero_musical,
           n.dia_semana
    FROM fato_ingresso f
    LEFT JOIN dim_atracao d ON f.atracao_id = d.atracao_id
    LEFT JOIN dim_dia_festival n ON f.dia_festival_id = n.dia_festival_id
) AS a
GROUP BY a.dia_semana
ORDER BY media DESC;

SELECT COUNT(valor) AS preenchidos,
       ROUND(AVG(valor), 2) AS media,
       ROUND(STDDEV_SAMP(valor), 2) AS desvio_padrao
FROM fato_ingresso;

SELECT ROUND(AVG(x), 2) AS mediana
FROM (
    SELECT valor AS x,
           ROW_NUMBER() OVER (ORDER BY valor) AS rn,
           COUNT(*) OVER () AS qtd
    FROM fato_ingresso
    WHERE valor IS NOT NULL
) AS t
WHERE rn IN (FLOOR((qtd + 1) / 2), CEIL((qtd + 1) / 2));
        
-- Reconciliação com o Notebook do Desafio 02

-- - Medida comparada: média
-- - Notebook (Desafio 02): R$ 469,54
-- - SQL (Consulta 19): R$ 469,54
-- - Bate?: Sim

-- - Medida comparada: mediana
-- - Notebook (Desafio 02): R$ 290,00
-- - SQL (Consulta 19): R$ 290,01
-- - Bate?: Sim, com diferença de R$ 0,01 devido ao arredondamento.

-- - Medida comparada: desvio padrão
-- - Notebook (Desafio 02): R$ 455,12
-- - SQL (Consulta 19): R$ 455,12
-- - Bate?: Sim


