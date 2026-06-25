# Bank Customer Risk & Profitability Dashboard

**SQL · Tableau · Excel · PostgreSQL**

An end-to-end banking analytics project that analyses a simulated retail-banking
portfolio to assess **credit risk**, **loan exposure**, **expected loss** and
**customer profitability** — and presents the findings in an interactive
Tableau dashboard.

> ⚠️ **Note:** All data in this project is **synthetic / simulated** and was
> generated for portfolio purposes only. It does not represent any real bank,
> customer or financial institution.

---

## 📊 Live Dashboard

**[👉 View the interactive dashboard on Tableau Public](https://public.tableau.com/app/profile/wen.jie.oh/viz/BankCustomerRiskProfitabilityDashboard/RiskDashboard)**

*(Replace with your final link if it changes.)*

---

## 🎯 Project Overview

Acting as a banking data analyst, I built a full analytics pipeline to answer two
questions a bank cares about most:

1. **Which customers and products carry the most credit risk?**
2. **Which customers and segments are most profitable?**

The project covers the complete workflow: **data generation → database →
SQL analysis → BI dashboard → documentation.**

---

## 🛠️ Tech Stack

| Stage | Tool |
|-------|------|
| Data generation | Python (pandas, numpy) |
| Database & analysis | PostgreSQL (SQL) |
| Visualisation | Tableau Public |
| Documentation | Excel (data dictionary + KPI definitions) |

---

## 🗂️ Dataset

Three related tables generated with realistic, intentionally-correlated patterns
(default behaviour is linked to credit score, debt-to-income ratio, loan size and
employment status).

| Table | Rows | Description |
|-------|------|-------------|
| `customers` | 5,000 | Demographics, income, credit score, segment |
| `loans` | 6,259 | Loan type, amount, balance, default flag |
| `transactions` | 50,028 | Deposits, withdrawals, fees, interest |

Full field-level documentation is in the
[data dictionary](./excel/Bank_Data_Dictionary_and_KPIs.xlsx).

---

## 🔍 Key Analysis & Findings

### 1. Credit score strongly predicts default
Default rate falls sharply as credit score rises — the lowest band defaults at
roughly **6× the rate** of the highest band.

| Credit Band | Default Rate |
|-------------|--------------|
| Poor (<580) | 15.5% |
| Fair (580–669) | 6.9% |
| Good (670–739) | 4.9% |
| Excellent (740+) | 2.6% |

### 2. Employment status matters
Unemployed customers default at **33.6%** — more than three times the rate of
employed customers (10.2%).

### 3. Risk is highly concentrated in mortgages
Using the industry-standard **Expected Loss** framework:

```
Expected Loss (EL) = PD × LGD × EAD
  PD  = probability of default (historical default rate)
  LGD = loss given default (45% industry assumption)
  EAD = exposure at default (outstanding balance)
```

Mortgages account for roughly **94% of total expected loss** (~£23.8M of ~£25.3M),
driven by both the largest exposure (£210.8M) and the highest default rate in the
simulated portfolio.

### 4. Customer profitability
Retail is the largest segment by total revenue, while Premier customers show the
highest revenue *per customer* — useful for prioritising relationship management.

---

## 📈 Dashboard Pages

The Tableau dashboard presents four views:

- **Default Rate by Credit Score Band** — validates credit score as a risk predictor
- **Expected Loss by Product** — quantifies risk in £ using EL = PD × LGD × EAD
- **Loan Exposure & Default Rate by Product** — exposure (bar length) vs risk (colour)
- **Loan Exposure by Customer Segment** — where exposure sits across segments

---

## 📁 Repository Structure

```
bank-risk-profitability-dashboard/
├── data/                  # Simulated CSV datasets
│   ├── customers.csv
│   ├── loans.csv
│   └── transactions.csv
├── scripts/
│   └── generate_data.py   # Python data generator
├── sql/
│   ├── 01_create_tables.sql   # Schema (PK/FK)
│   └── 02_analysis.sql        # 7 analysis queries
├── tableau_data/          # Aggregated CSVs exported for Tableau
├── excel/
│   └── Bank_Data_Dictionary_and_KPIs.xlsx
└── README.md
```

---

## ▶️ How to Reproduce

1. **Generate the data**
   ```bash
   pip install pandas numpy
   python scripts/generate_data.py
   ```
2. **Create the database and load data** (PostgreSQL)
   ```bash
   createdb bank_analytics
   psql -d bank_analytics -f sql/01_create_tables.sql
   psql -d bank_analytics -c "\copy customers FROM 'data/customers.csv' WITH (FORMAT csv, HEADER true);"
   psql -d bank_analytics -c "\copy loans FROM 'data/loans.csv' WITH (FORMAT csv, HEADER true);"
   psql -d bank_analytics -c "\copy transactions FROM 'data/transactions.csv' WITH (FORMAT csv, HEADER true);"
   ```
3. **Run the analysis**
   ```bash
   psql -d bank_analytics -f sql/02_analysis.sql
   ```
4. **Open the dashboard** via the Tableau Public link above.

---

## ⚠️ Limitations & Assumptions

- All data is **simulated**; relationships were modelled, not observed.
- LGD is fixed at a **45% industry assumption** rather than estimated from data.
- In this synthetic dataset, mortgages show the *highest* default rate because
  default probability was linked to loan size. In a real secured-lending
  portfolio, mortgages typically default **less** due to collateral — this is a
  property of the simulation and is acknowledged transparently.

---

## 👤 Author

**Wen Jie Oh** — Economics undergraduate, aspiring Data / Risk / Finance Analyst.
