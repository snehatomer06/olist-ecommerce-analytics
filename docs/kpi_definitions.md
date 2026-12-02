# Olist E-Commerce Analytics — KPI Definitions

All core metrics are standardized against `workspace.olist.v_valid_orders` (`is_valid_order = 1 AND items_revenue IS NOT NULL`) so revenue, delivery, and customer counts remain consistent across SQL queries and BI dashboards.

| KPI | Definition | Notes |
| :--- | :--- | :--- |
| **Valid order** | Status not canceled/unavailable, with at least one line item | Same filter as `gold_customers` (`is_valid_order = 1 AND items_revenue IS NOT NULL`) |
| **GMV** | Sum of item prices on valid orders | Excludes freight (`SUM(items_revenue)`) |
| **AOV** | GMV ÷ valid orders | Average order value excluding freight (`SUM(items_revenue) / COUNT(DISTINCT order_id)`) |
| **Repeat purchase rate** | Customers with 2+ valid orders ÷ all customers | Grain is `customer_unique_id` (`2,887 / 94,983 = 3.04%`) |
| **Late delivery %** | Delivered orders arriving after the estimated date ÷ delivered orders | Undelivered orders excluded (`is_late IS NULL`) |
| **Avg review score** | Mean of 1 to 5 score, latest review per order | Uses deduplicated `silver_order_reviews` grain (`1` row per `order_id`) |
| **Retention (month N)** | % of a cohort that orders again N months after their first order | Cohorts grouped by `first_order_ts` month on `customer_unique_id` |
