# Olist E-Commerce SQL Project

SQL analysis of ~100K orders from the Olist Brazilian e-commerce marketplace, answering business questions about revenue, delivery, sellers and customers.

**Status:** In progress (started 19 Dec 2026). Updated after each working day.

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
- **Order outcomes:** 96,478 of 99,441 orders (97.0%) were delivered. 625 were canceled and 609 unavailable, so revenue analysis will use delivered orders only.
- **Reviews are not one per order:** 99,224 review rows, 98,410 unique review IDs and 98,673 unique orders. Some orders have several review rows, so reviews must be reduced to one row per order before joining, or counts get inflated.
- **Few returning customers:** 99,441 customer IDs map to 96,096 real people, so at most about 3% of orders come from returning customers.

## Planned analysis
- [x] Explore tables and check data quality
- [x] Orders by status
- [ ] Monthly revenue and growth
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
