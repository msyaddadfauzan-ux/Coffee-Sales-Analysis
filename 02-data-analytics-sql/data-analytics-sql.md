# Coffee Shop Sales & Business Performance Analysis

## 1. Project Overview

This project analyzes Rumwala Coffee's sales transaction data from
January to November 2026 using PostgreSQL.

The analysis focuses on evaluating overall sales performance,
identifying monthly revenue trends, understanding product and category
contributions, and exploring purchasing patterns across sales channels
and payment methods.

By translating business questions into SQL queries, this project aims to
transform transactional data into meaningful insights that can support
business evaluation and decision-making.

## 2. Dataset Overview

The analysis uses three datasets:

| Dataset | Description | Records |
|---|---|---:|
| [orders](./data/cleaning/orders%28clean%29.csv) | Transaction-level data, including order date, time, sales, channel, payment method, and total_amount | 1,365 |
| [order_details](./data/cleaning/order_details%28clean%29.csv) | Transaction details contaiining  purchased products, quantities, unit prices, and subtotals. | 2,368 |
| [master_menu](./data/cleaning/master_menu%28clean%29.csv) | Product references data containing menu names, categories, and default prices | 23 menu items |

**Analysis Period:** January 1 -- November 30, 2026

## 3. Business Questions & SQL Analysis

<details>
<summary><strong>3.1 Overall Sales Performance</strong></summary>

**Business Objective**

Evaluate the overall sales performance of Rumwala Coffee to understand
its revenue generation, transaction volume, and purchasing activity.

**Business Questions**

1.  How much total revenue was generated during the analysis period?
2.  How many transactions were recorded?
3.  How many products were sold?
4.  What was the average order value (AOV)?
5.  What were the highest and lowest transaction values?
6.  How many items were purchased on average per transaction?

**SQL Query**

Transaction-level metrics are aggregated directly from `orders`, while
product quantities and average items per order are calculated separately
from `order_details` to prevent duplication caused by one-to-many
relationships.

``` sql
SELECT
    (SELECT SUM(total_amount) FROM orders) AS total_revenue,
    (SELECT COUNT(*) FROM orders) AS total_transactions,
    (SELECT SUM(quantity) FROM order_details) AS total_items_sold,
    (SELECT ROUND(AVG(total_amount), 2) FROM orders) AS average_order_value,
    (SELECT MAX(total_amount) FROM orders) AS highest_transaction,
    (SELECT MIN(total_amount) FROM orders) AS lowest_transaction,
    (SELECT ROUND(AVG(item_count), 2)
     FROM (
         SELECT order_id, SUM(quantity) AS item_count
         FROM order_details
         GROUP BY order_id
     ) AS basket) AS average_items_per_order;
```

**Query Results**
| Total Revenue | Total Transactions | Total Items Sold | Average Order Value | Highest Transaction | Lowest Transaction | Average Items per Order |
|---:|---:|---:|---:|---:|---:|---:|
| Rp55,056,000 | 1,365 | 2,706 | Rp40,334.10 | Rp140,000 | Rp10,000 | 1.98 |

**Key Insights**

- Revenue Generation: Rumwala Coffee generated Rp55,056,000 in total revenue from 1,365 transactions during the analysis period.
- Average Transaction Value: The average order value reached Rp40,334.10 per transaction.
- Sales Volume: A total of 2,706 items were sold throughout the analysis period.
- Transaction Value Range: Transaction values ranged from Rp10,000 to Rp140,000, indicating differences in customer spending.
- Purchasing Behavior: Customers purchased an average of 1.98 items per transaction, suggesting that the typical transaction involved approximately two items.

</details>

<details>
<summary><strong>3.2 Monthly Sales Trend & Growth Analysis</strong></summary>

**Business Objective**

Analyze monthly sales performance to identify revenue trends, evaluate changes in average transaction value, and measure month-over-month revenue growth.

**Business Questions**

