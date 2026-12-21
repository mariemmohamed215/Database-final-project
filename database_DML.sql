-- Sample data for Fashion Store (run after database_DDL.sql)
-- Logins: admin@fashionstore.com / Admin@123 ; customers / Customer@123
USE fashion_store;

INSERT INTO users (full_name,email,phone,address,role,password_hash) VALUES
('Mariem Mohamed Ali','admin@fashionstore.com','0100000001','Alexandria, Egypt','admin','pbkdf2:sha256:1000000$gdVbGqVoatyfkHbY$fc197580b5e9b2689cb130990747dd12ccec2b9062524fa80af09737b44469fa'),
('A''laa Sherif','admin2@fashionstore.com','0100000002','Alexandria, Egypt','admin','pbkdf2:sha256:1000000$gdVbGqVoatyfkHbY$fc197580b5e9b2689cb130990747dd12ccec2b9062524fa80af09737b44469fa'),
('Sara Hassan','sara@example.com','01011111111','12 Fouad St, Alexandria','customer','pbkdf2:sha256:1000000$4RzKOzQCiKr8kwk9$0e70b15527da7e29ec6e0c5ab1561be8dfe4705b9be817d2c9a0e1f357aecff6'),
('Omar Khaled','omar@example.com','01022222222','5 Corniche Rd, Alexandria','customer','pbkdf2:sha256:1000000$4RzKOzQCiKr8kwk9$0e70b15527da7e29ec6e0c5ab1561be8dfe4705b9be817d2c9a0e1f357aecff6'),
('Nour Ahmed','nour@example.com','01033333333','44 Smouha, Alexandria','customer','pbkdf2:sha256:1000000$4RzKOzQCiKr8kwk9$0e70b15527da7e29ec6e0c5ab1561be8dfe4705b9be817d2c9a0e1f357aecff6'),
('Youssef Adel','youssef@example.com','01044444444','9 Mostafa Kamel, Alexandria','customer','pbkdf2:sha256:1000000$4RzKOzQCiKr8kwk9$0e70b15527da7e29ec6e0c5ab1561be8dfe4705b9be817d2c9a0e1f357aecff6'),
('Hana Mostafa','hana@example.com','01055555555','21 Sporting, Alexandria','customer','pbkdf2:sha256:1000000$4RzKOzQCiKr8kwk9$0e70b15527da7e29ec6e0c5ab1561be8dfe4705b9be817d2c9a0e1f357aecff6'),
('Karim Tarek','karim@example.com','01066666666','77 Gleem, Alexandria','customer','pbkdf2:sha256:1000000$4RzKOzQCiKr8kwk9$0e70b15527da7e29ec6e0c5ab1561be8dfe4705b9be817d2c9a0e1f357aecff6'),
('Laila Samir','laila@example.com','01077777777','3 Stanley, Alexandria','customer','pbkdf2:sha256:1000000$4RzKOzQCiKr8kwk9$0e70b15527da7e29ec6e0c5ab1561be8dfe4705b9be817d2c9a0e1f357aecff6'),
('Ahmed Fathy','ahmed@example.com','01088888888','15 Miami, Alexandria','customer','pbkdf2:sha256:1000000$4RzKOzQCiKr8kwk9$0e70b15527da7e29ec6e0c5ab1561be8dfe4705b9be817d2c9a0e1f357aecff6');

INSERT INTO categories (name) VALUES ('T-Shirts'),('Jeans & Pants'),('Dresses'),('Jackets & Coats'),('Shoes'),('Accessories');

INSERT INTO suppliers (name,email,phone) VALUES ('Nile Textiles','sales@niletextiles.example','0223000001'),('Alex Denim Co.','orders@alexdenim.example','0333000002'),('Cairo Footwear','b2b@cairofoot.example','0225000003'),('Delta Fashion Wholesale','info@deltafashion.example','0502000004');

