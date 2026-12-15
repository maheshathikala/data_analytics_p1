# Olist E-commerce Sales Analytics

End-to-end analysis of the Olist Brazilian e-commerce dataset (about 100K orders, 9 related tables): load into MySQL, answer business questions with SQL, explore in Python, and present in dashboards.

## Dataset

Olist Brazilian E-commerce Public Dataset (Kaggle). The CSV files are not stored in this repo. Download them from Kaggle and place them in the `data/` folder.

## Database design

![ER diagram](docs/olist_er_diagram.png)

Table keys and relationships: [docs/tables.md](docs/tables.md)

## Business questions

**Sales**
1. How do revenue and order count change month by month?
2. Which product categories bring in the most revenue?
3. What is the average order value, and how does it vary by state?

**Customers**
4. What share of customers order more than once?
5. Which states have the most customers and the most revenue?

**Operations**
6. How long do deliveries take, and how often are they late?
7. Do late deliveries lead to lower review scores?
8. Which sellers have the best and worst average reviews (with a minimum number of orders)?

**Payments**
9. Which payment methods are most used?
10. Do orders paid in installments have a higher order value?

## Tools

MySQL, Python, Jupyter, Power BI, Git/GitHub

## Project structure

- `data/` source data (not committed)
- `sql/` schema and analysis queries
- `notebooks/` Python analysis
- `dashboards/` Power BI file and screenshots
- `docs/` ER diagram and notes