-- 02_monthly_trend.sql
-- Monthly order volume, customer count, GMV, AOV, and MoM GMV growth %
-- Note: 2016-09 to 2016-12 (293 orders) and 2018-09 (1 order) are incomplete boundary months.

WITH m AS (
  SELECT purchase_month,
         COUNT(*) AS orders,
         COUNT(DISTINCT customer_unique_id) AS customers,
         SUM(items_revenue) AS gmv
  FROM workspace.olist.v_valid_orders
  GROUP BY purchase_month
)
SELECT purchase_month, orders, customers,
       ROUND(gmv, 2) AS gmv,
       ROUND(gmv / orders, 2) AS aov,
       ROUND(100 * (gmv - LAG(gmv) OVER (ORDER BY purchase_month))
                 / LAG(gmv) OVER (ORDER BY purchase_month), 1) AS gmv_mom_pct
FROM m
ORDER BY purchase_month;
