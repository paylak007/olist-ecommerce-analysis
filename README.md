# Olist E-commerce Analysis (SQL)

End-to-end SQL analysis of the public Brazilian e-commerce dataset by Olist: data quality checks, sales trend, delivery performance, customer satisfaction and customer retention.

**Tools:** Python (pandas) to load data, SQLite, SQL (JOINs, CTEs, window functions, CASE), DB Browser for SQLite.

**Data:** [Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) — 9 tables, ~99k orders. Prices are in Brazilian reais (BRL). The raw CSV files and the database are not included in this repository.

## Key findings

1. **Strong growth, then a plateau.** For January–August, orders grew from 21,998 (2017) to 52,783 (2018), +140%; revenue grew from 2.99M to 7.22M, +141%. Since early 2018 monthly orders have stayed around 6–7 thousand, and revenue fell 14% from its May 2018 level (977,545) to August 2018 (838,577).
2. **Delivery was worst in peak periods.** Late deliveries were 3–5% in a normal month, but reached 14.3% in November 2017 (highest order volume, 7,288 delivered orders), 16.0% in February 2018 and 21.4% in March 2018. A likely explanation is that logistics could not keep up with demand; this analysis does not prove the cause.
3. **Late delivery is associated with much lower reviews.** Average review score is 4.29 for on-time orders (88,653 reviews) and 2.57 for late orders (7,700 reviews), a gap of 1.72 points. This is a correlation, not proven causation.
4. **Very low repeat purchases.** Of 93,358 customers with a delivered order, 97.0% (90,557) bought only once and 3.0% (2,801) bought two or more times.

**Recommendations:** (a) prepare logistics capacity before demand peaks, (b) track the late-delivery rate as a main KPI, (c) investigate retention actions for first-time buyers, since growth currently depends on new customers.

## Data quality findings

| Check | Result | Handling |
|---|---|---|
| Order status | 96,478 of 99,441 orders (97%) are `delivered` | Revenue and delivery analysis use only `delivered` |
| Customer identity | 99,441 `customer_id` but only 96,096 `customer_unique_id` | `customer_id` is per order; customers are counted by `customer_unique_id` |
| Date range | 2016-09 to 2018-10; 2016 has almost no orders and delivered orders after 2018-08 are very few | Analysis window: 2017-01 to 2018-08 |
| Delivered without delivery date | 8 orders | Excluded from delivery-time analysis |
| Duplicate `order_id` | 0 | — |
| Delivery date before purchase date | 0 | — |
| Orders without items | 775: 603 unavailable, 164 canceled, 5 created (expected); 2 invoiced and 1 shipped (anomalous) | Excluded from revenue analysis |

## Limitations

- Delivery-time results for the last months (2018-07, 2018-08) may be biased: only orders already delivered when the data was collected are included, so slower orders are missing (censoring bias).
- Review scores are associated with many factors besides delivery; the late-vs-on-time comparison does not control for them.
- The dataset covers about 2 years and one marketplace; findings may not generalize.

## Repository structure

```
load_data.py                  # loads the 9 CSV files into SQLite
sql/
  01_data_quality.sql
  02_monthly_trend.sql
  03_delivery_performance.sql
  04_delivery_vs_reviews.sql
  05_retention.sql
```

## How to reproduce

1. Download the dataset from Kaggle and put the CSV files in the project folder.
2. Run `python load_data.py` (needs pandas) to create `olist.db`.
3. Open `olist.db` in DB Browser for SQLite and run the files in `sql/`.

## Author

Paylak Janamyan — [GitHub](https://github.com/paylak007) · [LinkedIn](https://www.linkedin.com/in/paylak-janamyan-511081333)
