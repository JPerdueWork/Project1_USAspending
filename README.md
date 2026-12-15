# USAspending Contract Analytics Pipeline

A Medallion data pipeline (`Bronze → Silver → Gold → SQL Server`) that pulls Department of Transportation federal contract awards and transactions from the USAspending API, pairs them with the client's July 1–June 30 fiscal calendar, answers nine spending and lifecycle questions, and loads the results into SQL Server with reporting views and charts.

## Pipeline Overview

```text
ingestion.ipynb
  ├─ USAspending API (awards & transactions, threaded + retries)
        │
        ▼
Bronze (raw extracts)
  ├─ data/bronze/bronze_awards_YYYY-MM-DD.json
  └─ data/bronze/bronze_transactions_YYYY-MM-DD.json
        │
        ▼  bronzetosilver.ipynb
Silver (cleaned, typed, deduplicated CSVs)
  ├─ data/silver/silver_calendar_YYYY-MM-DD.csv      (PK: calendar_date)
  ├─ data/silver/silver_awards_YYYY-MM-DD.csv        (PK: generated_internal_id)
  └─ data/silver/silver_transactions_YYYY-MM-DD.csv  (PK: transaction_pk)
        │
        ▼  silvertogold.ipynb
Gold (tables shaped around client questions Q1–Q9)
  └─ data/gold/gold_q*.csv
        │
        ▼  goldtosql.ipynb + sql/gold_schema_and_views.sql
SQL Server (gold schema: tables, lookups, vw_q1_* – vw_q9_*)
        │
        ▼  gold_visualizations.ipynb
Charts (reports/figures/q1_*.png – q9_*.png)
```

## Project Layout

```text
├── data/
│   ├── bronze/                  # Date-stamped raw JSON extracts
│   ├── silver/                  # Cleaned, deduplicated Silver CSVs
│   ├── gold/                    # Question-level Gold CSVs
│   └── log/pipeline.log         # Run and error logs
├── sql/
│   └── gold_schema_and_views.sql
├── reports/
│   └── figures/                 # Exported 300 DPI PNG charts
├── ingestion.ipynb              # Pulls USAspending awards & transactions to Bronze
├── bronzetosilver.ipynb         # Cleans, types & deduplicates Bronze into Silver CSVs
├── silvertogold.ipynb           # Joins & aggregates Silver into Gold CSVs
├── goldtosql.ipynb              # Deploys SQL schema/views & loads Gold CSVs
└── gold_visualizations.ipynb    # Reads SQL Server views & renders charts
```

## Setup & Running

1. Install Python dependencies (uses `python -m pip` in case Windows Application Control blocks standalone `pip.exe`):

   ```powershell
   python -m pip install requests pandas numpy matplotlib sqlalchemy pyodbc
   ```

2. Create the target database in SQL Server Management Studio (SSMS):

   ```sql
   CREATE DATABASE USAspending_Gold;
   ```

3. Run the notebooks in order from the project root:
   1. `ingestion.ipynb` — pulls USAspending awards and transactions into `data/bronze/`.
   2. `bronzetosilver.ipynb` — cleans, types, and deduplicates the latest Bronze extracts and fiscal calendar into `data/silver/`.
   3. `silvertogold.ipynb` — validates Silver key uniqueness, joins/aggregates Q1–Q9, and writes CSVs to `data/gold/`.
   4. `goldtosql.ipynb` — runs `sql/gold_schema_and_views.sql` and loads all 11 Gold CSVs into SQL Server.
   5. `gold_visualizations.ipynb` — queries `gold.vw_q1_*` through `gold.vw_q9_*` and saves PNG charts to `reports/figures/`.

