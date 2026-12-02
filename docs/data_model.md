# Olist E-Commerce Lakehouse — Data Model (`workspace.olist`)

## Gold Layer (Analysis-Ready Fact & Dimension Tables)

| Table | Grain | Key | Rows | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| **`gold_orders`** | One row per order | `order_id` | 99,441 | Main order-level fact table for revenue, delivery SLA, payment, and review KPIs |
| **`gold_order_items`** | One row per line item within an order | `(order_id, order_item_id)` | 112,650 | Item-level fact table enriched with English product category and seller geography |
| **`gold_customers`** | One row per unique person | `customer_unique_id` | 94,983 | Customer-level lifetime value (LTV), repeat order count, RFM, and cohort table (valid orders with items) |

## Silver Layer (Cleaned, Typed & Deduplicated Tables)

| Table | Grain | Key | Rows | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| **`silver_orders`** | One row per order | `order_id` | 99,441 | Typed order lifecycle timestamps (`TIMESTAMP`) and order statuses |
| **`silver_customers`** | One row per order-level customer record | `customer_id` (`customer_unique_id` for person grain) | 99,441 | Standardized customer locations with 5-digit zero-padded zip prefixes |
| **`silver_sellers`** | One row per seller | `seller_id` | 3,095 | Standardized seller locations with 5-digit zero-padded zip prefixes |
| **`silver_order_items`** | One row per order line item | `(order_id, order_item_id)` | 112,650 | Typed item prices/freight (`DECIMAL(10,2)`), shipping timestamps, and `is_free_shipping` flag |
| **`silver_order_payments`** | One row per payment installment/method sequence | `(order_id, payment_sequential)` | 103,886 | Typed payment amounts (`DECIMAL(10,2)`), installments, and `is_zero_payment` flag |
| **`silver_order_reviews`** | One row per reviewed order (latest survey kept) | `order_id` | 98,673 | Deduplicated customer satisfaction scores (`1–5`) and typed review timestamps |
| **`silver_products`** | One row per product | `product_id` | 32,951 | Fixed column spelling typos, typed dimensions, and 100% mapped English categories (`category_en`) |
| **`silver_geolocation`** | One row per Brazilian zip code prefix | `zip_prefix` | 19,010 | Outlier-filtered and deduplicated centroid coordinates (`lat`, `lng`) and state per zip prefix |

## Bronze Layer (Raw Immutable Ingestion Tables)

| Table | Grain | Key | Rows | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| **`bronze_orders`** | One row per raw order record | `order_id` | 99,441 | Raw string ingestion from `olist_orders_dataset.csv` |
| **`bronze_customers`** | One row per raw customer record | `customer_id` | 99,441 | Raw string ingestion from `olist_customers_dataset.csv` |
| **`bronze_sellers`** | One row per raw seller record | `seller_id` | 3,095 | Raw string ingestion from `olist_sellers_dataset.csv` |
| **`bronze_order_items`** | One row per raw order line item | `(order_id, order_item_id)` | 112,650 | Raw string ingestion from `olist_order_items_dataset.csv` |
| **`bronze_order_payments`** | One row per raw payment sequence record | `(order_id, payment_sequential)` | 103,886 | Raw string ingestion from `olist_order_payments_dataset.csv` |
| **`bronze_order_reviews`** | One row per raw review survey pair | `(review_id, order_id)` | 99,224 | Raw multi-line string ingestion from `olist_order_reviews_dataset.csv` |
| **`bronze_products`** | One row per raw product record | `product_id` | 32,951 | Raw string ingestion from `olist_products_dataset.csv` |
| **`bronze_category_translation`** | One row per Portuguese category mapping | `product_category_name` | 71 | Raw lookup table from `product_category_name_translation.csv` |
| **`bronze_geolocation`** | One row per raw coordinate sample | None (many-to-many zip samples) | 1,000,163 | Raw string ingestion from `olist_geolocation_dataset.csv` |
