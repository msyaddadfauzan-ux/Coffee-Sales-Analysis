# ☕Coffee Shop Sales & Business Performance Analysis

## 📒 1. Project Overview

This project analyzes Rumwala Coffee's sales transaction data from
January to November 2026 using PostgreSQL.

The analysis focuses on evaluating overall sales performance,
identifying monthly revenue trends, understanding product and category
contributions, and exploring purchasing patterns across sales channels
and payment methods.

By translating business questions into SQL queries, this project aims to
transform transactional data into meaningful insights that can support
business evaluation and decision-making.

## 🗄️ 2. Dataset Overview

The analysis uses three datasets:

| Dataset | Description | Records |
|---|---|---:|
| [orders](../01-data-cleaning/data/cleaning/orders%28clean%29.csv) | Transaction-level data, including order date, time, sales, channel, payment method, and total_amount | 1,365 |
| [order_details](../01-data-cleaning/data/cleaning/order_details%28clean%29.csv) | Transaction details contaiining  purchased products, quantities, unit prices, and subtotals. | 2,368 |
| [master_menu](../01-data-cleaning/data/cleaning/master_menu%28clean%29.csv) | Product references data containing menu names, categories, and default prices | 23 menu items |

**Analysis Period:** January 1 -- November 30, 2026

```mermaid
erDiagram
    orders ||--o{ order_details : contains
    master_menu ||--o{ order_details : "is sold in"
```

## 🗂️ 3. Business Questions & SQL Analysis

Each section below presents the business objective, the SQL query used, its result, and a concise interpretation.

<details>
<summary><strong>❓ 3.1 Overall Sales Performance</strong></summary>

**📌 Business Objective**

Evaluate total revenue, transaction volume, sales quantity, and average transaction value during the observation period.

**⛁ SQL Query**

Transaction-level metrics are aggregated directly from orders, while product quantities and average items per order are calculated separately from order_details to prevent duplication caused by one-to-many relationships.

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

**📋 Query Results**
| Total Revenue | Total Transactions | Total Items Sold | Average Order Value | Highest Transaction | Lowest Transaction | Average Items per Order |
|---:|---:|---:|---:|---:|---:|---:|
| Rp55,056,000 | 1,365 | 2,706 | Rp40,334.10 | Rp140,000 | Rp10,000 | 1.98 |

**📈 Analysis**

Rumwala Coffee generated Rp55,056,000 from 1,365 transactions, with 2,706 items sold and an average order value of Rp40,334.10. The average basket contained 1.98 items, while transaction values ranged from Rp10,000 to Rp140,000.

</details>

<details>
<summary><strong>❓ 3.2 Monthly Sales Trend & Growth Analysis</strong></summary>

**📌 Business Objective**

Examine monthly revenue and average order value, including month-over-month changes.

**⛁ SQL Query**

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

**📋 Query Results**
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

**📈 Analysis**

Monthly revenue fluctuated during the observation period, reaching its highest point in January (Rp6,343,000) and its lowest in March (Rp3,940,000). April recorded the strongest month-over-month growth (36.68%), while June had the steepest decline (-27.35%). AOV remained comparatively stable, and revenue recovered by 18.19% in November.

</details> 

<details> 
<summary><strong>❓ 3.3 Product Performance Analysis</summary></strong>

**📌 Business Objective**

Identify the products generating the highest sales volume and revenue, and measure each product's contribution to total revenue.

**⛁ SQL Query**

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

**📋 Query Results**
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

**📈 Analysis**

Kopi Susu Ragnala generated the highest product revenue (Rp7,056,000; 12.82%), while Kopi Susu Narika recorded the highest quantity sold (317 items). The six leading Signature Coffee variants contributed 71.53% of total revenue, and the top five products accounted for 61.10%. V60 had the lowest sales quantity, at 14 items.

</details>

<details>
<summary><strong>❓ 3.4 Category Performance Analysis</summary></strong>

**📌 Business Objective**

Compare sales volume, revenue contribution, and average order-detail subtotal across product categories.

**⛁ SQL Query**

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

**📋 Query Results**

| Category | Items Sold | Total Revenue (Rp) | Revenue Contribution (%) | Average Revenue (Rp) |
|:---|---:|---:|---:|---:|
| Espresso Based | 223 | 3,322,000 | 6.0 | 16,777.8 |
| Manual Brew | 31 | 606,000 | 1.1 | 21,642.9 |
| Mocktail | 65 | 1,300,000 | 2.4 | 23,636.4 |
| Non Coffee Based | 598 | 10,456,000 | 19.0 | 19,691.1 |
| Signature Coffee | 1,789 | 39,372,000 | 71.5 | 25,303.3 |

