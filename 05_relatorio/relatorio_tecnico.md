# Relatório Técnico — Estudo de Micromedição Comercial

**Sistema:** Comercial de Saneamento  
**Analista:** Candidato — Processo Seletivo  
**Data:** Maio/2026  
**Versão:** 1.0

---

## 1. Objetivo

Este relatório apresenta a análise técnica e estratégica de uma base de dados do sistema comercial de saneamento. O trabalho foi estruturado para identificar oportunidades de recuperação de receitas, detectar inconsistências operacionais e subsidiar a tomada de decisão da gestão comercial com base em evidências quantitativas.

Os eixos principais da análise são:

- Identificação de oportunidades de recuperação de receitas
- Detecção de possíveis fraudes, inconsistências ou anomalias de consumo e faturamento
- Identificação de padrões atípicos e comportamentos suspeitos
- Priorização de ações com maior potencial de retorno financeiro
- Estimativa de ganhos potenciais e cálculo de payback das ações recomendadas

---

## 2. Base de Dados

| Atributo | Valor |
|---|---|
| Arquivo fonte | `Dados_-_Estudo_Micromedição.xlsx` |
| Total de registros | 1.912 ligações |
| Colunas | 132 (incluindo histórico de 13 períodos) |
| Períodos históricos | 13 meses (mês corrente + 12 anteriores) |
| Tamanho do arquivo | ~1,3 MB |

### 2.1 Estrutura dos Dados

Cada linha representa uma ligação identificada por matrícula única. As informações disponíveis se dividem em dois grupos:

**Dados cadastrais:** situação da ligação (água e esgoto), tipo, marca e classe metrológica do hidrômetro, categoria tarifária e número de economias.

**Dados de consumo e faturamento por período:**

- `VOLUME_LIDO` — leitura acumulada registrada no hidrômetro (m³)
- `VOLUME_REAL` — consumo calculado a partir da diferença entre leituras consecutivas
- `VOLUME_FATURADO` — volume cobrado na fatura, que pode superar o real em função do mínimo tarifário
- `VALOR_AGUA`, `VALOR_ESGOTO`, `VALOR_TOTAL`, `VALOR_DESCONTOS` — componentes financeiros do faturamento

---

## 3. Premissas Técnicas Adotadas

Nos casos em que os dados disponíveis não foram suficientes para a análise direta, foram adotadas premissas técnicas documentadas abaixo. Todas estão baseadas em referências públicas ou em valores observados na própria base.

| ID | Premissa | Valor | Justificativa |
|---|---|---|---|
| P1 | Tarifa média da água | R$ 6,50/m³ | Referência SNIS 2023 para concessionárias estaduais |
| P2 | Consumo mínimo residencial | 10 m³/mês | Valor modal observado na base (VOLUME_FATURADO mínimo) |
| P3 | Custo de visita de campo | R$ 80,00/ligação | Estimativa de mercado (deslocamento + técnico) |
| P4 | Custo de troca de hidrômetro | R$ 250,00/unidade | Estimativa para hidrômetro Unijato 3/4" Classe B |
| P5 | Taxa de conversão (visita para recuperação) | 60% | Benchmark de concessionárias similares |
| P6 | Taxa de recuperação em adulteração | 80% | Após troca do hidrômetro e regularização cadastral |
| P7 | Mínimo tarifário modal | R$ 51,77/mês | Valor mais frequente observado na base (moda de VALOR_TOTAL) |

---

## 4. Qualidade dos Dados

| Campo | Nulos | % | Avaliação |
|---|---|---|---|
| SIT._LIG_AGUA | 15 | 0,8% | Aceitável |
| SIT._LIG_ESGOTO | 36 | 1,9% | Aceitável |
| NUMERO_HIDROMETRO | 82 | 4,3% | Requer atenção — ligações sem hidrômetro cadastrado |
| CATEGORIA_PRINCIPAL | 17 | 0,9% | Aceitável |
| DATA_INSTALACAO_HIDROMETRO | 82 | 4,3% | Correlacionado com os nulos de hidrômetro |

De forma geral, a base apresenta boa integridade. Os campos críticos para a análise — matrícula, situação da ligação e volumes — não apresentam lacunas significativas. Os registros nulos em hidrômetro correspondem, em sua maioria, a ligações sem medição instalada, o que é esperado e identificável como anomalia operacional.

---

## 5. Perfil da Base

