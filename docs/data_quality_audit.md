## Data Quality Audit Log — Olist Bronze Layer (`workspace.olist`)

### 1. Executive Summary
- **Total Records Audited:** 1,550,840 rows across 9 raw Bronze Delta tables.
- **Primary Key Health:** Core transactional entities (`orders`, `order_items`, `order_payments`, `products`, `sellers`) have **0 primary/composite key duplicates**.
- **Critical Modeling Traps Identified:**
  1. `bronze_geolocation` contains **1,000,163 rows for only 19,015 distinct zip prefixes**—joining directly without deduplication will cause a massive many-to-many cartesian explosion.
  2. `bronze_customers` distinguishes between per-order `customer_id` (**99,441**) and true person-level `customer_unique_id` (**96,096**, revealing **3,345** repeat orders).
  3. `bronze_order_reviews` uses `(review_id, order_id)` as its true grain (**0 duplicates**); `review_id` alone has **814 duplicates** when one survey covers multiple orders.

---

### 2. Detailed Anomaly & Remediation Matrix

| Table | Check Dimension | Exact Finding | Silver Layer Remediation Plan |
| :--- | :--- | :--- | :--- |
| **`bronze_geolocation`** | Uniqueness & Outliers | **981,148 duplicate zip rows** (1,000,163 total vs. 19,015 distinct `geolocation_zip_code_prefix`); **42 coordinates** fall outside Brazil's bounding box (lat `-34` to `6`, lng `-74` to `-34`). | Filter out coordinates outside Brazil's bounding box, then aggregate to **1 row per zip prefix** using median/mean `lat`/`lng` and mode city/state. |
| **`bronze_customers`** | Grain & Integrity | **0 duplicates** on `customer_id` (99,441); **3,345 repeat orders** on `customer_unique_id` (96,096); **278 customer zip prefixes** missing from `bronze_geolocation`. | Preserve both keys (`customer_id` for order joins, `customer_unique_id` for retention metrics); use `LEFT JOIN` to geolocation so no customers are dropped. |
| **`bronze_orders`** | Completeness & Timestamps | **99,441 unique orders** (`96,478` delivered); **8 `delivered` orders** have null `order_delivered_customer_date`; **23 orders** show customer delivery earlier than carrier handoff (`delivered_customer < delivered_carrier`). | Cast all timestamps to `TIMESTAMP`; retain nulls for non-delivered statuses; add a `is_timestamp_anomalous` boolean flag for the 23 inverted and 8 missing delivery dates. |
| **`bronze_order_items`** | Integrity & Value Range | **112,650 unique `(order_id, order_item_id)` rows**; **775 orders** have no line items (aligns with `625` canceled + `609` unavailable orders); **383 items** have `freight_value = 0` (free shipping); 0 negative prices. | Cast `price` and `freight_value` to `DECIMAL(10,2)` and `shipping_limit_date` to `TIMESTAMP`; keep `0.00` freight values as valid promotional free shipping. |
| **`bronze_order_payments`** | Value Range & Integrity | **103,886 unique `(order_id, payment_sequential)` rows**; **1 order** lacks payment records; **9 rows** have `payment_value <= 0`; **2 rows** have `payment_installments = 0`. | Cast `payment_value` to `DECIMAL(10,2)` and `payment_installments` to `INT`; normalize `0` installments to `1`; flag/inspect `<= 0` payment rows (vouchers/cancellations). |
| **`bronze_order_reviews`** | Grain & Completeness | **99,224 unique `(review_id, order_id)` pairs** (**814 duplicate `review_id`s** across multi-order surveys); **768 orders** have no review; **88.34%** missing title and **58.71%** missing comment text. | Enforce `(review_id, order_id)` as the composite grain; cast `review_score` to `INT` and timestamps to `TIMESTAMP`; preserve null text comments (rating-only reviews are valid). |
| **`bronze_products`** | Schema & Completeness | **32,951 unique `product_id`s**; column typos (`product_name_lenght`, `product_description_lenght`); **610 products (1.85%)** missing category/name/description/photos; **2 products (0.01%)** missing weight & dimensions. | Rename `lenght` columns to `length`; cast numeric attributes to `INT`/`DOUBLE`; impute null `product_category_name` as `'uncategorized'`. |
| **`bronze_category_translation`** | Referential Integrity | **71 mappings**, but **2 active product categories** lack English translations: `pc_gamer` and `portateis_cozinha_e_preparadores_de_alimentos`. | Inject manual mappings in Silver (`pc_gamer` -> `'pc_gamer'`, `portateis_cozinha_e_preparadores_de_alimentos` -> `'small_kitchen_appliances'`) so 100% of categorized products translate cleanly. |
| **`bronze_sellers`** | Referential Integrity | **3,095 unique `seller_id`s** with 0 nulls; **7 seller zip prefixes** missing from `bronze_geolocation`. | Standardize city/state casing and join to deduplicated geolocation via `LEFT JOIN`. |