1.  How did monthly revenue change throughout the analysis period?
2.  How did monthly average order value change over time?
3.  How much did revenue grow or decline compared to the previous month?

**SQL Query**

``` sql
SELECT
    TO_CHAR(month, 'TMMonth YYYY') AS month,
    monthly_revenue,
    average_monthly_revenue,
    LAG(monthly_revenue) OVER (ORDER BY month) AS previous_monthly_revenue,
    ROUND(
        (monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY month))
        * 100.0 /
        NULLIF(LAG(monthly_revenue) OVER (ORDER BY month), 0),
        2
    ) AS mom_growth
FROM (
    SELECT
        DATE_TRUNC('month', order_date)::DATE AS month,
        SUM(total_amount) AS monthly_revenue,
        ROUND(AVG(total_amount), 1) AS average_monthly_revenue
    FROM orders
    GROUP BY DATE_TRUNC('month', order_date)
) AS monthly_sales
ORDER BY monthly_sales.month;
```

**Query Results**
| Month | Monthly Revenue | Average Order Value | Previous Month Revenue | MoM Growth |
|:---|---:|---:|---:|---:|
| January 2026 | 6,343,000 | 40,401.3 | - | - |
| February 2026 | 5,222,000 | 41,776.0 | 6,343,000 | -17.67% |
| March 2026 | 3,940,000 | 37,884.6 | 5,222,000 | -24.55% |
| April 2026 | 5,385,000 | 39,595.6 | 3,940,000 | 36.68% |
| May 2026 | 5,835,000 | 41,091.5 | 5,385,000 | 8.36% |
| June 2026 | 4,239,000 | 40,759.6 | 5,835,000 | -27.35% |
| July 2026 | 4,746,000 | 40,913.8 | 4,239,000 | 11.96% |
| August 2026 | 4,441,000 | 41,120.4 | 4,746,000 | -6.43% |
| September 2026 | 5,259,000 | 39,246.3 | 4,441,000 | 18.42% |
| October 2026 | 4,421,000 | 40,559.6 | 5,259,000 | -15.93% |
| November 2026 | 5,225,000 | 40,192.3 | 4,421,000 | 18.19% |.

**Key Insights**
- Revenue Fluctuation: Monthly revenue fluctuated throughout the analysis period, with no consistent upward or downward trend.
- Highest Revenue: January recorded the highest monthly revenue at Rp6,343,000.
- Lowest Revenue: March recorded the lowest monthly revenue at Rp3,940,000.
- Strongest Monthly Growth: April experienced the highest month-over-month revenue growth at 36.68%, following the decline in March.
- Largest Monthly Decline: June recorded the steepest revenue decline at 27.35% compared to May.
- Average Order Value: Monthly average order value remained relatively stable, ranging from Rp37,884.60 to Rp41,776.00, despite fluctuations in total revenue.
- November Recovery: Revenue increased by 18.19% in November compared to October, reaching Rp5,225,000.

</details>

<details>
<summary><strong>3.3 Product Performance Analysis</summary></strong>

**Business Objective**

Evaluate individual product performance to identify products that
contribute most significantly to sales volume and revenue.

**Business Questions**

1.  Which products have the highest sales quantity?
2.  Which products generate the highest revenue?
3.  What percentage of total revenue is contributed by each product?

**SQL Query**

``` sql
SELECT
    mm.item_name,
    SUM(od.quantity) AS item_sold,
    SUM(od.subtotal) AS product_revenue,
    ROUND(SUM(od.subtotal) * 100.0 /
          SUM(SUM(od.subtotal)) OVER(), 2) AS revenue_contribution
FROM master_menu mm
JOIN order_details od ON mm.item_id = od.item_id
GROUP BY mm.item_name
ORDER BY product_revenue DESC;
```

