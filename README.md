# Quick Commerce Delivery & Retention Analysis (MySQL)

A self-learning project on **simulated data** for a fictional company, QuickKart. The data was generated for practice, with patterns built in.

## Question
Why are orders delayed or cancelled, and how is that linked to repeat purchases?

## Data
Six tables: stores, customers, products, orders, order_items, deliveries (8,000 unique orders).

## Cleaning
- Removed 40 duplicate order records
- Standardised 50 inconsistent city names
- Excluded 102 delivered orders with no delivery time from delay analysis

## Findings
- Ghaziabad 1 and Noida 2 delivered about 83% of orders late (other stores: 32-36%) and had the highest cancellation rates (12.8% and 10.6%, overall 7.5%)
- Late rate was about 59-64% from 6 to 10 pm
- Delivery delay (29.7%) and out-of-stock items (26.1%) led cancellation reasons
- Cancelled gross order value: about Rs 4.13 lakh
- Repeat rate: 95.7% after an on-time first order, 89.4% after a late one (a link, not proof of cause)

## Results
**Late rate by store**

![Late rate by store](store_late_rate.webp)

**Late rate by hour**

![Late rate by hour](Hourly_late_rate.webp)

## Recommendations
1. Review riders, packing time and distance at the two weak stores
2. Add capacity from 6 to 10 pm
3. Improve stock availability

## Skills used
Joins, aggregation, CASE, HAVING, CTEs, window functions

## How to run
Run `quick_commerce.sql` to build the database (it replaces any existing `quick_commerce` database), then `analysis.sql`.