INSERT INTO products (name,description,category_id,supplier_id,size,color,price,stock_qty,reorder_level,reorder_qty,unit_cost) VALUES
('Classic Cotton Tee','100% cotton crew-neck t-shirt',1,1,'S','White',250,63,5,20,120),
('Classic Cotton Tee','100% cotton crew-neck t-shirt',1,1,'M','White',250,70,5,20,120),
('Classic Cotton Tee','100% cotton crew-neck t-shirt',1,1,'L','White',250,76,5,20,120),
('Classic Cotton Tee','100% cotton crew-neck t-shirt',1,1,'S','Black',250,90,5,20,120),
('Classic Cotton Tee','100% cotton crew-neck t-shirt',1,1,'M','Black',250,76,5,20,120),
('Classic Cotton Tee','100% cotton crew-neck t-shirt',1,1,'L','Black',250,80,5,20,120),
('Graphic Print Tee','Soft tee with a street-style print',1,1,'S','Navy',300,87,5,20,140),
('Graphic Print Tee','Soft tee with a street-style print',1,1,'M','Navy',300,90,5,20,140),
('Graphic Print Tee','Soft tee with a street-style print',1,1,'L','Navy',300,63,5,20,140),
('Slim Fit Jeans','Stretch denim, slim cut',2,2,'S','Blue',850,88,5,20,450),
('Slim Fit Jeans','Stretch denim, slim cut',2,2,'M','Blue',850,67,5,20,450),
('Slim Fit Jeans','Stretch denim, slim cut',2,2,'L','Blue',850,88,5,20,450),
('Slim Fit Jeans','Stretch denim, slim cut',2,2,'XL','Blue',850,79,5,20,450),
('Cargo Pants','Relaxed cargo pants with side pockets',2,2,'M','Khaki',780,79,5,20,400),
('Cargo Pants','Relaxed cargo pants with side pockets',2,2,'L','Khaki',780,77,5,20,400),
('Summer Floral Dress','Light floral midi dress',3,4,'S','Red',1100,73,5,20,600),
('Summer Floral Dress','Light floral midi dress',3,4,'M','Red',1100,85,5,20,600),
('Evening Maxi Dress','Elegant long evening dress',3,4,'S','Black',1800,78,5,20,950),
('Evening Maxi Dress','Elegant long evening dress',3,4,'M','Black',1800,77,5,20,950),
('Evening Maxi Dress','Elegant long evening dress',3,4,'L','Black',1800,86,5,20,950),
('Denim Jacket','Classic washed denim jacket',4,2,'M','Blue',1500,83,5,20,800),
('Denim Jacket','Classic washed denim jacket',4,2,'L','Blue',1500,84,5,20,800),
('Hooded Sweatshirt','Fleece-lined pullover hoodie',4,1,'M','Grey',900,84,5,20,450),
('Hooded Sweatshirt','Fleece-lined pullover hoodie',4,1,'L','Grey',900,75,5,20,450),
('Hooded Sweatshirt','Fleece-lined pullover hoodie',4,1,'M','Black',900,84,5,20,450),
('Hooded Sweatshirt','Fleece-lined pullover hoodie',4,1,'L','Black',900,84,5,20,450),
('Leather Belt','Genuine leather belt',6,4,'ONE','Brown',350,78,5,20,150),
('Wool Scarf','Warm wool scarf',6,4,'ONE','Beige',400,74,5,20,180),
('Canvas Sneakers','Everyday canvas sneakers',5,3,'S','White',1200,67,5,20,650),
('Canvas Sneakers','Everyday canvas sneakers',5,3,'M','White',1200,60,5,20,650),
('Canvas Sneakers','Everyday canvas sneakers',5,3,'L','White',1200,79,5,20,650),
('Running Shoes','Lightweight running shoes',5,3,'S','Black',1900,62,5,20,1050),
('Running Shoes','Lightweight running shoes',5,3,'M','Black',1900,63,5,20,1050),
('Running Shoes','Lightweight running shoes',5,3,'L','Black',1900,69,5,20,1050);