**Query Results**
| Product Name | Items Sold | Product Revenue | Revenue Contribution (%) |
|:---|---:|---:|---:|
| Kopi Susu Ragnala | 294 | 7,056,000 | 12.82 |
| Kopi Susu Narika | 317 | 6,974,000 | 12.67 |
| Kopi Susu Aksara | 305 | 6,710,000 | 12.19 |
| Kopi Susu Mojang | 303 | 6,666,000 | 12.11 |
| Kopi Susu Jajaka | 283 | 6,226,000 | 11.31 |
| Kopi Susu Arja | 287 | 5,740,000 | 10.43 |
| Matcha Cold | 86 | 1,548,000 | 2.81 |
| Matcha Latte Hot | 84 | 1,428,000 | 2.59 |
| Cotton Candy Hot | 82 | 1,394,000 | 2.53 |
| Cotton Candy Cold | 76 | 1,368,000 | 2.48 |
| Chocolate Hot | 80 | 1,360,000 | 2.47 |
| Chocolate Cold | 64 | 1,152,000 | 2.09 |
| Red Velvet Cold | 64 | 1,152,000 | 2.09 |
| Red Velvet Hot | 62 | 1,054,000 | 1.91 |
| Americano Cold | 49 | 784,000 | 1.42 |
| Latte Hot | 48 | 768,000 | 1.39 |
| Kopi Sunkiss | 36 | 720,000 | 1.31 |
| Americano Hot | 46 | 690,000 | 1.25 |
| Latte Cold | 40 | 680,000 | 1.24 |
| Kopi Tenggeul | 29 | 580,000 | 1.05 |
| Espresso | 40 | 400,000 | 0.73 |
| Japanese | 17 | 340,000 | 0.62 |
| V60 | 14 | 266,000 | 0.48 |

**Key Insights**

- **Top Revenue Contributor:** Kopi Susu Ragnala generated the highest product revenue at 7,056,000, contributing 12.82% of total revenue.
- **Best-Selling Product by Quantity:** Kopi Susu Narika recorded the highest sales volume with 317 items sold.
- **Signature Coffee Dominance:** The six leading products were all signature coffee variants, collectively contributing 71.53% of total revenue.
- **Revenue Concentration:** The top five products accounted for 61.10% of total revenue, indicating that a substantial portion of sales came from a relatively small group of products.
- **Lowest Sales Volume:** V60 recorded the lowest sales quantity with 14 items sold, generating 266,000 in revenue.

</details>

<details>
<summary><strong>3.4 Category Performance Analysis</summary></strong>

**Business Objective**

Understand sales performance across product categories to identify the
categories that contribute most significantly to business revenue.

**Business Questions**

1.  Which product categories generate the highest sales quantity?
2.  Which categories contribute the most revenue?
3.  What percentage of total revenue comes from each category?
4.  What is the average transaction-detail subtotal for each category?

**SQL Query**

``` sql
SELECT
    mm.category,
    SUM(od.quantity) AS item_sold,
    SUM(od.subtotal) AS total_revenue,
    ROUND(SUM(od.subtotal) * 100.0 /
          SUM(SUM(od.subtotal)) OVER(), 1) AS revenue_contribution,
    ROUND(AVG(subtotal), 1) AS avg_revenue
FROM master_menu mm
JOIN order_details od ON mm.item_id = od.item_id
GROUP BY mm.category;
```

**Query Results**

| Category | Items Sold | Total Revenue (Rp) | Revenue Contribution (%) | Average Revenue (Rp) |
|:---|---:|---:|---:|---:|
| Espresso Based | 223 | 3,322,000 | 6.0 | 16,777.8 |
| Manual Brew | 31 | 606,000 | 1.1 | 21,642.9 |
| Mocktail | 65 | 1,300,000 | 2.4 | 23,636.4 |
| Non Coffee Based | 598 | 10,456,000 | 19.0 | 19,691.1 |
| Signature Coffee | 1,789 | 39,372,000 | 71.5 | 25,303.3 |

**Key Insights**