| Indicador | Valor |
|---|---|
| Total de ligações | 1.912 |
| Ligações ativas (água) | 1.815 (94,9%) |
| Ligações inativas | 97 (5,1%) |
| Categorias tarifárias | Residencial, Comercial, Industrial, Pública |
| Volume real total (13 meses) | 849.015 m³ |
| Volume faturado total (13 meses) | 983.338 m³ |
| Faturamento total (13 meses) | R$ 12.476.887,97 |

### 5.1 Distribuição por Categoria

| Categoria | Ligações | Faturamento | Consumo Médio/mês |
|---|---|---|---|
| Residencial | 1.611 (88,8%) | R$ 9.486.203 (76,0%) | 34,3 m³ |
| Comercial | 128 (7,1%) | R$ 2.114.783 (16,9%) | 52,5 m³ |
| Industrial | 66 (3,6%) | R$ 866.547 (6,9%) | 48,7 m³ |
| Pública | 4 (0,2%) | R$ 9.353 (0,1%) | 26,8 m³ |

O perfil da base é predominantemente residencial, o que é consistente com o padrão típico de concessionárias de médio porte. O segmento comercial, embora represente apenas 7,1% das ligações, contribui com 16,9% do faturamento, evidenciando um ticket médio significativamente superior ao residencial.

---

## 6. Anomalias Detectadas

### 6.1 Grupo A — Consumo Zero Persistente (3 meses ou mais)

155 ligações ativas registraram consumo real igual a zero por pelo menos três meses do período analisado.

| Severidade | Qtde | Critério |
|---|---|---|
| Crítica | 16 | 9 ou mais meses zerados |
| Alta | 58 | 6 a 8 meses zerados |
| Média | 81 | 3 a 5 meses zerados |

As hipóteses mais prováveis para esse comportamento são: hidrômetro travado, danificado ou adulterado por paralisia do medidor; imóvel desocupado sem atualização cadastral; vazamento interno que não passa pelo medidor; ou erro sistemático de leitura.

O faturamento cobrado a essas ligações no período totaliza R$ 584.368,02, integralmente pela tarifa mínima.

---

### 6.2 Grupo B — Possível Adulteração de Hidrômetro

11 ligações apresentaram diferença superior a 5.000 m³ entre `VOLUME_LIDO` (leitura acumulada no contador) e `VOLUME_REAL` (consumo calculado). Os valores identificados chegam próximos a 999.422 m³, o que sugere retorno do contador ao zero — técnica conhecida no setor como "dar volta no hidrômetro" e classificada como fraude contra a concessionária.

| Matrícula | GAP (m³) | Categoria |
|---|---|---|
| 1356481-1 | 999.412 | Residencial |
| 1374047-4 | 996.058 | Residencial |
| 1373442-3 | 995.397 | Residencial |
| 1363533-6 | 992.115 | Industrial |
| 1220803-5 | 992.080 | Industrial |

O faturamento associado a essas ligações soma R$ 1.051.166,75. Esses casos exigem inspeção presencial prioritária e, dependendo da confirmação em campo, registro de ocorrência formal.

---

### 6.3 Grupo C — Alto Consumo Atípico

138 ligações registraram consumo anual acima do limite estatístico calculado pelo método IQR (Q3 + 3 × IQR = 838 m³/ano). As hipóteses incluem vazamento interno ou no ramal não detectado, categoria tarifária cadastrada de forma incorreta, consumo legítimo de grandes usuários como indústrias ou condomínios, e desvio de água.

O faturamento associado a esse grupo é de R$ 7.026.381,95 e exige análise individualizada antes de qualquer ação, dado que parte dos casos pode ser consumo legítimo.

---

### 6.4 Grupo D — Ligações Inativas com Faturamento Ativo

26 ligações com situação cadastral "Cancelada", "Cortada" ou "Suprimida" continuaram gerando faturamento no período analisado.

Essa inconsistência representa risco em três frentes: cobrança indevida ao usuário com consequente passivo de contestação; risco de autuação regulatória; e impacto nos indicadores de qualidade reportados ao SNIS e à agência reguladora.

O valor total faturado indevidamente soma R$ 52.538,67.

---

### 6.5 Grupo E — Faturamento Sem Consumo Registrado

8 ligações ativas apresentaram volume real igual a zero em todos os períodos, mas continuaram sendo faturadas. A cobrança sem base de consumo registrado totaliza R$ 8.435,90 e pode indicar falha no sistema de faturamento ou ausência de leitura válida.

---

## 7. Plano de Ações e Estimativa de Payback

### 7.1 Resumo das Ações

