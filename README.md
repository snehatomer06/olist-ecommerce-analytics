# Olist E-commerce Revenue & Retention Analytics

**Business question:** Why does a marketplace with strong order volume have weak repeat purchases, and where should the business act first to grow revenue?

**Stack:** Databricks (PySpark, Delta, SQL) · Python/NumPy · Tableau Public · GitHub

**Dataset:** Olist Brazilian E-commerce (about 100k orders, 9 CSV files)

## Architecture
Raw CSVs → Bronze (raw Delta) → Silver (cleaned, typed, deduplicated) → Gold (analysis-ready) → Tableau dashboard

## Progress
- [x] Bronze ingestion and data quality audit
- [x] Silver cleaning and gold modeling
- [x] KPI framework and SQL
- [x] RFM segmentation and cohort retention (NumPy)
- [ ] Statistical test and scenario model
- [ ] Tableau dashboard
- [ ] Executive memo

## Repo structure
notebooks/ · sql/ · dashboard/ · docs/