- **Signature Coffee dominates category performance**, generating Rp39,372,000 or 71.5% of total revenue, with 1,789 items sold.
- **Non Coffee Based ranks second**, contributing Rp10,456,000 (19.0%) of total revenue and recording 598 items sold.
- **Manual Brew has the lowest sales volume and revenue**, with 31 items sold and Rp606,000 in revenue.
- **Signature Coffee also records the highest average revenue per item**, at Rp25,303.3, while Espresso Based has the lowest average at Rp16,777.8.

</details>

<details>
<summary><strong>3.5 Sales Time Analysis</summary></strong>

**Business Objective**

Explore transaction patterns across different time periods to understand
when customers are most active and when the business generates the
highest revenue.

**Business Questions**

1.  At what hour is the highest revenue generated?
2.  How does average order value differ by hour?
3.  What is the revenue contribution of each operating hour?
4.  Which day of the week records the highest transaction volume?

**SQL Query --- Sales Performance by Hour**

``` sql
SELECT
    EXTRACT(HOUR FROM order_time) AS order_hour,
    SUM(total_amount) AS total_revenue,
    ROUND(SUM(total_amount) / COUNT(order_id), 1) AS aov,
    ROUND(SUM(total_amount)::NUMERIC * 100.0 /
          SUM(SUM(total_amount)) OVER(), 1) AS revenue_contribution
FROM orders
WHERE order_time IS NOT NULL
GROUP BY order_hour
ORDER BY order_hour ASC;
```
**Query Results**
| Order Hour | Total Revenue (Rp) | Average Order Value (Rp) | Revenue Contribution (%) |
|---:|---:|---:|---:|
| 08:00 | 1,545,000 | 34,333.0 | 2.8 |
| 09:00 | 2,105,000 | 38,272.0 | 3.8 |
| 10:00 | 2,486,000 | 40,754.0 | 4.5 |
| 11:00 | 1,664,000 | 40,585.0 | 3.0 |
| 12:00 | 1,877,000 | 39,104.0 | 3.4 |
| 13:00 | 2,312,000 | 43,622.0 | 4.2 |
| 14:00 | 3,024,000 | 39,272.0 | 5.5 |
| 15:00 | 4,115,000 | 42,864.0 | 7.5 |
| 16:00 | 3,110,000 | 37,469.0 | 5.7 |
| 17:00 | 4,543,000 | 39,163.0 | 8.3 |
| 18:00 | 5,888,000 | 41,464.0 | 10.8 |
| 19:00 | 6,839,000 | 39,531.0 | 12.5 |
| 20:00 | 6,275,000 | 41,013.0 | 11.5 |
| 21:00 | 5,594,000 | 42,378.0 | 10.2 |
| 22:00 | 3,350,000 | 40,853.0 | 6.1 |

**SQL Query --- Transaction Distribution by Day**

``` sql
select
    to_char(order_date, 'FMDay') as day,
    count(order_id) as total_transaction,
    sum(total_amount) as total_revenue
from orders
group by to_char(order_date, 'FMDay'), extract(dow from order_date)
order by extract(dow from order_date) asc;
```

**Query Results**

| Day | Total Transactions | Total Revenue (Rp) |
|:---|---:|---:|
| Sunday | 278 | 11,358,000 |
| Monday | 203 | 8,341,000 |
| Tuesday | 177 | 6,742,000 |
| Wednesday | 169 | 6,647,000 |
| Thursday | 178 | 7,332,000 |
| Friday | 165 | 6,869,000 |
| Saturday | 195 | 7,767,000 |

**Key Insights**

- **Evening hours drive the highest revenue:** 19:00 records the highest hourly revenue at Rp6,839,000 (12.5%). Overall, the 18:00–21:00 period contributes 45.0% of hourly revenue.
- **Sales activity increases in the afternoon:** Revenue generally rises from 15:00 onward, indicating stronger customer activity toward the evening.
- **Sunday is the strongest sales day:** It records 278 transactions and Rp11,358,000 in revenue, the highest among all days.
- **Weekday sales are relatively lower:** Wednesday generates the lowest daily revenue at Rp6,647,000, while Friday records the fewest transactions at 165.
- **Highest AOV does not coincide with peak revenue:** 13:00 records the highest AOV at Rp43,622, suggesting that transaction value and total revenue peak at different times.
- **Morning hours show the lowest sales activity:** 08:00 generates the lowest hourly revenue at Rp1,545,000, contributing 2.8% of hourly revenue.

