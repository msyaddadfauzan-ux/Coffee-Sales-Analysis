# Rumwala Coffee – Data Cleaning

## Project Overview

This project documents the cleaning and validation of actual sales transaction data from Rumwala Coffee for January–November 2026. The dataset contains three main sheets: `orders`, `order_details`, and `master_menu`.

The original sales data contained inconsistent formatting, non-standard category labels, duplicate detail records, missing quantity values, and redundant columns.

**Objective:** Prepare a structured, consistent, and validated dataset that can be used as a reliable foundation for further analysis.

## Dataset Overview

| Dataset | Description | Initial records |
|---|---|---:|
| [orders(raw)](./data/raw/orders%28raw%29.csv) | Transaction-level data | 1,365 |
| [order_details(raw)](./data/raw/order_details%28raw%29.csv) | Items within each transaction | 2,376 |
| [master_menu(raw)](./data/raw/master_menu%28raw%29.csv) | Menu information and pricing | 23 menu items |

**Period:** January–November 2026  
**Total sales recorded in `orders`:** IDR 55,056,000

## Cleaned Dataset Overview

| Dataset | Description | Final records |
|---|---|---:|
| [orders(clean)](./data/cleaning/orders%28clean%29.csv) | Cleaned transaction-level data | 1,365 |
| [order_details(clean)](./data/cleaning/order_details%28clean%29.csv) | Cleaned transaction detail records | 2,368 |
| [master_menu(clean)](./data/cleaning/master_menu%28clean%29.csv) | Cleaned menu information and pricing | 23 menu items |

## Tools

- Microsoft Excel
- `TRIM`, `UPPER`, `IF`, `OR`, `DATEVALUE`, and `COUNTIF`
- Lookup functions
- Reconciliation and validation checks

## Cleaning Workflow

1. Standardized `order_id` by removing extra spaces and normalizing capitalization.
2. Converted text-based `order_date` values into valid dates using a consistent `DD/MM/YYYY` display format.
3. Consolidated 10 text variations in `order_type` into Offline, GoFood, and ShopeeFood.
4. Standardized `payment_method`, using order type to classify online platform transactions. Three unsupported blank values were retained as blank.
5. Added unique menu identifiers (`ITEM-001` to `ITEM-023`) to `master_menu`.
6. Mapped menu names in `order_details` to their corresponding `item_id` values.
7. Removed eight duplicate records from `order_details`.
8. Imputed four missing `quantity` values using `subtotal / unit_price`.
9. Removed `outlet_id` and `staff_id` from `orders` because each column contained only one repeated value.
10. Performed final validation across transaction totals, item subtotals, menu prices, dates, and order relationships.

## Validation Results

| Validation | Records checked | Result |
|---|---:|---|
| Order total vs. sum of detail subtotals | 1,365 orders | 0 discrepancies |
| Quantity × unit price vs. subtotal | 2,368 rows | 0 discrepancies |
| Detail unit price vs. master menu price | 2,368 rows | 0 discrepancies |
| Order date vs. date encoded in order ID | 1,365 rows | 0 discrepancies |
| Duplicate detail IDs | 2,368 rows | 0 duplicates |
| Detail records with unmatched order IDs | 2,368 rows | 0 orphan records |

## Before & After

- `orders` columns: reduced from 8 to 6.
- `order_details` records: reduced from 2,376 to 2,368 after duplicate removal.
- `order_type`: standardized from 10 text variations into 3 categories.
- `order_date`: converted from inconsistent text formats into valid date values.
- Missing `quantity`: reduced from 4 values to 0.
- `master_menu`: expanded from 3 to 4 columns by adding `item_id`.

## Project Documentation

The full portfolio presentation contains the cleaning workflow, before-and-after examples, formulas, and validation details.

[Open the full portfolio PDF](https://github.com/msyaddadfauzan-ux/Coffee-Sales-Analysis/blob/main/01-data-cleaning/documentation/rumwala-coffee/Rumwala_Coffee_Data_Cleaning_Portfolio.pdf)

## Author

**Muhammad Syaddad Fauzan**
