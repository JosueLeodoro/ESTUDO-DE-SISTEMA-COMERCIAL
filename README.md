# Desafio — Análise do Sistema Comercial de Saneamento

> Estudo técnico e estratégico de base de dados comercial de uma concessionária de saneamento,  
> com foco em recuperação de receitas, detecção de anomalias e priorização de ações de campo.

---

## Estrutura do Projeto

```
desafio-saneamento-analytics/
│
├── 01_dados/
│   ├── raw/                          ← Dados originais (não modificados)
│   │   └── Dados_Estudo_Micromedicao.xlsx
│   └── processed/                    ← Dados tratados e outputs
│       ├── base_tratada.xlsx
│       ├── anomalias_detectadas.xlsx
│       └── plano_recuperacao_receita.xlsx
│
├── 02_python/                     ← Scripts Python de análise
│   ├── 01_limpeza_eda.py             ← Limpeza + Análise Exploratória
│   ├── 02_anomalias_fraudes.py       ← Detecção de Anomalias
│   └── 03_recuperacao_receita_payback.py  ← Plano de Recuperação
│
├── 03_powerbi/                    ← Guia e especificação do dashboard
│   └── GUIA_POWERBI.md              ← DAX, Power Query, layout completo
│
├── 04_sql/                        ← Queries SQL documentadas
│   └── queries_analise.sql           ← 10 queries de negócio
│
├── 05_relatorio/                  ← Outputs e relatório final
│   ├── fig_01_eda.png               ← Análise Exploratória
│   ├── fig_02_anomalias.png         ← Detecção de Anomalias
│   ├── fig_03_recuperacao_receita.png ← Plano de Recuperação
│   └── relatorio_tecnico.md         ← Relatório técnico completo
│
└── README.md                         ← Este arquivo
```

---

## Objetivos da Análise

| Objetivo | Status |
|---|---|
| Identificação de oportunidades de recuperação de receitas | Concluído |
| Detecção de possíveis fraudes e anomalias | Concluído |
| Identificação de padrões atípicos | Concluído |
| Priorização de ações por potencial de retorno | Concluído |
| Estimativa de ganhos e payback | Concluído |

---

## Principais Achados

| Indicador | Valor |
|---|---|
| Total de ligações analisadas | 1.912 |
| Faturamento total (12 meses) | R$ 12.476.887,97 |
| Ligações com anomalia detectada | 192 (8,1% da base ativa) |
| Potencial de recuperação (12m) | R$ 121.191 |
| Investimento necessário | R$ 18.110 |
| **ROI consolidado** | **6,7x** |
| Payback médio | 1,8 meses |

### Grupos de Anomalia

| Grupo | Descrição | Qtde | Valor |
|---|---|---|---|
| A | Consumo Zero Persistente (≥ 3 meses) | 155 | R$ 584.368 |
| B | Possível Adulteração de Hidrômetro | 11 | R$ 1.051.167 |
| C | Alto Consumo Atípico (Outlier) | 138 | R$ 7.026.382 |
| D | Ligação Inativa com Faturamento | 26 | R$ 52.539 |
| E | Faturamento Sem Consumo Real | 8 | R$ 8.436 |

---

### Ordem de execução
```bash
# 1. Análise Exploratória (gera base_tratada.xlsx)
python 02_python/01_limpeza_eda.py

# 2. Detecção de Anomalias (gera anomalias_detectadas.xlsx)
python 02_python/02_anomalias_fraudes.py

# 3. Plano de Recuperação (gera plano_recuperacao_receita.xlsx)
python 02_python/03_recuperacao_receita_payback.py
```

### SQL com DuckDB
```python
import duckdb
conn = duckdb.connect()


##  Premissas Técnicas

| ID | Premissa | Valor |
|---|---|---|
| P1 | Tarifa média da água | R$ 6,50/m³ (SNIS 2023) |
| P2 | Consumo mínimo residencial | 10 m³/mês |
| P3 | Custo de visita de campo | R$ 80,00/ligação |
| P4 | Custo de troca de hidrômetro | R$ 250,00/unidade |
| P5 | Taxa de conversão (visita → recuperação) | 60% |
| P6 | Mínimo tarifário modal | R$ 51,77/mês |

---

## Ferramentas Utilizadas

- **Python 3** — Pandas, NumPy, Matplotlib, Seaborn
- **SQL** — DuckDB / SQLite compatível
- **Power BI** — Dashboard executivo (guia incluído)
- **Git** — Versionamento

---

## Sobre o Projeto

Desenvolvido como parte do processo seletivo para **Analista de Dados** em empresa do setor de saneamento.  
Os dados utilizados são hipotéticos e de uso exclusivo para fins de avaliação técnica.
