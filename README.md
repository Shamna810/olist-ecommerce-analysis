# Olist E-commerce Analysis: Delivery, Revenue and Customer Retention

## Business question
Olist's marketplace receives orders, but are customers coming back? What hurts satisfaction and revenue, and what should be fixed first?

## Data
[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle): about 100k orders from 2016 to 2018 across 9 related tables. The CSV files are not included here because of their size.

## Tools
PostgreSQL (SQL), Python (pandas, SQLAlchemy) for loading, Power BI for the dashboard.

## Method
1. Loaded 9 CSV files into PostgreSQL with a Python script (`load_data.py`).
2. Checked missing dates by order status, and built a `delivered_orders` view that excludes 8 delivered orders with no delivery date.
3. Analysed delivery, revenue, customers and products with joins, CTEs and window functions (`sql/` folder).
4. Segmented customers with RFM quartiles and measured cohort retention.
5. Built a 3-page Power BI dashboard (`results/olist_dashboard.pdf`).

## Key findings
- 99,441 orders came from 96,096 unique customers, so only about 3% of orders were repeat orders. `customer_unique_id`, not `customer_id`, identifies a real customer.
- 6,534 of 96,470 delivered orders (6.8%) arrived late.
- 62.4% of reviewed late orders got a bad review (2 stars or lower), against 9.2% of on-time orders. Average score: 2.27 late vs 4.29 on time.
- Late deliveries are concentrated in the northeast: Alagoas 21.4%, Maranhão 17.4%, Sergipe 15.2%, against 6.8% nationally. Rio de Janeiro (12.1%) has the most late orders among the high-rate states because of its volume.
- Late orders account for R$985,924 (7.5%) of R$13.2M delivered revenue.
- Only about 3% of customers ordered again. Customers whose first order was late returned at 2.73%, against 3.30% for on-time first orders, so lateness hurts reviews much more than repeat buying.
- Retention is very low in every monthly cohort (under 1% return exactly 1, 3 or 6 months later). The Nov 2017 Black Friday cohort retained no better.
- RFM: "At risk big spenders" (22,832 customers, average spend R$268, last order about 412 days ago) hold 39.6% of revenue, almost as much as "Champions" (41.1%).
- Revenue grew about 8x from Jan 2017 (R$112k) to Jan 2018 (R$925k), peaking in Nov 2017 (R$988k), then stayed flat at R$830k to R$980k a month through Aug 2018.
- Revenue is spread across categories: health_beauty (9.3%), watches_gifts (8.8%) and bed_bath_table (7.7%) lead.
![Executive summary](results/page1_summary.png)
![Customers and reviews](results/page2_customers.png)
![Delivery](results/page3_delivery.png)

## Recommendations
1. Reduce late deliveries, especially in the northeast, to protect review scores.
2. Run win-back campaigns for high-spending customers who haven't ordered in over a year (about 40% of revenue).
3. Add post-purchase follow-ups, since repeat buying is under 4% regardless of delivery experience.

## Limitations
- Associations, not proof of cause: late orders may also differ by distance, seller or product type.
- Data covers Sept 2016 to Aug 2018. Customers who return later are not captured.
- RFM segments use my own quartile cutoffs, and most customers bought only once, so "recency" mostly reflects when that single purchase happened.
- States with fewer than 200 delivered orders are excluded from state comparisons.
- "Black Friday" is the likely explanation of the Nov 2017 peak, not something the data proves.

## Version 2: bad-review prediction model
`notebooks/analysis.ipynb` loads delivered orders from PostgreSQL and predicts which will get a bad review (1 or 2 stars).

- Feature importance: delivery timing (`days_late` 0.40, `delivery_days` 0.32) accounts for about 72% of the random forest's importance, followed by number of items (0.13) and freight (0.07). State adds almost nothing once delivery time is known.
- Cutoff trade-off: at a 0.6 probability cutoff the model flags 2,586 of 19,165 test orders with 45% precision and 48% recall; at 0.7, 60% precision and 36% recall. The cutoff should match support capacity.
- The bad-review rate rises with delay: 9.2% for early deliveries, 12.3% on the due day, 32.2% for 1-3 days late, 67.6% for 4-7 days late and 79.2% for 8+ days late.
- Models: logistic regression (baseline) and a random forest, both with class weights because bad reviews are a minority. Evaluated on a 20% held-out test set.
- Results: random forest ROC AUC = [your number], recall for bad reviews = [your number], precision = [your number].
- Delivery timing is the strongest signal (see `results/feature_importance.png`).
- Limitation: delay is only known after delivery, so the model supports follow-up on delivered or late orders, not purchase-time prediction.

[Bad review rate by lateness](results/bad_review_by_lateness.png)
[Delivery days by state](results/delivery_days_by_state.png)
[Feature importance](results/feature_importance.png)

## Files
- `sql/`: all analysis queries
- `load_data.py`: loads the CSV files into PostgreSQL (asks for the password when run)
- `results/`: dashboard PDF and screenshots

## How to reproduce
1. Download the dataset and place the CSVs in a `data` folder.
2. Create a PostgreSQL database named `olist`.
3. Run `python load_data.py`.
4. Run the queries in `sql/` (create `delivered_orders` first, using `delivery_analysis.sql`).
4. Run `sql/00_create_views.sql` first, then the other queries in `sql/`.
