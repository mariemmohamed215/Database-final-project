-- =====================================================================
-- Fashion Store - E-Commerce Order Processing System
-- Alexandria National University - Introduction to Database Systems, Fall 2026
-- Team: Mariem Mohamed Ali (2304251), A'laa Sherif (2304249)
-- Target: MySQL 8.x (tested also on MariaDB 10.11)
-- =====================================================================
DROP DATABASE IF EXISTS fashion_store;
CREATE DATABASE fashion_store CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE fashion_store;

-- ---------------------------------------------------------------- users
CREATE TABLE users (
  user_id       INT AUTO_INCREMENT PRIMARY KEY,
  full_name     VARCHAR(100) NOT NULL,
  email         VARCHAR(120) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  phone         VARCHAR(20),
  address       VARCHAR(255),
  role          ENUM('admin','customer') NOT NULL DEFAULT 'customer',
  created_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT chk_users_email CHECK (email LIKE '%_@_%._%'),
  CONSTRAINT chk_users_name  CHECK (CHAR_LENGTH(TRIM(full_name)) > 0)
) ENGINE=InnoDB;

-- ----------------------------------------------------------- categories
CREATE TABLE categories (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(60) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- ------------------------------------------------------------ suppliers
CREATE TABLE suppliers (
  supplier_id INT AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(100) NOT NULL UNIQUE,
  email       VARCHAR(120),
  phone       VARCHAR(20)
) ENGINE=InnoDB;

-- ------------------------------------------------------------- products
-- Each size/colour combination is its own sellable item (own stock level).
CREATE TABLE products (
  product_id    INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(120) NOT NULL,
  description   VARCHAR(500),
  category_id   INT NOT NULL,
  supplier_id   INT NOT NULL,
  size          ENUM('XS','S','M','L','XL','XXL','ONE') NOT NULL,
  color         VARCHAR(30) NOT NULL,
  price         DECIMAL(10,2) NOT NULL,
  stock_qty     INT NOT NULL DEFAULT 0,
  reorder_level INT NOT NULL DEFAULT 5,   -- low-stock threshold
  reorder_qty   INT NOT NULL DEFAULT 20,  -- default quantity when reordering
  unit_cost     DECIMAL(10,2) NOT NULL,   -- what the supplier charges us
  is_active     TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT fk_prod_cat  FOREIGN KEY (category_id) REFERENCES categories(category_id),
  CONSTRAINT fk_prod_sup  FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
  CONSTRAINT uq_prod_variant UNIQUE (name, size, color),
  CONSTRAINT chk_prod_price  CHECK (price > 0),
  CONSTRAINT chk_prod_cost   CHECK (unit_cost >= 0),
  CONSTRAINT chk_prod_stock  CHECK (stock_qty >= 0),
  CONSTRAINT chk_prod_reord  CHECK (reorder_level >= 0 AND reorder_qty > 0)
) ENGINE=InnoDB;
CREATE INDEX idx_prod_name ON products(name);

-- ---------------------------------------------------------- cart_items
-- One open cart per customer: the cart is simply the set of rows of a user.
CREATE TABLE cart_items (
  user_id    INT NOT NULL,
  product_id INT NOT NULL,
  quantity   INT NOT NULL,
  added_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, product_id),
  CONSTRAINT fk_cart_user FOREIGN KEY (user_id)    REFERENCES users(user_id)       ON DELETE CASCADE,
  CONSTRAINT fk_cart_prod FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
  CONSTRAINT chk_cart_qty CHECK (quantity > 0)
) ENGINE=InnoDB;

-- --------------------------------------------------------- promo_codes
CREATE TABLE promo_codes (
  promo_id        INT AUTO_INCREMENT PRIMARY KEY,
  code            VARCHAR(30) NOT NULL UNIQUE,
  discount_type   ENUM('percent','fixed') NOT NULL,
  discount_value  DECIMAL(10,2) NOT NULL,
  min_order_total DECIMAL(10,2) NOT NULL DEFAULT 0,
  valid_from      DATE NOT NULL,
  valid_to        DATE NOT NULL,
  max_uses        INT NULL,                 -- NULL = unlimited
  is_active       TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT chk_promo_value CHECK (discount_value > 0),
  CONSTRAINT chk_promo_pct   CHECK (discount_type <> 'percent' OR discount_value <= 100),
  CONSTRAINT chk_promo_dates CHECK (valid_to >= valid_from),
  CONSTRAINT chk_promo_min   CHECK (min_order_total >= 0),
  CONSTRAINT chk_promo_max   CHECK (max_uses IS NULL OR max_uses > 0)
) ENGINE=InnoDB;

