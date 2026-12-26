# ☕ Rumwala Coffee Sales Dashboard
 
An end-to-end sales analysis for Rumwala, from raw CSV files to an interactive Power BI report, using PostgreSQL as the data source.
 
**Tools:** PostgreSQL · SQL · Power Query · DAX · Power BI
 
## Project Overview
 
This project turns transaction records into answers to practical business questions:
 
- How are revenue and transactions trending?
- When is the store busiest?
- Which products and categories drive sales, and which need review?
- How do the sales channels (Offline, GoFood, ShopeeFood) compare?
 
## Workflow
 
```mermaid
flowchart LR
    A[CSV files] --> B[(PostgreSQL)]
    B --> C[Power BI import]
    C --> D[Data model and DAX]
    D --> E[Dashboard]
```
 
1. Loaded three CSV files into a PostgreSQL database named `rumwala`.
2. Imported the tables into Power BI.
3. Built the relationships, calculated columns and DAX measures.
4. Designed two report pages: sales overview and product performance.
 
## Dataset
 
Period: **1 January – 30 November 2026**. Currency: Indonesian Rupiah (IDR).
 
| Dataset | Description | Records |
|---|---|---:|
| [orders](../01-data-cleaning/data/cleaning/orders%28clean%29.csv) | Transaction-level data, including order date, time, sales, channel, payment method, and total_amount | 1,365 |
| [order_details](../01-data-cleaning/data/cleaning/order_details%28clean%29.csv) | Transaction details contaiining  purchased products, quantities, unit prices, and subtotals. | 2,368 |
| [master_menu](../01-data-cleaning/data/cleaning/master_menu%28clean%29.csv) | Product references data containing menu names, categories, and default prices | 23 menu items |
 
```mermaid
erDiagram
    orders ||--o{ order_details : contains
    master_menu ||--o{ order_details : "is sold in"
```
 
**Data quality:** order totals match the sum of their lines, and every line links to a valid order and menu item. Order time is missing in 8 orders and payment method in 3.
 
## Dashboard
 
<!-- Add Power BI screenshots to the images folder, then remove these comment markers.
![Sales overview](images/dashboard_overview.png)
![Product performance](images/dashboard_products.png)
-->

![Monthly Performance](./images/Business%20Performance%20Dashboard.jpg)
 
**Business Performance Dashboard:** KPI cards, monthly trend, transactions by hour, items sold by day and revenue by order type, with date, channel and payment filters.

![Product Performance](./images/Product%20Performance.jpg)
**Product performance:** best and lowest sellers, revenue by category, monthly category trend, category mix by channel and a detailed menu table.
 
## Key Metrics
 
| Total Revenue | Transactions | Items Sold | Average Order Value |
|---|---|---|---|
| Rp55,056,000 | 1,365 | 2,706 | Rp40,334 |
 
## Insights
 
The charts below were generated from the CSV data to highlight the main findings.
 
### Demand
 
January was the strongest month, with the highest revenue (Rp6,343,000) and the most transactions (157). Revenue was lowest in March (Rp3,940,000).
 
![Monthly transactions](./images/monthly%20revenue%20trend.jpg)
 
Evenings are the busiest period: 17:00–21:59 accounts for about 53% of timed orders, peaking at 19:00. Sunday leads all days with 278 transactions (20%).
 
![Transactions by hour](./images/transaction%20by%20hour.jpg)
 
### Products
 
- **Signature Coffee** generates 71.5% of revenue. Its six Kopi Susu variants account for 66% of units sold.
- **Kopi Susu Narika** sells the most units (317), while **Kopi Susu Ragnala** earns the most revenue (Rp7,056,000).
- **V60** (14 units) and **Japanese** (17 units) are the slowest sellers.
 
![Top products](images/top_products.png)
 
### Channels
 
| Channel | Transactions | Revenue | Share |
|---|---|---|---|
| Offline | 778 | Rp30,839,000 | 56.0% |
| GoFood | 369 | Rp14,946,000 | 27.1% |
| ShopeeFood | 218 | Rp9,271,000 | 16.8% |
 
## Recommendations
 
These are suggestions to test, based on sales data only (no cost or margin data).
 
1. Schedule enough staff and stock for the 17:00–21:00 rush and for Sundays.
2. Keep the Kopi Susu ingredients always available, and reduce reliance on one category by bundling it with Non Coffee items.
3. Review V60 and Japanese: check preparation cost and margin before promoting or removing them.
4. Trial off-peak promotions before 14:00.
 
## Repository Structure
 
```
├── data/        Source CSV files
├── sql/         Schema, import and validation scripts
├── powerbi/     Power BI report (.pbix) and DAX documentation
└── images/      Charts and screenshots
```
 
## How to Reproduce
 
1. Create the database and load the data from the repository root:
 
```bash
createdb rumwala
psql -d rumwala -f sql/01_schema.sql
psql -d rumwala -f sql/02_import.sql
psql -d rumwala -f sql/03_validation.sql
```
 
2. Open `powerbi/rumwala.pbix` in Power BI Desktop.
3. The report connects to `localhost:5432`, database `rumwala`. Change this under **Transform data → Data source settings** if needed, then refresh.
 
