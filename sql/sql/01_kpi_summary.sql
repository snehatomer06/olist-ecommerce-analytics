-- 01_kpi_summary.sql
-- Headline business KPIs across all valid orders (workspace.olist.v_valid_orders)

SELECT
  COUNT(*)                                              AS orders,
  COUNT(DISTINCT customer_unique_id)                    AS customers,
  ROUND(SUM(items_revenue), 2)                          AS gmv,
  ROUND(SUM(items_revenue) / COUNT(*), 2)               AS aov,
  ROUND(100 * SUM(freight_total) / SUM(items_revenue), 1) AS freight_pct_of_gmv,
  ROUND(AVG(review_score), 2)                           AS avg_review,
  ROUND(AVG(delivery_days), 1)                          AS avg_delivery_days,
  ROUND(100 * AVG(is_late), 2)                          AS late_pct
FROM workspace.olist.v_valid_orders;
