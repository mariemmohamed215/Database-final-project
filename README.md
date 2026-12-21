# Fashion Store - E-Commerce Order Processing System

Introduction to Database Systems - Fall 2026, Alexandria National University

**Team:** Mariem Mohamed Ali (2304251) - A'laa Sherif (2304249)

An online clothing store (Flask + MySQL). Admins manage products, stock, supplier orders, promo codes and reports; customers search, use a cart, check out with an optional promo code and view their orders.

## Repository content

```
project-<group-id>/
  report.pdf          features, ERD, schema, normalization, constraints, transactions, every screen
  database_DDL.sql    creates the database, tables, view and triggers
  database_DML.sql    sample data for every feature
  website/            Flask application (app.py, config.py, templates/, static/)
  README.md
```

## Requirements

- MySQL 8.x (MariaDB 10.5+ also works)
- Python 3.9+

## How to run (step by step)

1. **Create the database and tables** (this drops and recreates `fashion_store`):
   ```
   mysql -u root -p < database_DDL.sql
   ```
2. **Load the sample data:**
   ```
   mysql -u root -p < database_DML.sql
   ```
3. **Install the Python packages:**
   ```
   cd website
   pip install -r requirements.txt
   ```
4. **Check the connection settings** in `website/config.py` (host, user, password, database). The MySQL password is already set there; you can also override any value with environment variables (`DB_HOST`, `DB_USER`, `DB_PASSWORD`, `DB_NAME`).
5. **Start the website:**
   ```
   python app.py
   ```
6. Open <http://127.0.0.1:5000>.

## Demo accounts

| Role | E-mail | Password |
|------|--------|----------|
| Admin | admin@fashionstore.com | Admin@123 |
| Admin | admin2@fashionstore.com | Admin@123 |
| Customer | sara@example.com (has a cart) | Customer@123 |
| Customer | omar@example.com, nour@example.com, ... | Customer@123 |

Promo codes to try at checkout: `WELCOME10` (10 %), `SAVE200` (200 EGP off orders of 1500+), `WINTER25` (25 % off orders of 1000+). `EXPIRED15` and `SUMMER20` are rejected on purpose.

## Quick demo script

1. Customer: search "jeans", size M, *in stock only* -> add to cart -> checkout with `WELCOME10` -> pay -> see the order in *My orders*.
2. Admin: *Stock* shows low-stock items -> *Reorder* -> *Supplier orders* -> *Confirm arrival* -> stock goes up.
3. Admin: *Promo codes* (create / deactivate) and *Reports*.
4. Try to break the rules (negative quantity, more than the stock, expired promo): the database refuses with a clear message.

## Notes

- Business rules are enforced in the database (CHECK constraints, UNIQUE/FOREIGN KEYs, triggers); checkout runs as one transaction (see report.pdf, sections 6 and 7).
- `database_DML.sql` loads sample orders through the same triggers; promo codes in it are valid until the end of 2027.
- `website/config.py` contains the MySQL password. Keep the GitHub repository **private**, or move the password to the `DB_PASSWORD` environment variable before making it public.
