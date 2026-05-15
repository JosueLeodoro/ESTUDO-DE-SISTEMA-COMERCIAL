
SELECT
    COUNT(*)                                          AS total_ligacoes,
    SUM(CASE WHEN "SIT._LIG_AGUA" = 'Ativa' THEN 1 ELSE 0 END) AS ativas,
    SUM(CASE WHEN "SIT._LIG_AGUA" != 'Ativa' THEN 1 ELSE 0 END) AS inativas,
    COUNT(DISTINCT CATEGORIA_PRINCIPAL)               AS categorias,
    COUNT(DISTINCT TIPO_HIDROMETRO)                   AS tipos_hidrometro,
    SUM(NUMERO_ECONOMIAS_RES)                         AS total_economias_res
FROM ligacoes;


SELECT
    CATEGORIA_PRINCIPAL,
    COUNT(*)                                          AS qtde_ligacoes,
    ROUND(AVG(VOLUME_REAL), 2)                        AS consumo_medio_m3,
    ROUND(SUM(VALOR_TOTAL), 2)                        AS faturamento_total_R$,
    ROUND(AVG(VALOR_TOTAL), 2)                        AS ticket_medio_R$,
    ROUND(SUM(VALOR_DESCONTOS), 2)                     AS total_descontos_R$
FROM ligacoes
WHERE "SIT._LIG_AGUA" = 'Ativa'
GROUP BY CATEGORIA_PRINCIPAL
ORDER BY faturamento_total_R$ DESC;

SELECT
    MATRICULA,
    "SIT._LIG_AGUA",
    CATEGORIA_PRINCIPAL,
    NUMERO_HIDROMETRO,
    TIPO_HIDROMETRO,
    VOLUME_REAL,
    VOLUME_FATURADO,
    VALOR_TOTAL
FROM ligacoes
WHERE "SIT._LIG_AGUA" = 'Ativa'
  AND VOLUME_REAL = 0
ORDER BY VALOR_TOTAL DESC;


SELECT
    MATRICULA,
    "SIT._LIG_AGUA",
    CATEGORIA_PRINCIPAL,
    NUMERO_HIDROMETRO,
    TIPO_HIDROMETRO,
    VOLUME_LIDO,
    VOLUME_REAL,
    (VOLUME_LIDO - VOLUME_REAL)                       AS gap_lido_real_m3,
    VALOR_TOTAL
FROM ligacoes
WHERE (VOLUME_LIDO - VOLUME_REAL) > 5000
  AND "SIT._LIG_AGUA" = 'Ativa'
ORDER BY gap_lido_real_m3 DESC;


SELECT
    MATRICULA,
    "SIT._LIG_AGUA",
    "SIT._LIG_ESGOTO",
    CATEGORIA_PRINCIPAL,
    VALOR_TOTAL    AS valor_faturado_R$,
    VALOR_AGUA,
    VALOR_ESGOTO
FROM ligacoes
WHERE "SIT._LIG_AGUA" != 'Ativa'
  AND VALOR_TOTAL > 0
ORDER BY VALOR_TOTAL DESC;


WITH stats AS (
    SELECT
        AVG(VOLUME_REAL)    AS media_consumo,
        STDDEV(VOLUME_REAL) AS std_consumo
    FROM ligacoes
    WHERE "SIT._LIG_AGUA" = 'Ativa'
      AND VOLUME_REAL IS NOT NULL
)
SELECT
    l.MATRICULA,
    l.CATEGORIA_PRINCIPAL,
    l.NUMERO_HIDROMETRO,
    l.VOLUME_REAL,
    l.VOLUME_FATURADO,
    l.VALOR_TOTAL,
    ROUND((l.VOLUME_REAL - s.media_consumo) / s.std_consumo, 2) AS z_score
FROM ligacoes l
CROSS JOIN stats s
WHERE "SIT._LIG_AGUA" = 'Ativa'
  AND l.VOLUME_REAL > (s.media_consumo + 3 * s.std_consumo)
ORDER BY z_score DESC;