**Data Consideration**

Eight transactions have missing `order_time` values. These records are
excluded from hourly analysis but remain available for analyses that do
not require transaction time.

</details>

<details>
<summary><strong>3.6 Sales Channel Performance</summary></strong>

**Business Objective**

Compare sales performance across different channels to understand their
contribution to overall revenue and transaction volume.

**Business Questions**

1.  Which sales channel records the highest number of transactions?
2.  Which channel generates the highest revenue?
3.  What percentage of total revenue comes from each channel?
4.  Which products are most frequently purchased through each sales
    channel?

**SQL Query --- Sales Performance by Channel**

``` sql
SELECT
    order_type,
    COUNT(order_id) AS transaction,
    SUM(total_amount) AS revenue,
    ROUND(SUM(total_amount)::NUMERIC * 100.0 /
          SUM(SUM(total_amount)) OVER(), 1) AS revenue_contribution
FROM orders
GROUP BY order_type;
```
**Query Result**
| Sales Channel | Transactions | Total Revenue (Rp) | Revenue Contribution (%) |
|:---|---:|---:|---:|
| ShopeeFood | 218 | 9,271,000 | 16.8 |
| GoFood | 369 | 14,946,000 | 27.1 |
| Offline | 778 | 30,839,000 | 56.0 |

**SQL Query --- Top 3 Products by Channel**

``` sql
SELECT
    channel,
    item_name,
    total_quantity_sold,
    RANK() OVER (
        PARTITION BY channel
        ORDER BY total_quantity_sold DESC
    ) AS product_rank
FROM (
    SELECT
        o.order_type AS channel,
        m.item_name,
        SUM(od.quantity) AS total_quantity_sold
    FROM orders o
    JOIN order_details od ON o.order_id = od.order_id
    JOIN master_menu m ON od.item_id = m.item_id
    GROUP BY channel, m.item_name
) AS product_sales
ORDER BY channel, product_rank;
```

**Query Results**

| Sales Channel | Product Name | Quantity Sold | Product Rank |
|:---|:---|---:|---:|
| GoFood | Kopi Susu Mojang | 90 | 1 |
| GoFood | Kopi Susu Narika | 88 | 2 |
| GoFood | Kopi Susu Ragnala | 83 | 3 |
| Offline | Kopi Susu Narika | 179 | 1 |
| Offline | Kopi Susu Aksara | 175 | 2 |
| Offline | Kopi Susu Mojang | 164 | 3 |
| ShopeeFood | Kopi Susu Aksara | 57 | 1 |
| ShopeeFood | Kopi Susu Ragnala | 56 | 2 |
| ShopeeFood | Kopi Susu Jajaka | 51 | 3 |.

**Key Insights**

To be completed based on the query results, focusing on channel
performance, revenue contribution, and differences in popular products
across channels.

</details>

<details>
<summary><strong>3.7 Payment Method Analysis</summary></strong>

**Business Objective**

Understand payment preferences and evaluate how different payment
methods contribute to transaction activity and revenue across sales
channels.

**Business Questions**

1.  How many transactions are recorded for each payment method within
    each sales channel?
2.  How much revenue is generated by each payment method?
3.  What is the average order value for each payment method?
4.  How are payment methods distributed within each sales channel?

**SQL Query**