**📈 Analysis**

Signature Coffee dominated category performance, generating Rp39,372,000 (71.5% of revenue) from 1,789 items. Non Coffee Based ranked second with 19.0% of revenue, while Manual Brew recorded the lowest sales volume and revenue. Average detail subtotal is the average subtotal per order-detail record, not the average unit price.

</details>

<details>
<summary><strong>❓ 3.5 Sales Time Analysis</summary></strong>

**📌 Business Objective**

Understand how revenue and transaction activity vary by hour and day of the week.

**⛁ SQL Query --- Sales Performance by Hour**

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
**📋 Query Results**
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

**⛁ SQL Query --- Transaction Distribution by Day**

``` sql
select
    to_char(order_date, 'FMDay') as day,
    count(order_id) as total_transaction,
    sum(total_amount) as total_revenue
from orders
group by to_char(order_date, 'FMDay'), extract(dow from order_date)
order by extract(dow from order_date) asc;
```

**📋 Query Results**

| Day | Total Transactions | Total Revenue (Rp) |
|:---|---:|---:|
| Sunday | 278 | 11,358,000 |
| Monday | 203 | 8,341,000 |
| Tuesday | 177 | 6,742,000 |
| Wednesday | 169 | 6,647,000 |
| Thursday | 178 | 7,332,000 |
| Friday | 165 | 6,869,000 |
| Saturday | 195 | 7,767,000 |

**ℹ️ Data Consideration**

Eight transactions have missing `order_time` values. These records are excluded from hourly analysis but remain available for analyses that do not require transaction time.

**📈 Analysis**

The 18:00–21:00 period contributed 45.0% of hourly revenue, with 19:00 recording the highest revenue (Rp6,839,000). The highest AOV occurred at 13:00 (Rp43,622). Sunday had the highest transaction count and revenue, while 08:00 had the lowest hourly revenue.

</details>

<details>
<summary><strong>❓ 3.6 Sales Channel Performance</summary></strong>

**📌 Business Objective**

Compare transaction volume and revenue across sales channels, and identify each channel's leading products.

**⛁ SQL Query --- Sales Performance by Channel**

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
**📋 Query Result**
| Sales Channel | Transactions | Total Revenue (Rp) | Revenue Contribution (%) |
|:---|---:|---:|---:|
| ShopeeFood | 218 | 9,271,000 | 16.8 |
| GoFood | 369 | 14,946,000 | 27.1 |
| Offline | 778 | 30,839,000 | 56.0 |

**⛁ SQL Query --- Top 3 Products by Channel**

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

**📋 Query Results**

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

**📈 Analysis**

Offline was the largest channel, contributing Rp30,839,000 (56.0%) from 778 transactions. GoFood and ShopeeFood together contributed approximately 43.9% of revenue. The leading products differed slightly by channel: Mojang on GoFood, Narika offline, and Aksara on ShopeeFood.

</details>

<details>
<summary><strong>❓ 3.7 Payment Method Analysis</summary></strong>

**📌 Business Objective**

Evaluate transaction volume, revenue, average order value, and payment distribution within each sales channel.

**⛁ SQL Query**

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

**📋 Query Results**

| Sales Channel | Payment Method | Transactions | Revenue (Rp) | AOV (Rp) | Payment Distribution (%) |
|:---|:---|---:|---:|---:|---:|
| GoFood | GoFood | 369 | 14,946,000 | 40,504.1 | 100.00 |
| Offline | Cash | 392 | 15,837,000 | 40,400.5 | 50.58 |
| Offline | QRIS | 383 | 14,854,000 | 38,783.3 | 49.42 |
| ShopeeFood | ShopeeFood | 218 | 9,271,000 | 42,527.5 | 100.00 |

**📈 Analysis**

Offline payments were almost evenly split between Cash (50.58%) and QRIS (49.42%). ShopeeFood recorded the highest AOV (Rp42,527.5), followed by GoFood (Rp40,504.1).

**ℹ️ Data Consideration**

GoFood and ShopeeFood also appear in the `payment_method` field. Their classification should be interpreted carefully because they may represent platform-based payment classifications rather than conventional payment instruments.

</details>

<details>
<summary><strong>❓ 3.8 Customer Purchasing Behavior</summary></strong>

**📌 Business Objective**

Explore transaction basket sizes, product variety, and frequently purchased product combinations.

**⛁ SQL Query --- Basket Size Distribution**

