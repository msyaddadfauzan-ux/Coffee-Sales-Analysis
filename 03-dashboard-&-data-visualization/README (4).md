# ☕ Rumwala — Coffee Shop Sales Dashboard

A Power BI dashboard that tracks business and product performance for Rumwala, **January–November 2026**.

**Tools:** PostgreSQL · Power BI · Power Query · DAX

## Business Questions
1. How do revenue and transactions change over time?
2. Which products and categories contribute the most, and which need review?
3. When, and through which channels, do customers order the most?

## KPI Summary
| Total Revenue | Transactions | Items Sold | Average Order Value |
|---|---|---|---|
| IDR 55,056,000 | 1,365 | 2,706 | ≈ IDR 40,334 |

## Dashboard Pages
- **Business Performance:** headline KPIs, monthly transaction trend, day-of-week patterns, order type mix, and filters for date, order type and payment method.
- **Product Performance:** best-selling item, Signature Coffee contribution, top and bottom products, sales by category, and a detailed menu table.

## Key Insights
- **Signature Coffee generates 71.5% of revenue**, all from six Kopi Susu variants. This is a strength and also a concentration risk.
- **Offline orders account for 56.0%** of revenue, GoFood for 27.1% and ShopeeFood for 16.8%.
- **Sunday is the busiest day**, with about 20% of all transactions.
- **52% of transactions happen between 17:00 and 21:59.**
- Revenue peaked in January (IDR 6.34 million) and was lowest in March (IDR 3.94 million).
- V60 and Japanese (Manual Brew) are among the weakest sellers.

**Monthly Revenue Trend**
<img width="940" height="280" alt="monthly revenue trend" src="https://github.com/user-attachments/assets/c3ace153-ab4c-46fe-a1d2-dd43c7bc3f2c" />

**Top 10 Best-Seeling Products**
<img width="478" height="252" alt="top 10 best selling products" src="https://github.com/user-attachments/assets/0e66ffd5-86bd-4096-93be-3d3d3ee15258" />

**Busiest Hours**
<img width="501" height="286" alt="transaction by hour" src="https://github.com/user-attachments/assets/7856e957-98c0-4901-8a3f-ac0a695fdc70" />

*These charts were recreated from the data model for this README; they are not dashboard screenshots.*

## Recommendations
- Make sure stock and staffing are sufficient on Sundays and during the late afternoon and evening.
- Test bundles that pair Kopi Susu with slower-selling items.
- Review the cost and margin of Manual Brew before deciding whether to keep it. The data does not include costs.

## Data Model
`order_details` (2,368 rows) links to `orders` (1,365) via `order_id`, and to `master_menu` (23) via `item_id`.

## Repository Structure
```
dashboard/rumwala.pbix   Power BI file
dax/measures.dax         DAX measures
images/                  supporting charts
```

## How to Open
Download `dashboard/rumwala.pbix` and open it in Power BI Desktop. The data is stored in the file. Refreshing it requires the `rumwala` PostgreSQL database.