``` sql
SELECT
    order_type,
    payment_method,
    COUNT(payment_method) AS total,
    SUM(total_amount) AS revenue,
    ROUND(AVG(total_amount), 1) AS aov,
    ROUND(
        COUNT(order_id) * 100.0 /
        SUM(COUNT(order_id)) OVER(PARTITION BY order_type),
        2
    ) AS payment_distribution
FROM orders
WHERE payment_method IS NOT NULL
GROUP BY order_type, payment_method
ORDER BY order_type, total DESC;
```

**Query Results**

| Sales Channel | Payment Method | Transactions | Revenue (Rp) | AOV (Rp) | Payment Distribution (%) |
|:---|:---|---:|---:|---:|---:|
| GoFood | GoFood | 369 | 14,946,000 | 40,504.1 | 100.00 |
| Offline | Cash | 392 | 15,837,000 | 40,400.5 | 50.58 |
| Offline | QRIS | 383 | 14,854,000 | 38,783.3 | 49.42 |
| ShopeeFood | ShopeeFood | 218 | 9,271,000 | 42,527.5 | 100.00 |

**Key Insights**

- **Cash is the most frequently used offline payment method**, accounting for 392 transactions (50.58%), slightly higher than QRIS with 383 transactions (49.42%).
- **Offline payment preferences are nearly evenly distributed** between Cash and QRIS, indicating that both payment methods play an important role in in-store transactions.
- **ShopeeFood records the highest AOV**, at Rp42,527.5, followed by GoFood at Rp40,504.1 and Offline Cash at Rp40,400.5.
- **GoFood and ShopeeFood transactions are recorded under their respective platform names**, each representing 100% of transactions within their sales channel.

**Data Consideration**

GoFood and ShopeeFood also appear in the `payment_method` field. Their
classification should be interpreted carefully because they may
represent platform-based payment classifications rather than
conventional payment instruments.

</details>

<details>
<summary><strong>3.8 Customer Purchasing Behavior</summary></strong>

**Business Objective**

Explore transaction-level purchasing patterns to understand basket size,
product variety, and combinations of products purchased together.

**Business Questions**

1.  How are transactions distributed by basket size?
2.  What proportion of transactions contain a single item versus
    multiple items?
3.  How many different products are purchased on average in one
    transaction?
4.  Which product combinations occur most frequently?

**SQL Query --- Basket Size Distribution**

``` sql
SELECT
    basket_size,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS transaction_share,
    ROUND(AVG(basket_size), 2) AS avg_basket_size
FROM (
    SELECT
        o.order_id,
        SUM(od.quantity) AS basket_size
    FROM orders o
    JOIN order_details od ON o.order_id = od.order_id
    GROUP BY o.order_id
) AS basket
GROUP BY basket_size
ORDER BY basket_size;
```
**Query Result**
| Basket Size (Items) | Transaction Share (%) | Average Basket Size |
|---:|---:|---:|
| 1 | 40.44 | 1.00 |
| 2 | 33.41 | 2.00 |
| 3 | 16.70 | 3.00 |
| 4 | 6.81 | 4.00 |
| 5 | 2.27 | 5.00 |
| 6 | 0.29 | 6.00 |
| 7 | 0.07 | 7.00 |

**SQL Query --- Single-Item vs Multi-Item Transactions**

``` sql
SELECT
    CASE
        WHEN basket_size = 1 THEN 'Single-Item'
        ELSE 'Multi-Item'
    END AS basket_category,
    COUNT(*) AS total_transaction,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS transaction_share
FROM (
    SELECT
        o.order_id,
        SUM(od.quantity) AS basket_size
    FROM orders o
    JOIN order_details od ON o.order_id = od.order_id
    GROUP BY o.order_id
)
GROUP BY basket_category
ORDER BY total_transaction DESC;
```
**Query Result**
| Basket Category | Total Transactions | Transaction Share (%) |
|:---|---:|---:|
| Multi-Item | 813 | 59.56 |
| Single-Item | 552 | 40.44 |

**SQL Query --- Average Product Variety per Transaction**

