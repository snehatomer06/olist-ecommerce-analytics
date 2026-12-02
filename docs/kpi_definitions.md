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

---

## RFM Scoring & Customer Segmentation Rules (`06_rfm_segmentation`)

Evaluated at `customer_unique_id` grain (`94,983` valid customers) using reference date `MAX(last_order_ts) + 1 day` (`2018-09-04`):

### 1. RFM Dimension Scoring (`1`–`5` / `1`–`3` Scale)

| Dimension | Definition | Scoring Method | Cutoffs / Distribution | Rationale |
| :--- | :--- | :--- | :--- | :--- |
| **Recency (`R`)** | Days since most recent valid order (`ref_date - last_order_ts`) | Reversed quintiles (`1`–`5`, where `5` = most recent) | ~20% per bin (`25%`: 119d, `50%`: 224d, `75%`: 352d) | Equal-sized recency tiers across the 2-year window |
| **Frequency (`F`)** | Count of valid orders (`order_count`) | Fixed business bins (`1`, `2`, `3`) | `F=1`: 1 order (`97.0%`)<br>`F=2`: 2 orders (`2.8%`)<br>`F=3`: 3+ orders (`0.2%`) | **Quantile scoring breaks** because ~97% of customers have `order_count = 1`, collapsing inner quantile cut points |
| **Monetary (`M`)** | Total item spend excluding freight (`total_spend`) | Standard quintiles (`1`–`5`, where `5` = highest spend) | ~20% per bin (`25%`: $47.90, `50%`: $89.89, `75%`: $155.00) | Separates top-quintile high-ticket buyers (`M >= 4`) |

### 2. Customer Segment Definitions (Evaluated Top-to-Bottom)

| Priority | Segment | Rule (`R`, `F`, `M`) | Customers | Business Action |
| :---: | :--- | :--- | :---: | :--- |
| **1** | **Loyal Repeaters** | `F >= 2` and `R >= 3` | 1,860 (`1.96%`) | VIP retention, early access, referral incentives |
| **2** | **Lapsed Repeaters** | `F >= 2` and `R < 3` | 1,027 (`1.08%`) | Targeted reactivation offers for proven repeat buyers |
| **3** | **New High-Value** | `F == 1`, `R >= 4`, `M >= 4` | 14,723 (`15.50%`) | Second-order onboarding flow to convert high-ticket newcomers |
| **4** | **New Customers** | `F == 1`, `R >= 4`, `M <= 3` | 22,094 (`23.26%`) | Post-purchase cross-sell recommendations |
| **5** | **At-Risk High-Value** | `F == 1`, `R <= 2`, `M >= 4` | 13,917 (`14.65%`) | High-priority win-back campaigns |
| **6** | **Dormant Low-Value** | `F == 1`, `R <= 2`, `M <= 3` | 22,969 (`24.18%`) | Low-cost automated email triggers only |
| **7** | **Mid-Tier One-Timers** | `F == 1`, `R == 3` (all `M`) | 18,393 (`19.36%`) | Nudge before sliding into `R <= 2` dormancy |
