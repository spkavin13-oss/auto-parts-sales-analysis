# Auto Parts Sales Analytics

An end-to-end sales analytics project exploring auto-parts sales, customer and dealer behaviour, product performance, promotions, returns, order fulfilment, regional performance, and executive-level KPIs using PostgreSQL.

## Project overview

This repository contains 44 SQL files organised into two groups:

- **Analysis queries** — focused business questions and exploratory / analytical SQL.
- **Functional requirement (FR) delivery queries** — SQL deliverables aligned to the seven functional areas in the requirements specification.

The supplied requirements specification is available as a readable [Markdown document](docs/Analytics_Requirements.md). The original PDF is not included in this repository; it remains available in the conversation source files.

## Business areas covered

| Area | Analysis |
|---|---|
| Revenue trends | Monthly revenue, MoM / YoY growth, average order value, revenue by channel and region, discount and cancellation impact |
| Channels and order funnel | Funnel performance, conversion and cancellation rates, shipping and delivery cycle times, delayed and returned shipments |
| Customers and dealers | RFM segmentation, approximate CLV, cohort retention, dealer credit utilisation, acquisition channels |
| Products and categories | Category hierarchy, product revenue and margins, Pareto contribution, OEM vs. non-OEM, price-change effects, vehicle make / model performance |
| Promotions and returns | Promotion redemption, discount depth, promoted vs. non-promoted performance, return / refund rates and reasons |
| Representatives, regions and warehouses | Sales representative rankings, regional comparisons, warehouse utilisation and return rates |
| Executive KPI layer | Reusable SQL view layer for monthly sales, customers, dealers, products, funnel, representatives, regions and warehouses |

## Repository structure

```text
auto-parts-sales-analysis/
├── README.md
├── docs/
│   └── Analytics_Requirements.md
└── sql/
    ├── analysis/   # 36 focused analysis SQL files
    └── delivery/   # 8 functional requirement deliverables
```

## Technology and techniques

- PostgreSQL
- SQL joins and aggregations
- CTEs and recursive CTEs
- Window functions (LAG, NTILE, RANK / DENSE_RANK)
- Date bucketing, cohort analysis and RFM segmentation
- Pareto / cumulative contribution analysis
- Analytical views

## Getting started

1. Install PostgreSQL and create a database for the project.
2. Restore the supplied PostgreSQL custom-format database dump if you have received it separately.
3. Open the SQL files in `sql/analysis/` or `sql/delivery/` using pgAdmin, DBeaver, or psql.
4. Review each file's comments and table / column references before execution.
5. Run the queries against the matching source schema.

> **Database note:** The PostgreSQL custom-format dump (`auto_parts_analytics.db`) is approximately 229 MB and is not included in this repository. Obtain or restore it separately before running the queries.

## Findings and validation

- `sql/delivery/Findings.sql` contains the project's reported business findings. These are supplied project conclusions and have not been independently re-executed as part of publication.
- The SQL files are preserved as supplied and have not all been executed end-to-end against a restored database.
- Review the view definitions in `FR07_Executive_Sales_KPI_View_Layer.sql` for repeated view names before executing the full script.

## Project purpose

Demonstrate how SQL can translate sales and operational data into business-oriented metrics supporting commercial, customer, product, and fulfilment decisions.