``` sql
SELECT
    ROUND(AVG(total_item), 2) AS avg_product_variety
FROM (
    SELECT
        o.order_id,
        COUNT(DISTINCT od.item_id) AS total_item
    FROM orders o
    JOIN order_details od ON o.order_id = od.order_id
    GROUP BY o.order_id
) AS basket;
```

**Query Result**
| Average Product Variety |
|---:|
| 1.66 |


**SQL Query --- Product Combination Analysis**

``` sql
SELECT
    m1.item_name AS product_1,
    m2.item_name AS product_2,
    COUNT(*) AS total_transaction
FROM (
    SELECT order_id, item_id
    FROM order_details
) AS a
JOIN (
    SELECT order_id, item_id
    FROM order_details
) AS b
    ON a.order_id = b.order_id
    AND a.item_id < b.item_id
JOIN master_menu m1 ON a.item_id = m1.item_id
JOIN master_menu m2 ON b.item_id = m2.item_id
GROUP BY m1.item_name, m2.item_name
ORDER BY total_transaction DESC;
```

**Query Results**

| Product 1 | Product 2 | Total Transactions |
|:---|:---|---:|
| Kopi Susu Arja | Kopi Susu Narika | 44 |
| Kopi Susu Narika | Kopi Susu Jajaka | 39 |
| Kopi Susu Aksara | Kopi Susu Ragnala | 35 |
| Kopi Susu Jajaka | Kopi Susu Ragnala | 35 |
| Kopi Susu Jajaka | Kopi Susu Mojang | 34 |

**Key Insights**

- **Single-item purchases represent the largest individual basket size**, accounting for 40.44% of transactions. However, multi-item transactions collectively dominate, representing 59.56% of all transactions.
- **Most transactions contain one or two items**, accounting for 73.85% of total transactions.
- **Average product variety is 1.66 products per transaction**, indicating that customers purchase relatively few distinct products in each order.
- **Kopi Susu Arja and Kopi Susu Narika are the most frequently purchased combination**, appearing together in 44 transactions.
- **Signature Coffee products dominate the most frequent product combinations**, suggesting potential opportunities for cross-selling between these menu items.

**Data Limitation**

The dataset does not contain a customer identifier (`customer_id`).
Therefore, this analysis focuses on transaction-level purchasing
behavior and cannot measure customer retention, repeat purchase
frequency, or customer lifetime value (CLV).

</details>

## 4. Overall Conclusion

The analysis of Rumwala Coffee's sales performance from January to November 2026 reveals several important patterns in revenue generation, product performance, customer purchasing behavior, and sales channel contribution.

1. **Sales Performance:** Rumwala Coffee generated total revenue of Rp55,056,000 from 1,365 transactions, selling 2,706 items. The average order value reached Rp40,334.10, with an average of 1.98 items per transaction. Monthly revenue fluctuated throughout the observation period, indicating that sales performance was not consistently growing.

2. **Product and Category Performance:** Signature Coffee is the primary revenue driver, contributing 71.5% of total revenue. Kopi Susu Ragnala generated the highest individual product revenue, while Kopi Susu Narika recorded the highest sales volume. This indicates that the Signature Coffee category plays a central role in the business's overall performance.

3. **Sales Channel Performance:** Offline transactions contribute the largest share of revenue at 56.0%, followed by GoFood at 27.1% and ShopeeFood at 16.8%. Although offline remains the dominant channel, online platforms collectively account for approximately 43.9% of revenue, demonstrating their importance to the business.

4. **Customer Purchasing Behavior:** Multi-item transactions account for 59.56% of all transactions, compared to 40.44% for single-item purchases. Customers purchase an average of 1.66 distinct products per transaction. Frequently purchased combinations are also dominated by Signature Coffee products, indicating opportunities to encourage additional purchases through product recommendations and cross-selling.

5. **Sales Time Patterns:** Sales activity is concentrated in the afternoon and evening, particularly between 18:00 and 21:00, which contributes 45.0% of hourly revenue. Sunday records the highest transaction volume and revenue among the days of the week, suggesting stronger customer activity during weekends.