INSERT INTO promo_codes (code,discount_type,discount_value,min_order_total,valid_from,valid_to,max_uses,is_active) VALUES
('WELCOME10','percent',10,0,'2026-01-01','2027-12-31',NULL,1),
('SAVE200','fixed',200,1500,'2026-01-01','2027-12-31',5,1),
('WINTER25','percent',25,1000,'2026-12-01','2027-12-31',50,1),
('EXPIRED15','percent',15,0,'2026-01-01','2026-03-31',NULL,1),
('SUMMER20','percent',20,500,'2026-06-01','2026-08-31',100,0);

INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 9,1,'2026-09-11 14:19:00','delivered',address,90.0 FROM users WHERE user_id=9;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,23,1,900);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'wallet',NULL,'2026-09-11 14:19:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 8,1,'2026-09-13 11:47:00','delivered',address,205.0 FROM users WHERE user_id=8;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,10,1,850),(@oid,29,1,1200);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'wallet',NULL,'2026-09-13 11:47:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 5,1,'2026-09-13 20:16:00','delivered',address,40.0 FROM users WHERE user_id=5;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,28,1,400);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'cash_on_delivery',NULL,'2026-09-13 20:16:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 10,NULL,'2026-09-15 14:32:00','delivered',address,0 FROM users WHERE user_id=10;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,32,2,1900),(@oid,26,2,900),(@oid,34,3,1900);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'cash_on_delivery',NULL,'2026-09-15 14:32:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 6,NULL,'2026-09-15 17:45:00','delivered',address,0 FROM users WHERE user_id=6;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,14,3,780),(@oid,19,2,1800);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'card','2465','2026-09-15 17:45:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 7,NULL,'2026-09-16 09:43:00','delivered',address,0 FROM users WHERE user_id=7;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,23,3,900),(@oid,21,3,1500),(@oid,30,3,1200);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'card','1622','2026-09-16 09:43:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 5,NULL,'2026-09-20 17:33:00','delivered',address,0 FROM users WHERE user_id=5;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,28,3,400);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'cash_on_delivery',NULL,'2026-09-20 17:33:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 5,2,'2026-09-21 18:54:00','delivered',address,200 FROM users WHERE user_id=5;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,25,2,900);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'cash_on_delivery',NULL,'2026-09-21 18:54:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 9,1,'2026-10-03 20:09:00','delivered',address,25.0 FROM users WHERE user_id=9;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,2,1,250);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'cash_on_delivery',NULL,'2026-10-03 20:09:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 3,NULL,'2026-10-07 19:21:00','delivered',address,0 FROM users WHERE user_id=3;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,8,2,300),(@oid,20,2,1800);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'card','1186','2026-10-07 19:21:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 4,1,'2026-10-08 22:20:00','delivered',address,220.0 FROM users WHERE user_id=4;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,17,2,1100);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'card','8709','2026-10-08 22:20:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 9,1,'2026-10-19 11:49:00','delivered',address,168.0 FROM users WHERE user_id=9;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,15,1,780),(@oid,9,3,300);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'card','4634','2026-10-19 11:49:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 3,NULL,'2026-10-22 13:38:00','delivered',address,0 FROM users WHERE user_id=3;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,30,2,1200);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'card','7538','2026-10-22 13:38:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 9,NULL,'2026-10-26 11:18:00','delivered',address,0 FROM users WHERE user_id=9;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,1,1,250),(@oid,3,3,250);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'cash_on_delivery',NULL,'2026-10-26 11:18:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 4,NULL,'2026-10-28 08:52:00','delivered',address,0 FROM users WHERE user_id=4;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,32,2,1900),(@oid,21,2,1500),(@oid,14,2,780);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'card','5518','2026-10-28 08:52:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 7,NULL,'2026-10-28 13:58:00','delivered',address,0 FROM users WHERE user_id=7;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,32,2,1900);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'cash_on_delivery',NULL,'2026-10-28 13:58:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 3,1,'2026-10-28 21:48:00','delivered',address,520.0 FROM users WHERE user_id=3;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,13,1,850),(@oid,31,3,1200),(@oid,2,3,250);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'card','7139','2026-10-28 21:48:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 7,NULL,'2026-10-28 22:11:00','delivered',address,0 FROM users WHERE user_id=7;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,31,3,1200),(@oid,5,2,250);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'cash_on_delivery',NULL,'2026-10-28 22:11:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 10,NULL,'2026-11-05 16:51:00','delivered',address,0 FROM users WHERE user_id=10;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,15,1,780);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'wallet',NULL,'2026-11-05 16:51:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 5,1,'2026-11-06 20:12:00','delivered',address,80.0 FROM users WHERE user_id=5;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,1,2,250),(@oid,7,1,300);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'wallet',NULL,'2026-11-06 20:12:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 4,NULL,'2026-11-07 20:33:00','delivered',address,0 FROM users WHERE user_id=4;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,7,1,300),(@oid,14,1,780);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'wallet',NULL,'2026-11-07 20:33:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 3,1,'2026-11-09 13:12:00','delivered',address,190.0 FROM users WHERE user_id=3;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,4,3,250),(@oid,8,1,300),(@oid,11,1,850);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'cash_on_delivery',NULL,'2026-11-09 13:12:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 8,NULL,'2026-11-16 18:41:00','delivered',address,0 FROM users WHERE user_id=8;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,2,3,250),(@oid,28,1,400);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'card','3593','2026-11-16 18:41:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 4,1,'2026-11-18 20:12:00','delivered',address,90.0 FROM users WHERE user_id=4;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,8,3,300);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'wallet',NULL,'2026-11-18 20:12:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 10,NULL,'2026-11-22 13:26:00','delivered',address,0 FROM users WHERE user_id=10;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,12,1,850),(@oid,2,2,250),(@oid,23,3,900);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'card','8943','2026-11-22 13:26:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 8,NULL,'2026-11-22 13:59:00','delivered',address,0 FROM users WHERE user_id=8;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,2,3,250);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'card','6807','2026-11-22 13:59:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 5,1,'2026-11-22 19:45:00','delivered',address,590.0 FROM users WHERE user_id=5;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,20,2,1800),(@oid,2,2,250),(@oid,24,2,900);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'wallet',NULL,'2026-11-22 19:45:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 9,2,'2026-11-25 10:59:00','delivered',address,200 FROM users WHERE user_id=9;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,20,3,1800);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'card','3827','2026-11-25 10:59:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 7,NULL,'2026-11-25 20:40:00','delivered',address,0 FROM users WHERE user_id=7;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,10,2,850),(@oid,1,3,250);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'card','5899','2026-11-25 20:40:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 10,NULL,'2026-11-26 15:45:00','delivered',address,0 FROM users WHERE user_id=10;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,17,3,1100),(@oid,26,3,900),(@oid,20,3,1800);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'cash_on_delivery',NULL,'2026-11-26 15:45:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 6,NULL,'2026-11-26 19:04:00','delivered',address,0 FROM users WHERE user_id=6;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,26,3,900),(@oid,3,1,250),(@oid,13,1,850);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'cash_on_delivery',NULL,'2026-11-26 19:04:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 4,NULL,'2026-11-27 13:55:00','delivered',address,0 FROM users WHERE user_id=4;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,17,2,1100),(@oid,25,1,900),(@oid,19,3,1800);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'card','2650','2026-11-27 13:55:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 10,1,'2026-11-28 19:08:00','delivered',address,684.0 FROM users WHERE user_id=10;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,15,3,780),(@oid,31,3,1200),(@oid,9,3,300);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'card','9739','2026-11-28 19:08:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 4,NULL,'2026-12-01 17:27:00','delivered',address,0 FROM users WHERE user_id=4;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,10,1,850),(@oid,31,1,1200);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'card','6025','2026-12-01 17:27:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 3,NULL,'2026-12-07 13:46:00','paid',address,0 FROM users WHERE user_id=3;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,7,3,300);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'wallet',NULL,'2026-12-07 13:46:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 9,1,'2026-12-09 12:26:00','shipped',address,25.0 FROM users WHERE user_id=9;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,4,1,250);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'card','9335','2026-12-09 12:26:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 10,3,'2026-12-09 21:26:00','paid',address,1237.5 FROM users WHERE user_id=10;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,30,2,1200),(@oid,12,3,850);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'card','3324','2026-12-09 21:26:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 10,3,'2026-12-12 16:59:00','shipped',address,1087.5 FROM users WHERE user_id=10;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,24,2,900),(@oid,13,3,850);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'cash_on_delivery',NULL,'2026-12-12 16:59:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 10,NULL,'2026-12-13 14:35:00','shipped',address,0 FROM users WHERE user_id=10;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,3,2,250),(@oid,19,1,1800),(@oid,21,2,1500);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'cash_on_delivery',NULL,'2026-12-13 14:35:00');
INSERT INTO orders (user_id,promo_id,order_date,status,shipping_address,discount_amount) SELECT 8,1,'2026-12-13 14:47:00','paid',address,575.0 FROM users WHERE user_id=8;
SET @oid = LAST_INSERT_ID();
INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES (@oid,5,3,250),(@oid,22,3,1500),(@oid,6,2,250);
INSERT INTO payments (order_id,method,card_last4,paid_at) VALUES (@oid,'card','3657','2026-12-13 14:47:00');