SELECT
    CATEGORIA_PRINCIPAL,
    COUNT(*)                                          AS qtde_ligacoes,
    SUM(CASE WHEN VOLUME_FATURADO > VOLUME_REAL THEN 1 ELSE 0 END) AS no_minimo,
    ROUND(
        100.0 * SUM(CASE WHEN VOLUME_FATURADO > VOLUME_REAL THEN 1 ELSE 0 END) / COUNT(*),
        1
    )                                                 AS pct_no_minimo,
    ROUND(SUM(VOLUME_FATURADO - VOLUME_REAL), 0)      AS vol_minimo_excedente_m3,
    ROUND(SUM(VOLUME_FATURADO - VOLUME_REAL) * 6.50, 2) AS receita_minimo_R$
FROM ligacoes
WHERE "SIT._LIG_AGUA" = 'Ativa'
  AND VOLUME_REAL IS NOT NULL
  AND VOLUME_FATURADO IS NOT NULL
GROUP BY CATEGORIA_PRINCIPAL
ORDER BY pct_no_minimo DESC;


SELECT
    MATRICULA,
    CATEGORIA_PRINCIPAL,
    VALOR_TOTAL         AS valor_faturado_R$,
    VALOR_DESCONTOS     AS desconto_R$,
    ROUND(100.0 * VALOR_DESCONTOS / NULLIF(VALOR_TOTAL + VALOR_DESCONTOS, 0), 1) AS pct_desconto
FROM ligacoes
WHERE VALOR_DESCONTOS > 0
  AND "SIT._LIG_AGUA" = 'Ativa'
ORDER BY desconto_R$ DESC
LIMIT 20;


SELECT
    MARCA_HIDROMETRO,
    TIPO_HIDROMETRO,
    CLASSE_METROLOGICA,
    COUNT(*)                                          AS qtde,
    ROUND(AVG(VOLUME_REAL), 2)                        AS consumo_medio_m3,
    ROUND(AVG(VOLUME_LIDO - VOLUME_REAL), 2)          AS gap_medio_m3,
    SUM(CASE WHEN (VOLUME_LIDO - VOLUME_REAL) > 5000 THEN 1 ELSE 0 END) AS anomalias_criticas
FROM ligacoes
WHERE NUMERO_HIDROMETRO IS NOT NULL
  AND "SIT._LIG_AGUA" = 'Ativa'
GROUP BY MARCA_HIDROMETRO, TIPO_HIDROMETRO, CLASSE_METROLOGICA
ORDER BY anomalias_criticas DESC, qtde DESC;


SELECT
    MATRICULA,
    CATEGORIA_PRINCIPAL,
    "SIT._LIG_AGUA",
    VOLUME_REAL,
    VOLUME_FATURADO,
    VALOR_TOTAL,
    CASE
        WHEN (VOLUME_LIDO - VOLUME_REAL) > 5000 THEN 'CRÍTICA — Adulteração Hidrômetro'
        WHEN "SIT._LIG_AGUA" != 'Ativa' AND VALOR_TOTAL > 0 THEN 'ALTA — Inativa Faturando'
        WHEN VOLUME_REAL = 0 AND VALOR_TOTAL > 100 THEN 'ALTA — Zero Consumo + Faturamento'
        WHEN VOLUME_FATURADO > VOLUME_REAL * 3 THEN 'MÉDIA — Mínimo Tarifário Excessivo'
        ELSE 'BAIXA — Monitoramento'
    END AS classificacao_risco,
    ROUND((VOLUME_LIDO - VOLUME_REAL) * 6.50, 2) AS potencial_recuperacao_R$
FROM ligacoes
WHERE (
    (VOLUME_LIDO - VOLUME_REAL) > 5000
    OR ("SIT._LIG_AGUA" != 'Ativa' AND VALOR_TOTAL > 0)
    OR (VOLUME_REAL = 0 AND VALOR_TOTAL > 100)
    OR (VOLUME_FATURADO > VOLUME_REAL * 3)
)
ORDER BY potencial_recuperacao_R$ DESC;