Overall, Rumwala Coffee's business performance is strongly supported by its Signature Coffee category, particularly its milk coffee products, while offline transactions remain the largest source of revenue. The analysis also highlights opportunities to improve sales through online channels, product cross-selling, and better alignment of operational resources with peak sales periods.

## 5. Key Insights

Highlight the 3--5 most significant findings from the entire analysis.

1.  **Overall Sales Performance:** To be updated based on the findings.
2.  **Monthly Sales Trends:** To be updated based on the findings.
3.  **Product & Category Contribution:** To be updated based on the
    findings.
4.  **Sales Channel Performance:** To be updated based on the findings.
5.  **Purchasing Behavior:** To be updated based on the findings.

## 6. Business Recommendations

Based on the analysis findings, the following recommendations are proposed to improve sales performance, strengthen product positioning, and optimize business operations.

### 1. Strengthen Signature Coffee as the Core Product Category

Signature Coffee contributes 71.5% of total revenue, making it the primary driver of business performance.

**Recommendations:**
- Maintain consistent product quality and availability across all Signature Coffee variants.
- Prioritize inventory planning for high-performing products such as Kopi Susu Ragnala, Narika, and Aksara.
- Use the most popular Signature Coffee products as the main focus of promotional campaigns.

### 2. Develop Cross-Selling Strategies

Multi-item transactions account for 59.56% of total transactions, while the average product variety is 1.66 products per transaction.

**Recommendations:**
- Introduce product recommendations during ordering to encourage customers to add complementary items.
- Use frequently purchased combinations, such as Kopi Susu Arja and Kopi Susu Narika, as references for promotional offers.
- Encourage customers who purchase a single item to explore other menu options through targeted recommendations.

### 3. Optimize Online Sales Channels

Online channels collectively contribute approximately 43.9% of total revenue, indicating their significant role alongside offline sales.

**Recommendations:**
- Maintain product availability and service quality across GoFood and ShopeeFood.
- Evaluate promotional activities on each platform based on transaction volume and revenue contribution.
- Prioritize high-performing products within each platform's promotional listings, based on channel-specific sales performance.

### 4. Align Operational Resources with Peak Sales Periods

Sales activity is concentrated between 18:00 and 21:00, while Sunday records the highest transaction volume and revenue.

**Recommendations:**
- Ensure sufficient staffing, ingredients, and packaging supplies during peak evening hours.
- Prepare inventory and operational resources ahead of Sundays to accommodate higher customer demand.
- Review operational capacity during lower-activity periods to improve resource allocation.

### 5. Improve Sales Monitoring and Performance Evaluation

Monthly revenue fluctuates throughout the observation period, indicating the importance of continuous performance monitoring.

**Recommendations:**
- Monitor monthly revenue, transaction volume, and Average Order Value (AOV) to identify changes in business performance.
- Evaluate promotional campaigns by comparing sales performance before and after implementation.
- Track product and sales channel performance regularly to support inventory planning and business decisions.

Overall, these recommendations aim to strengthen Rumwala Coffee's existing revenue drivers while identifying opportunities to increase transaction value, improve channel performance, and optimize daily operations.

## 7. Limitations & Considerations

-   The dataset covers January to November 2026 and does not represent a
    complete calendar year.
-   Eight transactions have missing order times and are excluded from
    hourly analysis.
-   The absence of customer identifiers limits customer-level behavioral
    analysis.
-   Payment method classifications require careful interpretation
    because delivery platforms also appear in the field.
-   Business recommendations are limited to patterns observable within
    the available transaction data.

## 8. Tools & Technologies

-   **PostgreSQL:** Database querying, data aggregations, transformation and analysis.
-   **GitHub:** Project documentation and version control.

## 9. Project Files

-   [SQL Queries](./sql%20query.sql)

## 10. Author

**Muhammad Syaddad Fauzan**

Data Analytics & SQL Portfolio Project