-- -------------------------------------------------------------- orders
-- Totals are NOT stored: they are derived by view v_order_totals.
-- discount_amount is a snapshot of the discount granted at checkout
-- (the promo code may be edited later, the order must not change).
CREATE TABLE orders (
  order_id         INT AUTO_INCREMENT PRIMARY KEY,
  user_id          INT NOT NULL,
  promo_id         INT NULL,
  order_date       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status           ENUM('paid','shipped','delivered','cancelled') NOT NULL DEFAULT 'paid',
  shipping_address VARCHAR(255) NOT NULL,
  discount_amount  DECIMAL(10,2) NOT NULL DEFAULT 0,
  CONSTRAINT fk_ord_user  FOREIGN KEY (user_id)  REFERENCES users(user_id),
  CONSTRAINT fk_ord_promo FOREIGN KEY (promo_id) REFERENCES promo_codes(promo_id),
  CONSTRAINT chk_ord_disc CHECK (discount_amount >= 0),
  CONSTRAINT chk_ord_promo_disc CHECK (promo_id IS NOT NULL OR discount_amount = 0)
) ENGINE=InnoDB;
CREATE INDEX idx_ord_user ON orders(user_id);

-- --------------------------------------------------------- order_items
-- unit_price is the price at purchase time (price changes later must not
-- alter history), so it is an independent fact of the line, not a copy.
CREATE TABLE order_items (
  order_id   INT NOT NULL,
  product_id INT NOT NULL,
  quantity   INT NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (order_id, product_id),
  CONSTRAINT fk_oi_order FOREIGN KEY (order_id)   REFERENCES orders(order_id) ON DELETE CASCADE,
  CONSTRAINT fk_oi_prod  FOREIGN KEY (product_id) REFERENCES products(product_id),
  CONSTRAINT chk_oi_qty   CHECK (quantity > 0),
  CONSTRAINT chk_oi_price CHECK (unit_price > 0)
) ENGINE=InnoDB;

-- ------------------------------------------------------------ payments
CREATE TABLE payments (
  payment_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id   INT NOT NULL UNIQUE,
  method     ENUM('card','cash_on_delivery','wallet') NOT NULL,
  card_last4 CHAR(4) NULL,
  paid_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_pay_order FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
  CONSTRAINT chk_pay_card CHECK (method <> 'card' OR card_last4 IS NOT NULL)
) ENGINE=InnoDB;

-- ------------------------------------------------------ supplier orders
CREATE TABLE supplier_orders (
  so_id         INT AUTO_INCREMENT PRIMARY KEY,
  supplier_id   INT NOT NULL,
  created_by    INT NOT NULL,                      -- admin who placed it
  created_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status        ENUM('pending','received','cancelled') NOT NULL DEFAULT 'pending',
  received_at   DATETIME NULL,
  CONSTRAINT fk_so_sup   FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
  CONSTRAINT fk_so_admin FOREIGN KEY (created_by)  REFERENCES users(user_id),
  CONSTRAINT chk_so_recv CHECK ((status = 'received') = (received_at IS NOT NULL))
) ENGINE=InnoDB;

CREATE TABLE supplier_order_items (
  so_id      INT NOT NULL,
  product_id INT NOT NULL,
  quantity   INT NOT NULL,
  unit_cost  DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (so_id, product_id),
  CONSTRAINT fk_soi_so   FOREIGN KEY (so_id)      REFERENCES supplier_orders(so_id) ON DELETE CASCADE,
  CONSTRAINT fk_soi_prod FOREIGN KEY (product_id) REFERENCES products(product_id),
  CONSTRAINT chk_soi_qty  CHECK (quantity > 0),
  CONSTRAINT chk_soi_cost CHECK (unit_cost >= 0)
) ENGINE=InnoDB;

-- =====================================================================
-- VIEWS
-- =====================================================================
CREATE VIEW v_order_totals AS
SELECT o.order_id, o.user_id, o.order_date, o.status, o.promo_id,
       COALESCE(SUM(oi.quantity * oi.unit_price), 0)                  AS subtotal,
       o.discount_amount,
       COALESCE(SUM(oi.quantity * oi.unit_price), 0) - o.discount_amount AS total
FROM orders o
LEFT JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id, o.user_id, o.order_date, o.status, o.promo_id, o.discount_amount;

-- =====================================================================
-- TRIGGERS  (business rules enforced inside the database)
-- =====================================================================
DELIMITER $$

-- Only active products may be put in a cart, and not more than the stock.
CREATE TRIGGER trg_cart_bi BEFORE INSERT ON cart_items FOR EACH ROW
BEGIN
  DECLARE v_active TINYINT; DECLARE v_stock INT;
  SELECT is_active, stock_qty INTO v_active, v_stock FROM products WHERE product_id = NEW.product_id;
  IF v_active = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This product is no longer sold';
  END IF;
  IF NEW.quantity > v_stock THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Requested quantity exceeds available stock';
  END IF;
END$$

