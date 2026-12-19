# Olist E-Commerce SQL Project

SQL analysis of ~100K orders from the Olist Brazilian e-commerce marketplace, answering business questions about revenue, delivery, sellers and customers.

**Status:** In progress (started 19 Dec 2026). Updated after each working day. Last update: Day 3.

## Dataset
[Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle. 9 related tables (orders, items, payments, customers, sellers, products, reviews, geolocation, category translation). Raw data is not stored in this repo.

## Tools
SQL (DuckDB), Python (to run the queries and load the CSVs).

## How to reproduce
1. Download the dataset from Kaggle and unzip it.
2. Set `path` in `queries/00_setup.py` to your folder and run it to load the tables.
3. Run the queries in `queries/` in order.

## Table guide (what one row means)
| Table | One row = |
|---|---|
| orders | One order, with status and timestamps |
| items | One item within an order (an order can have several rows) |
| payments | One payment record for an order (an order can have several rows) |
| customers | One customer_id per order; customer_unique_id identifies the real person |
| sellers | One seller on the marketplace |
| products | One unique product |
| reviews | One review row linked to an order (not strictly one per order, see findings) |

## Key findings so far
- **Order outcomes:** 96,478 of 99,441 orders (97.0%) were delivered. 625 were canceled and 609 unavailable, so revenue analysis uses delivered orders only.
- **Reviews are not one per order:** 99,224 review rows, 98,410 unique review IDs and 98,673 unique orders. Some orders have 2 or 3 review rows, so reviews must be reduced to one row per order before joining, or counts get inflated.
- **768 orders (0.8%) have no review.**
- **Few returning customers:** 2,997 of 96,096 real people (3.1%) ordered more than once.
- **Revenue grew strongly through 2017 and then plateaued:** monthly item revenue rose from about 112K (Jan 2017) to about 988K (Nov 2017, a one-month spike) and stayed between about 826K and 978K per month through Aug 2018.
- **Data limits:** 2016 has almost no data (Nov 2016 is missing) and the data ends in Aug 2018, so trend analysis uses Jan 2017 to Aug 2018.
- **Revenue definition:** SUM of item price, excluding freight, for delivered orders only.

## Planned analysis
- [x] Explore tables and check data quality
- [x] Orders by status
- [x] Monthly revenue and growth
- [ ] Reduce reviews to one row per order
- [ ] Top categories
- [ ] Seller concentration
- [ ] Delivery performance vs. promise
- [ ] Delivery delay vs. review score
- [ ] Customer retention
- [ ] Recommendations for management

## Files
- `queries/00_setup.py`: loads the CSVs into DuckDB tables
- `queries/01_explore.sql`: table exploration and total order count
- `queries/02_order_status.sql`: orders by status, review and customer checks
- `queries/03_revenue.sql`: repeat buyers, reviews check and monthly revenue