| Ação | Qtde | Custo | Receita 12m | Payback | ROI |
|---|---|---|---|---|---|
| Ação 1 — Inspeção: Consumo Zero | 155 | R$ 12.400 | R$ 57.775 | 2,6 meses | 4,7x |
| Ação 2 — Troca: Hidrômetro Anômalo | 11 | R$ 3.630 | R$ 10.877 | 4,0 meses | 3,0x |
| Ação 3 — Regularização: Inativas Faturando | 26 | R$ 2.080 | R$ 52.539* | < 1 mês | 25,3x |
| **Total** | **192** | **R$ 18.110** | **R$ 121.191** | **1,8 meses** | **6,7x** |

*A Ação 3 tem impacto financeiro imediato, pois cessa cobranças irregulares e elimina o risco de autuação.

### 7.2 Ordem de Prioridade

**Prioridade 1 — Imediata (até 30 dias)**  
Regularização das 26 ligações inativas com faturamento ativo. O risco regulatório associado e o impacto financeiro imediato justificam a execução antes das demais ações.

**Prioridade 2 — Curto prazo (até 60 dias)**  
Inspeção presencial e substituição dos 11 hidrômetros com leitura anômala. A gravidade dos casos e o volume potencial de desvio tornam essa ação urgente.

**Prioridade 3 — Médio prazo (até 90 dias)**  
Campanha de inspeção das 155 ligações com consumo zero persistente. O maior volume de casos exige planejamento de campo e alocação de equipe.

**Prioridade 4 — Monitoramento contínuo**  
Acompanhamento mensal dos outliers de consumo (Grupo C), com análise individualizada de cada caso antes de qualquer intervenção.

---

## 8. Análise do Parque de Hidrômetros

| Tipo | Qtde | % |
|---|---|---|
| Unijato | 1.348 | 81,8% |
| Unijato Pré-equipado | 284 | 17,2% |
| Multijato | 136 | 8,3% |
| Ultrassônico | 62 | 3,8% |

| Classe Metrológica | Qtde | Característica |
|---|---|---|
| Classe B | 1.499 (91,0%) | Padrão residencial |
| Classe A | 276 (16,7%) | Menor sensibilidade a baixos fluxos |
| Classe C | 55 (3,3%) | Alta precisão |

A predominância de hidrômetros Classe B é coerente com o perfil majoritariamente residencial da base. Recomenda-se verificar se ligações com alto consumo comercial ou industrial estão equipadas com classe metrológica adequada, preferencialmente Classe C, para garantir maior precisão de medição nesses pontos.

---

## 9. Conclusões e Recomendações

### 9.1 Principais Achados

A análise identificou que 8,1% das ligações ativas apresentam algum tipo de anomalia detectável. O potencial de recuperação de receita é de R$ 121.191 em 12 meses, com investimento estimado de R$ 18.110, resultando em ROI de 6,7x e payback médio de 1,8 meses.

Os 11 casos de possível adulteração de hidrômetro merecem atenção imediata pela gravidade da irregularidade. As 26 ligações inativas com faturamento ativo configuram um risco regulatório que deve ser endereçado antes de qualquer outra ação.

### 9.2 Recomendações Estratégicas

Implementar uma rotina mensal de verificação de qualidade de dados com geração automática de alertas para os padrões identificados neste estudo — consumo zero prolongado, gaps de leitura e inconsistências cadastrais.

Integrar os indicadores de anomalia ao dashboard comercial, de modo que a equipe de campo receba listas de priorização atualizadas sem necessidade de análise manual.

Estruturar um programa formal de combate a fraudes com equipe dedicada, metas de recuperação e rastreabilidade das ações executadas.

Revisar o processo de atualização cadastral para garantir que ligações cortadas, canceladas ou suprimidas não permaneçam ativas nos sistemas de faturamento.

Avaliar a substituição progressiva dos hidrômetros Classe A instalados em grandes consumidores, priorizando os casos com histórico de consumo elevado ou irregular.

---

## 10. Ferramentas Utilizadas

| Ferramenta | Finalidade |
|---|---|
| Python 3 + Pandas | Limpeza, tratamento e análise exploratória |
| Plotly Express | Visualizações interativas nos notebooks |
| SQL (DuckDB) | Queries de negócio documentadas |
| Power BI | Dashboard executivo |
| Jupyter Notebook | Documentação da análise |
| Git | Versionamento do projeto |

---

*Relatório elaborado como parte do desafio técnico para vaga de Analista de Dados. Os dados utilizados são hipotéticos e de uso exclusivo para fins de avaliação. As premissas adotadas estão detalhadas na Seção 3.*
