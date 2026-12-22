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

  ------------------------------------------------------------------------
  Dataset               Description                                Records
  --------------------- --------------------- ----------------------------
  `orders`              Transaction-level                            1,365
                        data, including order 
                        date, time, sales     
                        channel, payment      
                        method, and total     
                        amount.               

  `order_details`       Transaction details                          2,368
                        containing purchased  
                        products, quantities, 
                        unit prices, and      
                        subtotals.            

  `master_menu`         Product reference                               23
                        data containing menu  
                        names, categories,    
                        and default prices.   
  ------------------------------------------------------------------------

**Analysis Period:** January 1 -- November 30, 2026

## 3. Business Questions & SQL Analysis

### 3.1 Overall Sales Performance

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

### 3.2 Monthly Sales Trend & Growth Analysis

**Business Objective**

Analyze monthly sales performance to identify revenue trends and
understand changes in business performance over time.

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

Add the monthly revenue, average transaction value, previous-month
revenue, and MoM growth results here.

**Key Insights**

To be completed based on the query results, focusing on monthly revenue
movements, changes in average transaction value, and significant
month-over-month growth or decline.

### 3.3 Product Performance Analysis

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

  Product           Quantity Sold   Product Revenue   Revenue Contribution
  --------------- --------------- ----------------- ----------------------
  To be updated     To be updated     To be updated          To be updated

**Key Insights**

To be completed based on the query results, focusing on best-selling
products, highest revenue contributors, and differences between sales
volume and revenue contribution.

### 3.4 Category Performance Analysis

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

Add category-level quantity, revenue, revenue contribution, and average
subtotal results here.

**Key Insights**

To be completed based on the query results, focusing on category-level
sales volume, revenue contribution, and average transaction-detail
subtotal.

### 3.5 Sales Time Analysis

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

**SQL Query --- Transaction Distribution by Day**

``` sql
SELECT
    TO_CHAR(order_date, 'FMDay') AS day,
    COUNT(order_id) AS total_transaction
FROM orders
GROUP BY TO_CHAR(order_date, 'FMDay'), EXTRACT(DOW FROM order_date)
ORDER BY EXTRACT(DOW FROM order_date) ASC;
```

**Query Results**

Present hourly revenue, AOV, and revenue contribution in a table or
chart. Present transaction counts by day of the week separately.

**Key Insights**

To be completed based on the query results, focusing on peak revenue
hours, hourly purchasing value, and days with the highest transaction
activity.

**Data Consideration**

Eight transactions have missing `order_time` values. These records are
excluded from hourly analysis but remain available for analyses that do
not require transaction time.

### 3.6 Sales Channel Performance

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

**SQL Query --- Popular Products by Channel**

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

  Sales Channel      Transactions         Revenue   Revenue Contribution
  --------------- --------------- --------------- ----------------------
  Offline           To be updated   To be updated          To be updated
  GoFood            To be updated   To be updated          To be updated
  ShopeeFood        To be updated   To be updated          To be updated

For popular products, present the product ranking for each channel.

**Key Insights**

To be completed based on the query results, focusing on channel
performance, revenue contribution, and differences in popular products
across channels.

### 3.7 Payment Method Analysis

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

Present transaction count, revenue, AOV, and payment distribution
grouped by sales channel and payment method.

**Key Insights**

To be completed based on the query results, focusing on frequently used
payment methods, revenue contribution, and payment preferences across
channels.

**Data Consideration**

GoFood and ShopeeFood also appear in the `payment_method` field. Their
classification should be interpreted carefully because they may
represent platform-based payment classifications rather than
conventional payment instruments.

### 3.8 Customer Purchasing Behavior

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

Present basket size distribution, single-item versus multi-item
transaction share, average product variety, and most frequent product
combinations.

**Key Insights**

To be completed based on the query results, focusing on common basket
sizes, product variety, and frequently purchased product combinations.

**Data Limitation**

The dataset does not contain a customer identifier (`customer_id`).
Therefore, this analysis focuses on transaction-level purchasing
behavior and cannot measure customer retention, repeat purchase
frequency, or customer lifetime value (CLV).

## 4. Overall Conclusion

Summarize the overall business performance based on findings from all
eight analytical areas.

The conclusion should connect revenue performance, monthly trends,
product and category contributions, transaction timing, sales channels,
payment methods, and purchasing behavior.

*To be completed after all query results have been reviewed.*

## 5. Key Insights

Highlight the 3--5 most significant findings from the entire analysis.

1.  **Overall Sales Performance:** To be updated based on the findings.
2.  **Monthly Sales Trends:** To be updated based on the findings.
3.  **Product & Category Contribution:** To be updated based on the
    findings.
4.  **Sales Channel Performance:** To be updated based on the findings.
5.  **Purchasing Behavior:** To be updated based on the findings.

## 6. Business Recommendations

Translate the analytical findings into actionable recommendations.

  Key Finding     Business Recommendation
  --------------- -------------------------
  To be updated   To be updated
  To be updated   To be updated
  To be updated   To be updated

Recommendations should be directly supported by the analysis results and
relevant to Rumwala Coffee's operational and commercial decisions.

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

-   **PostgreSQL:** Database querying and analysis.
-   **SQL:** Data aggregation, transformation, and analytical
    calculations.
-   **GitHub:** Project documentation and version control.

## 9. Project Files

-   [SQL Queries](./sql%20query.sql)

## 10. Author

**Muhammad Syaddad Fauzan**

Data Analytics & SQL Portfolio Project
