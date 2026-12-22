# Auto Parts Sales Analytics

An end-to-end sales analytics project focused on exploring auto-parts sales, customer and dealer behaviour, product performance, promotions, returns, order fulfilment, regional performance, and executive-level KPIs using PostgreSQL.

## Project overview

This repository contains SQL analysis files organised into two groups:

- **Analysis queries** — focused business questions and exploratory/analytical SQL.
- **Functional requirement (FR) delivery queries** — consolidated SQL aligned to the project's seven functional areas, including an executive KPI view layer.

The project requirements document is available in [docs/Analytics_Requirements.pdf](docs/Analytics_Requirements.pdf).

## Business questions covered

| Area | What is analysed |
|---|---|
| Revenue trends | Monthly revenue, month-over-month and year-over-year movement, average order value, revenue by channel and region, discount and cancellation impact |
| Sales channels and order funnel | Order funnel performance, conversion and cancellation rates, shipping and delivery cycle times, delayed and returned shipments |
| Customers and dealers | RFM segmentation, customer lifetime value, cohort retention, dealer credit utilisation, acquisition channel performance |
| Products and categories | Category hierarchy, product revenue and margins, Pareto contribution, OEM vs. non-OEM, price-change effects, vehicle make/model performance |
| Promotions and returns | Promotion redemption, discount depth, promoted vs. non-promoted performance, return/refund rates and return reasons |
| Representatives, regions and warehouses | Sales representative rankings, regional comparisons, warehouse utilisation and warehouse return rates |
| Executive KPI layer | PostgreSQL views intended to make key sales, customer, dealer, product, funnel, representative, regional and warehouse metrics easier to consume |

## Repository structure

```text
auto-parts-sales-analysis/
├── README.md
├── docs/
│   └── Analytics_Requirements.pdf
└── sql/
    ├── analysis/
    │   └── Focused business-question SQL files
    └── delivery/
        ├── Findings.sql
        ├── FR01_Revenue_trend.sql
        ├── FR02_Sales_channel_and_Order _funnel_performance.sql
        ├── FR03_Customer_And_Sales_Dealer_Analytics.sql
        ├── FR04_Product_and_Category_Sales_Performance.sql
        ├── FR05_Promotion _and_Return_Impact_on_Ssales.sql
        ├── FR06_Sales_Performance_Representatives_Regions_and_Warehouses.sql
        └── FR07_Executive_Sales_KPI_View_Layer.sql
```

## Technology

- PostgreSQL
- SQL (including aggregations, joins, CTEs, window functions, recursive queries, date analysis, cohort analysis, RFM segmentation, and analytical views)

## Getting started

1. Install PostgreSQL and create a database for the project.
2. Restore the supplied PostgreSQL custom-format database dump if you have received it separately.
3. Open the SQL files in `sql/analysis/` or `sql/delivery/` using pgAdmin, DBeaver, or psql.
4. Review each file's comments and table/column references before execution.
5. Run the queries against the matching source schema.

> **Database file note:** The PostgreSQL custom-format dump (`auto_parts_analytics.db`) is approximately 229 MB and is not included in this repository. GitHub's regular Git file handling is not suitable for this large database artifact. Obtain or restore the dump separately before running queries.

## Findings

The supplied `sql/delivery/Findings.sql` contains the project's reported business findings. Treat those findings as analysis outputs supplied with the project; they have not been independently re-executed or validated as part of this repository publication.

## Validation notes

The SQL files are preserved as supplied. They have not all been executed end-to-end against a restored database as part of publication. In particular, review the view definitions in `FR07_Executive_Sales_KPI_View_Layer.sql` for repeated view names before executing the full script.

## Project purpose

This project demonstrates how SQL can be used to translate sales and operational data into business-oriented metrics and analysis that support commercial, customer, product, and fulfilment decisions.