-- Supplier orders: two received in the past, two still pending
INSERT INTO supplier_orders (supplier_id,created_by,created_at) VALUES (1,1,'2026-09-10 10:00:00');
SET @s1 = LAST_INSERT_ID();
INSERT INTO supplier_order_items (so_id,product_id,quantity,unit_cost) VALUES (@s1,1,30,120),(@s1,2,30,120);
UPDATE supplier_orders SET status='received', received_at='2026-09-15 12:00:00' WHERE so_id=@s1;
INSERT INTO supplier_orders (supplier_id,created_by,created_at) VALUES (2,2,'2026-10-02 09:30:00');
SET @s2 = LAST_INSERT_ID();
INSERT INTO supplier_order_items (so_id,product_id,quantity,unit_cost) VALUES (@s2,10,40,450),(@s2,21,25,800);
UPDATE supplier_orders SET status='received', received_at='2026-10-08 14:00:00' WHERE so_id=@s2;
INSERT INTO supplier_orders (supplier_id,created_by,created_at) VALUES (4,1,'2026-12-15 11:00:00');
SET @s3 = LAST_INSERT_ID();
INSERT INTO supplier_order_items (so_id,product_id,quantity,unit_cost) VALUES (@s3,18,20,950),(@s3,19,20,950);
INSERT INTO supplier_orders (supplier_id,created_by,created_at) VALUES (3,2,'2026-12-18 16:00:00');
SET @s4 = LAST_INSERT_ID();
INSERT INTO supplier_order_items (so_id,product_id,quantity,unit_cost) VALUES (@s4,32,20,1050);

-- Make a few products low on stock so the reorder feature can be demonstrated
UPDATE products SET stock_qty = 3 WHERE product_id IN (18,19);
UPDATE products SET stock_qty = 0 WHERE product_id = 25;
UPDATE products SET stock_qty = 4 WHERE product_id IN (33,12);
UPDATE products SET is_active = 0 WHERE product_id = 30;

-- A sample cart for one customer (Sara)
INSERT INTO cart_items (user_id,product_id,quantity) VALUES (3,3,1),(3,26,2);
