# Sales Analytics – Requirements Specification

**Document ID:** SRS-SALES-2026-01  
**Version:** v1.0  
**Status:** DRAFT – ISSUED

This Markdown copy is a text transcription of the supplied seven-page requirements PDF. Functional requirement labels, priorities, business questions, acceptance criteria, and primary-table references are retained.

## FR-1 — Revenue & Sales Trend Analysis (MUST)

Establish the top-line revenue baseline and show how it moves across channel, region and time — the number every other module gets checked against.

### Business questions
- Total recognised revenue by year and month, with MoM and YoY growth.
- Average order value and order volume by channel — Dealer vs. Retail vs. Online.
- Revenue leaders and laggards by region.
- Revenue lost to cancellations, and discount rate as a % of gross.

### Acceptance criteria
- MoM / YoY growth computed with window functions (LAG), not self-joins.
- Cancelled orders excluded from revenue and separately quantified as leakage.
- Channel × region matrix produced.
- Discount expressed as a % of gross, not only an absolute figure.

**Primary tables:** sales_orders · sales_order_lines · dealers · warehouses · retail_customers

**Techniques noted:** Window Functions · Date Bucketing · ROLLUP

## FR-2 — Sales Channel & Order Funnel Performance (MUST)

Compare how Dealer, Retail and Online actually perform, and trace the order lifecycle from placement to delivery or cancellation.

### Business questions
- Order-status funnel — what share of orders reach Confirmed, Shipped, and Delivered, and what share end in Cancelled?
- Average order-to-ship and order-to-delivery cycle time by channel, from shipments.
- Shipment status distribution (Delayed / Returned) and its relationship to channel and region.
- Channel-wise order conversion & cancellation rate.

### Acceptance criteria
- Funnel stage transition rates computed relative to total orders entering the pipeline, not just final-status counts.
- Cycle time calculated per order and aggregated (avg/median), not derived from pre-aggregated numbers.
- Cancelled orders analysed as a distinct funnel exit, never merged into the Delivered denominator.

**Primary tables:** sales_orders · shipments

**Techniques noted:** CASE / FILTER · Funnel · Date-Diff

## FR-3 — Customer & Dealer Sales Analytics (MUST)

Turn the two customer masters — dealers and retail customers — into a segmentation the business can actually act on.

### Business questions
- RFM segments for retail customers — who sits in the top decile?
- An approximate CLV per customer and per segment.
- Cohort retention by signup month — what share of a cohort is still ordering N months on?
- How does dealer tier performance differ in terms of average credit limit, average delivered revenue per dealer, and credit utilisation?
- Which acquisition_channel produces the highest-value customers?

### Acceptance criteria
- RFM scored with quantile logic (NTILE), not arbitrary manual cutoffs.
- Cohort retention is reported by signup month, months since signup, and retention percentage.
- Dealer tier analysis reconciles credit_limit against realised order value.

### RFM segment definitions in the specification

| Segment | R Score | F Score | M Score |
|---|---:|---:|---|
| Champion | 5 | 5 | 5 |
| Loyal | 4–5 | 3–5 | Any |
| Risk | 2–5 | 1–2 | Any |
| Lost | 1 | 1 | Any |
| Intermediate | Everything else | | |

**Primary tables:** retail_customers · sales_orders · dealers

**Techniques noted:** NTILE · Cohort Matrix · Self-Join

## FR-4 — Product & Category Sales Performance (MUST)

Identify what sells, what's actually profitable once cost is accounted for, and how pricing decisions have moved either.

### Business questions
- Analyze revenue and gross margin by category and sub-category using the part category hierarchy.
- Rank parts by revenue and calculate their cumulative contribution to total revenue, showing the top 100 parts by revenue.
- Identify the number and percentage of parts that collectively generate 80% of total revenue.
- Compare OEM vs non-OEM manufacturers by distinct parts sold, revenue, gross margin, and margin percentage.
- Analyze whether list price changes are associated with shifts in unit volume by comparing sales volume 30 days before and after each price change.
- Identify the top 25 vehicle makes and models by revenue generated from compatible parts.

### Acceptance criteria
- Category relationships resolved dynamically through a recursive CTE.
- Pareto analysis uses a running cumulative-percentage window function.
- Margin uses the part's cost_price at time of sale, not just current list price.

**Primary tables:** parts · part_categories · manufacturers · sales_order_lines · price_history · part_vehicle_compatibility · vehicle_models

**Techniques noted:** Recursive CTE · Cumulative % · Self-Join

## FR-5 — Promotions & Returns Impact on Sales (SHOULD)

Quantify what promotional discounting is actually buying the business in incremental sales, and how much return activity is eroding net revenue.

### Business questions
- Promo-code redemption rate and average discount depth (discount_amount ÷ subtotal) by promotion.
- Does promoted order value/volume outperform non-promoted, net of the discount given?
- Return rate by category and channel, and its dollar impact on net sales (refund_amount).
- Most common return reasons, and which products or channels concentrate them.

### Acceptance criteria
- Promo lift measured net of discount_amount, not gross order value.
- Return rate and refund impact reported at both channel and category grain.
- Return-reason distribution reported as a ranked breakdown.

**Primary tables:** sales_orders · sales_order_lines · promotions · returns · return_lines

**Techniques noted:** CASE Attribution · FILTER · Ratio Metrics

## FR-6 — Sales Performance – Representative, Regions and Warehouses (SHOULD)

Rank internal sales performance by employee and warehouse to identify who is driving — or dragging on — revenue.

### Business questions
- List the top 10 sales representatives ranked by realised revenue.
- Rank top 3 regions based on average order value.
- List all warehouses ranked by utilization rate (highest first).
- Find and list out warehouses by return rate.

### Acceptance criteria
- Tied reps must share a rank, with the earlier employee listed first.

**Primary tables:** sales_orders · employees · warehouses

**Techniques noted:** RANK / DENSE_RANK · Conditional Aggregation

## FR-7 — Executive Sales KPI View Layer (MUST)

Consolidate FR-1 through FR-6 into a small, reusable set of SQL views a Sales Operations leadership audience could be handed directly — the deliverable the rest of this document builds toward.

### Required views
- Monthly Sales Performance Growth
- Customer Segments
- Dealers Performance by Credit Utilization
- Product & Category Performance
- Sales Order Funnel Performance
- Sales Representatives Performance
- Regional & Warehouse Performance

### Acceptance criteria
- Each view is independently queryable with a plain SELECT * and returns a documented grain.
- Views reuse FR-1...FR-6 logic rather than re-deriving it differently.

**Technique noted:** CREATE VIEW