``` sql
SELECT
    basket_size,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS transaction_share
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
**📋 Query Result**
| Basket Size (Items) | Transaction Share (%) |
|---:|---:|
| 1 | 40.44 |
| 2 | 33.41 |
| 3 | 16.70 |
| 4 | 6.81 |
| 5 | 2.27 |
| 6 | 0.29 |
| 7 | 0.07 |

**⛁ SQL Query --- Single-Item vs Multi-Item Transactions**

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
**📋 Query Result**
| Basket Category | Total Transactions | Transaction Share (%) |
|:---|---:|---:|
| Multi-Item | 813 | 59.56 |
| Single-Item | 552 | 40.44 |

**⛁ SQL Query --- Average Product Variety per Transaction**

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

**📋 Query Result**
| Average Product Variety |
|---:|
| 1.66 |


**⛁ SQL Query --- Product Combination Analysis**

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

**📋 Query Results**

| Product 1 | Product 2 | Total Transactions |
|:---|:---|---:|
| Kopi Susu Arja | Kopi Susu Narika | 44 |
| Kopi Susu Narika | Kopi Susu Jajaka | 39 |
| Kopi Susu Aksara | Kopi Susu Ragnala | 35 |
| Kopi Susu Jajaka | Kopi Susu Ragnala | 35 |
| Kopi Susu Jajaka | Kopi Susu Mojang | 34 |

The table shows the five most frequent combinations from the query output. The SQL query itself does not limit the result to five rows.

**📈 Analysis**

Multi-item transactions represented 59.56% of orders, while single-item transactions accounted for 40.44%. The average transaction contained 1.66 distinct products. Arja and Narika were the most frequent product combination (44 transactions). Because the dataset has no customer identifier, the analysis cannot measure retention, repeat-purchase frequency, or customer lifetime value.

**⚠️ Data Limitation**

The dataset does not contain a customer identifier (`customer_id`). Therefore, this analysis focuses on transaction-level purchasing behavior and cannot measure customer retention, repeat purchase frequency, or customer lifetime value (CLV).

</details>

## 🔎 4. Key Findings

<details><summary><Strong>📝 1.Revenue Performance Is More Volatile Than Average Transaction Value</summary></strong>

Monthly revenue fluctuated considerably throughout the observation period, ranging from Rp3.94 million in March to Rp6.34 million in January. In contrast, monthly Average Order Value (AOV) remained within a relatively narrower range of approximately Rp37,884 to Rp41,776.

This contrast suggests that changes in monthly revenue may be more closely associated with fluctuations in transaction volume than with substantial changes in customer spending per transaction. However, monthly transaction counts would need to be examined directly to confirm this relationship. The relatively stable AOV also indicates that the average spending per transaction remained broadly consistent despite changes in monthly revenue.

</details>

<details><summary><strong>📝 2. Revenue Depends Heavily on a Cohesive Group of Signature Coffee Products</summary></strong>

Signature Coffee generated 71.5% of total revenue, demonstrating a strong dependence on this category. More notably, its six variants collectively accounted for 71.53% of revenue, with individual contributions ranging from 10.43% to 12.82%.

Although Kopi Susu Ragnala generated the highest individual product revenue (Rp7.06 million), the difference between the six leading variants was relatively limited. This indicates that revenue concentration is not driven by a single dominant product, but by a group of consistently high-contributing products. Consequently, maintaining the availability and performance of the broader Signature Coffee range is important to sustaining revenue.

</details>

<details><summary><strong>📝 3. Sales Channel Performance</summary></strong>

Offline transactions contributed 56.0% of total revenue, while GoFood and ShopeeFood collectively accounted for approximately 43.9%. This indicates that online platforms already represent a substantial sales channel rather than merely an additional source of transactions.

The leading products also differ across channels: Kopi Susu Mojang ranked first on GoFood, Kopi Susu Narika led offline sales, and Kopi Susu Aksara ranked first on ShopeeFood. These differences suggest that product performance is not entirely uniform across purchasing channels. Channel-specific product preferences can therefore provide a basis for more targeted product placement and promotional evaluation.

</details>

<details><summary></strong>📝 4. Customer Purchasing Behavior</summary></strong>
    
The 18:00–21:00 period generated 45.0% of hourly revenue, with 19:00 alone contributing 12.5%. This concentration identifies the evening period as a critical operational window for sales activity.

Sunday recorded the highest total revenue and transaction count among the days of the week. However, when revenue is divided by transaction count, Friday generated a higher average revenue per transaction than Sunday. This distinction shows that high aggregate revenue can result from transaction volume rather than higher spending per transaction. Operational planning should therefore consider both demand volume and transaction value, rather than relying on total revenue alone.

</details>

<details><summary><strong>📝 5. Sales Time Patterns Sales</summary></strong>
Multi-item transactions represented 59.56% of all orders, compared with 40.44% for single-item transactions. Nevertheless, approximately 90.55% of transactions contained between one and three items. The average basket contained 1.98 items, while the average number of distinct products per transaction was lower at 1.66.

The difference between these two measures indicates that transactions can contain multiple units without necessarily involving an equally large variety of products. Furthermore, the most frequent product combination, Kopi Susu Arja and Kopi Susu Narika, appeared in only 44 transactions. This suggests that although multi-item purchasing is common, no single product combination dominates customer baskets. There may therefore be opportunities to encourage broader product combinations through cross-selling, although the available data does not establish why customers choose particular combinations.

</details>

The analysis reveals that Rumwala Coffee's revenue performance is characterized by fluctuating monthly sales despite relatively stable average transaction values, suggesting that transaction volume may play an important role in revenue variation. Revenue is highly concentrated in the Signature Coffee category, which contributes 71.5% of total sales, with its six leading variants collectively forming the core revenue drivers rather than relying on a single dominant product. Meanwhile, online channels account for approximately 43.9% of revenue, and differences in leading products across GoFood, ShopeeFood, and offline sales indicate distinct channel-level purchasing patterns. Sales activity is concentrated in the evening, particularly between 18:00 and 21:00, while differences between daily revenue and average transaction value highlight the importance of distinguishing sales volume from spending per transaction. Finally, although multi-item purchases represent 59.56% of transactions, most baskets contain only one to three items, with an average of 1.66 distinct products per transaction. Overall, these findings indicate opportunities to strengthen core product availability, optimize channel-specific strategies, align operational resources with peak demand, and encourage broader product combinations.

## 📑 5. Business Recommendations

Based on the analysis, several recommendations can be considered to improve Rumwala Coffee's sales performance and operational effectiveness:

<details><summary><strong>💡 1. Prioritize Core Product Availability</summary></strong>

Maintain sufficient inventory and consistent product quality for the six leading Signature Coffee variants, which collectively contribute 71.5% of total revenue. These products should receive priority in inventory planning and daily preparation to minimize the risk of stockouts.

</details>

<details><summary>💡 2. Develop Channel-Specific Sales Strategies</summary></strong>

Since online channels contribute approximately 43.9% of total revenue, Rumwala Coffee can strengthen its digital sales presence through platform-specific promotions and product offerings. Differences in leading products across GoFood, ShopeeFood, and offline transactions can serve as a starting point for tailoring these strategies.

</details>

<details><summary>💡 3. Align Operational Resources with Peak Hours</summary></strong>

Allocate staff, ingredients, and preparation capacity according to observed sales patterns, particularly between 18:00 and 21:00, when revenue contribution is highest. This may help maintain service efficiency and reduce potential delays during peak demand.

</details>

<details><summary>💡 4. Encourage Multi-Item Purchases</summary></strong>

Although 59.56% of transactions already contain multiple items, 40.44% consist of only one item. Rumwala Coffee could experiment with complementary product recommendations, add-on offers, or selected product combinations to encourage customers to purchase more items per transaction.

</details>

<details><summary>💡 5. Monitor Monthly Sales Performance</summary></strong>

Monthly revenue fluctuates considerably while average transaction value remains relatively stable. Therefore, monitoring transaction volume alongside revenue and AOV can help identify changes in sales activity earlier and support more informed operational and promotional decisions.Monthly revenue fluctuates throughout the observation period, indicating the importance of continuous performance monitoring.

</details>

These recommendations should be treated as opportunities for further testing rather than guaranteed outcomes. Their effectiveness can be evaluated through subsequent sales monitoring and comparison against the current performance baseline.

## ⚠️ 7. Limitations & Considerations

- The dataset covers January to November 2026 and does not represent a
  complete calendar year.
- Eight transactions have missing order times and are excluded from
  hourly analysis.
- The absence of customer identifiers limits customer-level behavioral
  analysis.
- Payment method classifications require careful interpretation
  because delivery platforms also appear in the field.
- Business recommendations are limited to patterns observable within
  the available transaction data.

## ⛃ 8. Tools & Technologies

-   **PostgreSQL:** Database querying, data aggregations, transformation and analysis.

## 🗂️ 9. Project Files

-   [PDF (Indonesia)](./documentation/Portofolio_SQL_Rumwala_Coffee_Indonesia.pdf)
-   [PDF (English)](./documentation/Portofolio_SQL_Rumwala_Coffee_English.pdf)
-   [Query](./documentation/sql%20query.sql)

## 10. Author

**Muhammad Syaddad Fauzan**

Data Analytics & SQL Portfolio Project