CREATE TRIGGER trg_cart_bu BEFORE UPDATE ON cart_items FOR EACH ROW
BEGIN
  DECLARE v_stock INT;
  SELECT stock_qty INTO v_stock FROM products WHERE product_id = NEW.product_id;
  IF NEW.quantity > v_stock THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Requested quantity exceeds available stock';
  END IF;
END$$

-- Promo code must be valid when an order uses it (active, in date range,
-- not exhausted, minimum met is checked after items exist -> see app + below).
CREATE TRIGGER trg_orders_bi BEFORE INSERT ON orders FOR EACH ROW
BEGIN
  DECLARE v_active TINYINT; DECLARE v_from DATE; DECLARE v_to DATE;
  DECLARE v_max INT; DECLARE v_used INT;
  DECLARE v_role VARCHAR(10);
  SELECT role INTO v_role FROM users WHERE user_id = NEW.user_id;
  IF v_role <> 'customer' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only customers can place orders';
  END IF;
  IF NEW.promo_id IS NOT NULL THEN
    SELECT is_active, valid_from, valid_to, max_uses
      INTO v_active, v_from, v_to, v_max FROM promo_codes WHERE promo_id = NEW.promo_id;
    IF v_active = 0 OR CURDATE() NOT BETWEEN v_from AND v_to THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Promo code is not valid';
    END IF;
    IF v_max IS NOT NULL THEN
      SELECT COUNT(*) INTO v_used FROM orders
        WHERE promo_id = NEW.promo_id AND status <> 'cancelled';
      IF v_used >= v_max THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Promo code usage limit reached';
      END IF;
    END IF;
  END IF;
END$$

-- Selling an item: refuse if not enough stock / inactive; freeze the price.
CREATE TRIGGER trg_oi_bi BEFORE INSERT ON order_items FOR EACH ROW
BEGIN
  DECLARE v_stock INT; DECLARE v_active TINYINT;
  SELECT stock_qty, is_active INTO v_stock, v_active
    FROM products WHERE product_id = NEW.product_id;
  IF v_active = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Product is no longer sold';
  END IF;
  IF v_stock < NEW.quantity THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient stock for an item in the order';
  END IF;
END$$

-- Stock decreases automatically when an order line is created ...
CREATE TRIGGER trg_oi_ai AFTER INSERT ON order_items FOR EACH ROW
BEGIN
  UPDATE products SET stock_qty = stock_qty - NEW.quantity WHERE product_id = NEW.product_id;
END$$

-- ... and is given back when an order is cancelled.
CREATE TRIGGER trg_orders_au AFTER UPDATE ON orders FOR EACH ROW
BEGIN
  IF OLD.status <> 'cancelled' AND NEW.status = 'cancelled' THEN
    UPDATE products p JOIN order_items oi ON oi.product_id = p.product_id
       SET p.stock_qty = p.stock_qty + oi.quantity
     WHERE oi.order_id = NEW.order_id;
  END IF;
END$$

-- A supplier order can only contain products of that supplier, and only
-- while it is still pending.
CREATE TRIGGER trg_soi_bi BEFORE INSERT ON supplier_order_items FOR EACH ROW
BEGIN
  DECLARE v_sup INT; DECLARE v_psup INT; DECLARE v_status VARCHAR(10);
  SELECT supplier_id, status INTO v_sup, v_status FROM supplier_orders WHERE so_id = NEW.so_id;
  SELECT supplier_id INTO v_psup FROM products WHERE product_id = NEW.product_id;
  IF v_sup <> v_psup THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Product does not belong to this supplier';
  END IF;
  IF v_status <> 'pending' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Supplier order is not pending';
  END IF;
END$$

-- Only an admin may create supplier orders.
CREATE TRIGGER trg_so_bi BEFORE INSERT ON supplier_orders FOR EACH ROW
BEGIN
  DECLARE v_role VARCHAR(10);
  SELECT role INTO v_role FROM users WHERE user_id = NEW.created_by;
  IF v_role <> 'admin' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only admins can create supplier orders';
  END IF;
END$$

-- Status rules: received/cancelled are final; receiving adds stock.
CREATE TRIGGER trg_so_bu BEFORE UPDATE ON supplier_orders FOR EACH ROW
BEGIN
  IF OLD.status <> 'pending' AND NEW.status <> OLD.status THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A closed supplier order cannot change status';
  END IF;
  IF OLD.status = 'pending' AND NEW.status = 'received' AND NEW.received_at IS NULL THEN
    SET NEW.received_at = NOW();
  END IF;
END$$

CREATE TRIGGER trg_so_au AFTER UPDATE ON supplier_orders FOR EACH ROW
BEGIN
  IF OLD.status = 'pending' AND NEW.status = 'received' THEN
    UPDATE products p JOIN supplier_order_items i ON i.product_id = p.product_id
       SET p.stock_qty = p.stock_qty + i.quantity
     WHERE i.so_id = NEW.so_id;
  END IF;
END$$

DELIMITER ;
