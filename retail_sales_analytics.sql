-- =====================================================================
-- Project : Retail Sales Analytics (SQL)
-- Author  : Shreyansh Kumar
-- Dialect : SQLite 3.25+ (ANSI SQL; MySQL/PostgreSQL notes inline)
-- Purpose : Design a normalized schema and answer real business
--           questions using JOINs, CTEs, window functions, subqueries,
--           aggregation, views and indexes.
-- =====================================================================

PRAGMA foreign_keys = ON;

DROP VIEW  IF EXISTS vw_order_revenue;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

-- ---------------------------------------------------------------------
-- 1. SCHEMA (normalized, with constraints)
-- ---------------------------------------------------------------------
CREATE TABLE customers (
    customer_id  INTEGER PRIMARY KEY,
    full_name    TEXT NOT NULL,
    email        TEXT NOT NULL UNIQUE,
    city         TEXT NOT NULL,
    state        TEXT NOT NULL,
    signup_date  DATE NOT NULL
);

CREATE TABLE products (
    product_id    INTEGER PRIMARY KEY,
    product_name  TEXT NOT NULL,
    category      TEXT NOT NULL,
    unit_price    NUMERIC NOT NULL CHECK (unit_price > 0)
);

CREATE TABLE orders (
    order_id     INTEGER PRIMARY KEY,
    customer_id  INTEGER NOT NULL,
    order_date   DATE NOT NULL,
    status       TEXT NOT NULL CHECK (status IN ('Delivered','Shipped','Cancelled')),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    item_id     INTEGER PRIMARY KEY,
    order_id    INTEGER NOT NULL,
    product_id  INTEGER NOT NULL,
    quantity    INTEGER NOT NULL CHECK (quantity > 0),
    unit_price  NUMERIC NOT NULL,          -- price at time of sale
    FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Indexes on foreign keys / frequent filter columns
CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orders_date     ON orders(order_date);
CREATE INDEX idx_items_order     ON order_items(order_id);
CREATE INDEX idx_items_product   ON order_items(product_id);

-- ---------------------------------------------------------------------
-- 2. DATA
-- ---------------------------------------------------------------------
INSERT INTO customers (customer_id, full_name, email, city, state, signup_date) VALUES
  (1, 'Aarav Iyer', 'aarav1@example.com', 'Chennai', 'Tamil Nadu', '2026-07-09'),
  (2, 'Priya Singh', 'priya2@example.com', 'Bengaluru', 'Karnataka', '2026-02-27'),
  (3, 'Rohan Reddy', 'rohan3@example.com', 'Pune', 'Maharashtra', '2026-01-27'),
  (4, 'Ananya Kumar', 'ananya4@example.com', 'Chennai', 'Tamil Nadu', '2026-06-01'),
  (5, 'Vikram Menon', 'vikram5@example.com', 'Chennai', 'Tamil Nadu', '2026-01-08'),
  (6, 'Sneha Iyer', 'sneha6@example.com', 'Bengaluru', 'Karnataka', '2026-03-01'),
  (7, 'Karthik Kumar', 'karthik7@example.com', 'Hyderabad', 'Telangana', '2026-01-07'),
  (8, 'Divya Kumar', 'divya8@example.com', 'Bengaluru', 'Karnataka', '2026-07-03'),
  (9, 'Arjun Kumar', 'arjun9@example.com', 'Delhi', 'Delhi', '2026-02-26'),
  (10, 'Meera Gupta', 'meera10@example.com', 'Hyderabad', 'Telangana', '2026-03-13'),
  (11, 'Rahul Sharma', 'rahul11@example.com', 'Bengaluru', 'Karnataka', '2026-06-28'),
  (12, 'Kavya Menon', 'kavya12@example.com', 'Mumbai', 'Maharashtra', '2026-03-13'),
  (13, 'Siddharth Reddy', 'siddharth13@example.com', 'Bengaluru', 'Karnataka', '2026-07-15'),
  (14, 'Isha Patel', 'isha14@example.com', 'Chennai', 'Tamil Nadu', '2026-01-24'),
  (15, 'Manoj Menon', 'manoj15@example.com', 'Chennai', 'Tamil Nadu', '2026-04-02'),
  (16, 'Pooja Patel', 'pooja16@example.com', 'Hyderabad', 'Telangana', '2026-03-09'),
  (17, 'Harsh Sharma', 'harsh17@example.com', 'Pune', 'Maharashtra', '2026-04-28'),
  (18, 'Nisha Kumar', 'nisha18@example.com', 'Chennai', 'Tamil Nadu', '2026-04-07'),
  (19, 'Varun Iyer', 'varun19@example.com', 'Hyderabad', 'Telangana', '2026-03-17'),
  (20, 'Lakshmi Das', 'lakshmi20@example.com', 'Mumbai', 'Maharashtra', '2026-05-28'),
  (21, 'Aditya Nair', 'aditya21@example.com', 'Pune', 'Maharashtra', '2026-01-18'),
  (22, 'Shreya Sharma', 'shreya22@example.com', 'Pune', 'Maharashtra', '2026-02-28'),
  (23, 'Naveen Singh', 'naveen23@example.com', 'Chennai', 'Tamil Nadu', '2026-03-01'),
  (24, 'Tanvi Iyer', 'tanvi24@example.com', 'Delhi', 'Delhi', '2026-03-13'),
  (25, 'Deepak Gupta', 'deepak25@example.com', 'Pune', 'Maharashtra', '2026-04-04');

INSERT INTO products (product_id, product_name, category, unit_price) VALUES
  (1, 'Wireless Mouse', 'Electronics', 799),
  (2, 'Mechanical Keyboard', 'Electronics', 3499),
  (3, 'USB-C Hub', 'Electronics', 1999),
  (4, 'Noise Cancelling Headphones', 'Electronics', 7999),
  (5, 'Laptop Backpack', 'Accessories', 1499),
  (6, 'Phone Stand', 'Accessories', 499),
  (7, 'Desk Lamp', 'Home Office', 1299),
  (8, 'Ergonomic Chair', 'Home Office', 11999),
  (9, 'Notebook Pack', 'Stationery', 349),
  (10, 'Gel Pen Set', 'Stationery', 199),
  (11, 'Webcam HD', 'Electronics', 2499),
  (12, 'Monitor Stand', 'Home Office', 1799);

INSERT INTO orders (order_id, customer_id, order_date, status) VALUES
  (1, 2, '2026-08-29', 'Delivered'),
  (2, 10, '2026-05-23', 'Delivered'),
  (3, 12, '2026-09-22', 'Delivered'),
  (4, 16, '2026-08-09', 'Delivered'),
  (5, 6, '2026-10-06', 'Cancelled'),
  (6, 2, '2026-05-21', 'Delivered'),
  (7, 7, '2026-10-26', 'Delivered'),
  (8, 2, '2026-10-09', 'Delivered'),
  (9, 8, '2026-07-15', 'Delivered'),
  (10, 5, '2026-04-27', 'Delivered'),
  (11, 11, '2026-07-16', 'Delivered'),
  (12, 3, '2026-10-03', 'Delivered'),
  (13, 5, '2026-10-18', 'Delivered'),
  (14, 7, '2026-06-26', 'Cancelled'),
  (15, 1, '2026-07-20', 'Delivered'),
  (16, 6, '2026-10-29', 'Delivered'),
  (17, 5, '2026-03-28', 'Delivered'),
  (18, 12, '2026-04-25', 'Delivered'),
  (19, 5, '2026-07-21', 'Delivered'),
  (20, 1, '2026-07-12', 'Delivered'),
  (21, 15, '2026-04-08', 'Delivered'),
  (22, 18, '2026-10-19', 'Delivered'),
  (23, 7, '2026-04-01', 'Delivered'),
  (24, 5, '2026-05-20', 'Delivered'),
  (25, 7, '2026-06-29', 'Delivered'),
  (26, 7, '2026-03-21', 'Cancelled'),
  (27, 7, '2026-08-09', 'Delivered'),
  (28, 4, '2026-08-01', 'Delivered'),
  (29, 1, '2026-07-26', 'Delivered'),
  (30, 3, '2026-10-11', 'Shipped'),
  (31, 18, '2026-04-23', 'Delivered'),
  (32, 8, '2026-08-23', 'Delivered'),
  (33, 13, '2026-07-16', 'Delivered'),
  (34, 6, '2026-10-05', 'Shipped'),
  (35, 19, '2026-05-16', 'Shipped'),
  (36, 6, '2026-10-07', 'Delivered'),
  (37, 17, '2026-05-10', 'Delivered'),
  (38, 16, '2026-09-25', 'Cancelled'),
  (39, 1, '2026-08-18', 'Delivered'),
  (40, 15, '2026-10-27', 'Delivered'),
  (41, 3, '2026-06-07', 'Delivered'),
  (42, 9, '2026-08-17', 'Delivered'),
  (43, 7, '2026-07-14', 'Delivered'),
  (44, 4, '2026-08-08', 'Delivered'),
  (45, 2, '2026-03-23', 'Delivered'),
  (46, 9, '2026-06-09', 'Delivered'),
  (47, 9, '2026-08-15', 'Delivered'),
  (48, 8, '2026-08-02', 'Delivered'),
  (49, 3, '2026-08-12', 'Delivered'),
  (50, 5, '2026-08-19', 'Delivered'),
  (51, 2, '2026-03-24', 'Delivered'),
  (52, 4, '2026-06-02', 'Delivered'),
  (53, 5, '2026-10-24', 'Delivered'),
  (54, 17, '2026-10-30', 'Delivered'),
  (55, 3, '2026-04-09', 'Delivered'),
  (56, 1, '2026-07-17', 'Delivered'),
  (57, 4, '2026-10-25', 'Delivered'),
  (58, 4, '2026-06-20', 'Delivered'),
  (59, 17, '2026-11-05', 'Delivered'),
  (60, 10, '2026-10-26', 'Delivered'),
  (61, 7, '2026-03-14', 'Delivered'),
  (62, 5, '2026-08-20', 'Delivered'),
  (63, 1, '2026-08-27', 'Delivered'),
  (64, 11, '2026-07-05', 'Delivered'),
  (65, 3, '2026-10-29', 'Delivered'),
  (66, 8, '2026-07-09', 'Delivered'),
  (67, 18, '2026-09-09', 'Delivered'),
  (68, 10, '2026-08-02', 'Cancelled'),
  (69, 4, '2026-10-06', 'Delivered'),
  (70, 1, '2026-10-02', 'Delivered'),
  (71, 8, '2026-10-22', 'Delivered'),
  (72, 3, '2026-07-04', 'Delivered'),
  (73, 4, '2026-11-09', 'Delivered'),
  (74, 4, '2026-07-20', 'Shipped'),
  (75, 1, '2026-09-25', 'Delivered'),
  (76, 12, '2026-04-17', 'Delivered'),
  (77, 4, '2026-08-24', 'Delivered'),
  (78, 2, '2026-06-07', 'Delivered'),
  (79, 19, '2026-06-03', 'Delivered'),
  (80, 20, '2026-07-23', 'Delivered'),
  (81, 3, '2026-05-04', 'Delivered'),
  (82, 3, '2026-05-04', 'Delivered'),
  (83, 3, '2026-11-01', 'Delivered'),
  (84, 4, '2026-06-20', 'Delivered'),
  (85, 21, '2026-04-30', 'Shipped'),
  (86, 3, '2026-10-06', 'Delivered'),
  (87, 19, '2026-06-15', 'Delivered'),
  (88, 1, '2026-07-23', 'Delivered'),
  (89, 18, '2026-06-10', 'Delivered'),
  (90, 9, '2026-07-15', 'Delivered'),
  (91, 12, '2026-07-26', 'Delivered'),
  (92, 10, '2026-07-18', 'Delivered'),
  (93, 1, '2026-07-28', 'Cancelled'),
  (94, 7, '2026-05-29', 'Delivered'),
  (95, 4, '2026-08-12', 'Delivered'),
  (96, 9, '2026-09-22', 'Shipped'),
  (97, 4, '2026-08-13', 'Delivered'),
  (98, 4, '2026-11-11', 'Delivered'),
  (99, 6, '2026-07-26', 'Delivered'),
  (100, 6, '2026-04-17', 'Delivered'),
  (101, 9, '2026-05-18', 'Delivered'),
  (102, 5, '2026-05-14', 'Delivered'),
  (103, 3, '2026-09-29', 'Delivered'),
  (104, 15, '2026-10-15', 'Shipped'),
  (105, 21, '2026-07-01', 'Cancelled'),
  (106, 5, '2026-03-19', 'Delivered'),
  (107, 10, '2026-09-26', 'Delivered'),
  (108, 4, '2026-09-20', 'Delivered'),
  (109, 1, '2026-07-17', 'Delivered'),
  (110, 11, '2026-07-13', 'Delivered');

INSERT INTO order_items (item_id, order_id, product_id, quantity, unit_price) VALUES
  (1, 1, 12, 3, 1799),
  (2, 1, 11, 1, 2499),
  (3, 1, 2, 3, 3499),
  (4, 2, 5, 1, 1499),
  (5, 2, 11, 1, 2499),
  (6, 2, 9, 1, 349),
  (7, 2, 4, 1, 7999),
  (8, 3, 4, 3, 7999),
  (9, 4, 7, 1, 1299),
  (10, 4, 11, 1, 2499),
  (11, 4, 8, 1, 11999),
  (12, 4, 3, 3, 1999),
  (13, 5, 6, 2, 499),
  (14, 5, 4, 1, 7999),
  (15, 5, 3, 1, 1999),
  (16, 5, 9, 1, 349),
  (17, 6, 7, 2, 1299),
  (18, 7, 9, 3, 349),
  (19, 7, 1, 1, 799),
  (20, 7, 2, 1, 3499),
  (21, 8, 1, 3, 799),
  (22, 8, 5, 1, 1499),
  (23, 8, 9, 1, 349),
  (24, 8, 3, 3, 1999),
  (25, 9, 10, 1, 199),
  (26, 10, 4, 3, 7999),
  (27, 10, 1, 1, 799),
  (28, 10, 12, 1, 1799),
  (29, 11, 11, 3, 2499),
  (30, 11, 8, 1, 11999),
  (31, 12, 12, 2, 1799),
  (32, 12, 5, 1, 1499),
  (33, 13, 4, 1, 7999),
  (34, 13, 2, 1, 3499),
  (35, 14, 1, 1, 799),
  (36, 14, 2, 1, 3499),
  (37, 15, 5, 2, 1499),
  (38, 15, 11, 1, 2499),
  (39, 16, 7, 2, 1299),
  (40, 16, 4, 1, 7999),
  (41, 16, 2, 2, 3499),
  (42, 16, 10, 2, 199),
  (43, 17, 7, 1, 1299),
  (44, 18, 4, 2, 7999),
  (45, 18, 9, 1, 349),
  (46, 19, 2, 3, 3499),
  (47, 19, 8, 1, 11999),
  (48, 20, 7, 2, 1299),
  (49, 20, 8, 1, 11999),
  (50, 21, 7, 1, 1299),
  (51, 22, 12, 1, 1799),
  (52, 22, 9, 1, 349),
  (53, 22, 8, 1, 11999),
  (54, 22, 3, 1, 1999),
  (55, 23, 1, 3, 799),
  (56, 24, 3, 1, 1999),
  (57, 25, 10, 1, 199),
  (58, 26, 7, 3, 1299),
  (59, 27, 11, 1, 2499),
  (60, 27, 6, 1, 499),
  (61, 28, 2, 3, 3499),
  (62, 28, 1, 3, 799),
  (63, 28, 8, 1, 11999),
  (64, 29, 6, 1, 499),
  (65, 29, 2, 1, 3499),
  (66, 30, 10, 1, 199),
  (67, 30, 11, 3, 2499),
  (68, 30, 9, 1, 349),
  (69, 31, 2, 1, 3499),
  (70, 31, 12, 1, 1799),
  (71, 31, 9, 1, 349),
  (72, 32, 9, 1, 349),
  (73, 32, 8, 1, 11999),
  (74, 32, 5, 2, 1499),
  (75, 33, 11, 1, 2499),
  (76, 33, 5, 2, 1499),
  (77, 34, 2, 1, 3499),
  (78, 35, 6, 3, 499),
  (79, 36, 5, 1, 1499),
  (80, 37, 11, 1, 2499),
  (81, 37, 2, 3, 3499),
  (82, 38, 4, 1, 7999),
  (83, 38, 3, 2, 1999),
  (84, 39, 5, 1, 1499),
  (85, 39, 3, 2, 1999),
  (86, 40, 8, 1, 11999),
  (87, 40, 6, 1, 499),
  (88, 41, 5, 1, 1499),
  (89, 41, 2, 3, 3499),
  (90, 41, 12, 2, 1799),
  (91, 42, 5, 1, 1499),
  (92, 43, 10, 2, 199),
  (93, 44, 7, 3, 1299),
  (94, 45, 9, 3, 349),
  (95, 46, 2, 1, 3499),
  (96, 46, 11, 1, 2499),
  (97, 46, 6, 3, 499),
  (98, 46, 10, 1, 199),
  (99, 47, 9, 2, 349),
  (100, 47, 3, 2, 1999),
  (101, 47, 4, 1, 7999),
  (102, 48, 5, 1, 1499),
  (103, 49, 8, 2, 11999),
  (104, 49, 11, 1, 2499),
  (105, 49, 4, 1, 7999),
  (106, 49, 9, 1, 349),
  (107, 50, 11, 1, 2499),
  (108, 50, 5, 1, 1499),
  (109, 51, 10, 3, 199),
  (110, 51, 2, 1, 3499),
  (111, 51, 8, 2, 11999),
  (112, 51, 7, 2, 1299),
  (113, 52, 4, 1, 7999),
  (114, 52, 3, 3, 1999),
  (115, 52, 9, 1, 349),
  (116, 52, 8, 1, 11999),
  (117, 53, 8, 2, 11999),
  (118, 53, 10, 3, 199),
  (119, 53, 9, 2, 349),
  (120, 54, 4, 3, 7999),
  (121, 54, 11, 2, 2499),
  (122, 54, 5, 1, 1499),
  (123, 55, 5, 1, 1499),
  (124, 55, 6, 3, 499),
  (125, 56, 12, 1, 1799),
  (126, 56, 4, 2, 7999),
  (127, 57, 4, 2, 7999),
  (128, 58, 1, 2, 799),
  (129, 58, 6, 3, 499),
  (130, 58, 5, 3, 1499),
  (131, 58, 7, 3, 1299),
  (132, 59, 7, 2, 1299),
  (133, 59, 8, 1, 11999),
  (134, 59, 1, 2, 799),
  (135, 60, 7, 3, 1299),
  (136, 61, 3, 1, 1999),
  (137, 61, 8, 2, 11999),
  (138, 61, 12, 1, 1799),
  (139, 61, 1, 1, 799),
  (140, 62, 7, 2, 1299),
  (141, 62, 5, 1, 1499),
  (142, 62, 2, 3, 3499),
  (143, 63, 11, 1, 2499),
  (144, 64, 10, 1, 199),
  (145, 65, 8, 1, 11999),
  (146, 65, 5, 1, 1499),
  (147, 66, 10, 1, 199),
  (148, 67, 2, 1, 3499),
  (149, 67, 10, 1, 199),
  (150, 68, 10, 1, 199),
  (151, 69, 9, 1, 349),
  (152, 70, 7, 1, 1299),
  (153, 71, 3, 2, 1999),
  (154, 71, 9, 2, 349),
  (155, 71, 5, 2, 1499),
  (156, 71, 11, 3, 2499),
  (157, 72, 8, 3, 11999),
  (158, 72, 4, 3, 7999),
  (159, 72, 12, 2, 1799),
  (160, 73, 8, 1, 11999),
  (161, 73, 4, 1, 7999),
  (162, 74, 9, 1, 349),
  (163, 75, 12, 2, 1799),
  (164, 75, 8, 2, 11999),
  (165, 76, 7, 1, 1299),
  (166, 76, 4, 3, 7999),
  (167, 77, 6, 1, 499),
  (168, 77, 8, 1, 11999),
  (169, 77, 5, 1, 1499),
  (170, 78, 12, 3, 1799),
  (171, 79, 12, 1, 1799),
  (172, 79, 8, 3, 11999),
  (173, 80, 5, 1, 1499),
  (174, 80, 4, 1, 7999),
  (175, 81, 1, 3, 799),
  (176, 82, 1, 3, 799),
  (177, 83, 3, 2, 1999),
  (178, 83, 1, 1, 799),
  (179, 83, 5, 1, 1499),
  (180, 84, 3, 1, 1999),
  (181, 84, 10, 1, 199),
  (182, 85, 10, 3, 199),
  (183, 85, 12, 2, 1799),
  (184, 85, 11, 2, 2499),
  (185, 85, 4, 2, 7999),
  (186, 86, 10, 1, 199),
  (187, 87, 11, 1, 2499),
  (188, 87, 2, 1, 3499),
  (189, 87, 3, 3, 1999),
  (190, 88, 5, 1, 1499),
  (191, 88, 1, 2, 799),
  (192, 88, 4, 1, 7999),
  (193, 88, 12, 1, 1799),
  (194, 89, 9, 1, 349),
  (195, 90, 1, 1, 799),
  (196, 91, 8, 1, 11999),
  (197, 92, 8, 2, 11999),
  (198, 92, 2, 1, 3499),
  (199, 92, 10, 3, 199),
  (200, 92, 1, 1, 799),
  (201, 93, 11, 1, 2499),
  (202, 94, 5, 2, 1499),
  (203, 94, 3, 1, 1999),
  (204, 94, 10, 2, 199),
  (205, 94, 7, 1, 1299),
  (206, 95, 6, 2, 499),
  (207, 95, 7, 1, 1299),
  (208, 96, 8, 1, 11999),
  (209, 97, 9, 2, 349),
  (210, 97, 1, 1, 799),
  (211, 97, 12, 1, 1799),
  (212, 97, 8, 3, 11999),
  (213, 98, 4, 1, 7999),
  (214, 99, 2, 1, 3499),
  (215, 99, 1, 1, 799),
  (216, 99, 10, 3, 199),
  (217, 99, 4, 1, 7999),
  (218, 100, 8, 1, 11999),
  (219, 101, 9, 2, 349),
  (220, 101, 5, 2, 1499),
  (221, 101, 7, 1, 1299),
  (222, 102, 10, 1, 199),
  (223, 102, 9, 1, 349),
  (224, 103, 1, 3, 799),
  (225, 103, 5, 3, 1499),
  (226, 103, 11, 2, 2499),
  (227, 104, 6, 2, 499),
  (228, 104, 12, 2, 1799),
  (229, 104, 9, 1, 349),
  (230, 104, 10, 1, 199),
  (231, 105, 4, 2, 7999),
  (232, 105, 7, 2, 1299),
  (233, 105, 1, 2, 799),
  (234, 105, 6, 1, 499),
  (235, 106, 2, 3, 3499),
  (236, 106, 8, 2, 11999),
  (237, 106, 12, 1, 1799),
  (238, 107, 8, 1, 11999),
  (239, 108, 11, 1, 2499),
  (240, 108, 9, 2, 349),
  (241, 108, 7, 3, 1299),
  (242, 109, 12, 2, 1799),
  (243, 109, 2, 1, 3499),
  (244, 110, 1, 1, 799),
  (245, 110, 12, 1, 1799),
  (246, 110, 6, 1, 499);

-- ---------------------------------------------------------------------
-- 3. REPORTING VIEW (reusable revenue per order; cancelled excluded)
-- ---------------------------------------------------------------------
CREATE VIEW vw_order_revenue AS
SELECT  o.order_id,
        o.customer_id,
        o.order_date,
        SUM(oi.quantity * oi.unit_price) AS order_revenue
FROM    orders o
JOIN    order_items oi ON oi.order_id = o.order_id
WHERE   o.status <> 'Cancelled'
GROUP BY o.order_id, o.customer_id, o.order_date;

-- ---------------------------------------------------------------------
-- 4. ANALYSIS QUERIES
-- ---------------------------------------------------------------------

-- Q1. Monthly revenue and order count (JOIN + GROUP BY + aggregates)
--     MySQL: DATE_FORMAT(order_date,'%Y-%m') | PostgreSQL: TO_CHAR(order_date,'YYYY-MM')
SELECT  strftime('%Y-%m', order_date)  AS month,
        COUNT(*)                        AS orders,
        ROUND(SUM(order_revenue), 2)    AS revenue,
        ROUND(AVG(order_revenue), 2)    AS avg_order_value
FROM    vw_order_revenue
GROUP BY month
ORDER BY month;

-- Q2. Month-over-month revenue growth (CTE + LAG window function)
WITH monthly AS (
    SELECT strftime('%Y-%m', order_date) AS month,
           SUM(order_revenue)            AS revenue
    FROM   vw_order_revenue
    GROUP  BY month
)
SELECT  month,
        ROUND(revenue, 2) AS revenue,
        ROUND(LAG(revenue) OVER (ORDER BY month), 2) AS prev_month,
        ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
              / LAG(revenue) OVER (ORDER BY month), 1) AS growth_pct
FROM    monthly
ORDER BY month;

-- Q3. Running (cumulative) revenue (window SUM with frame)
WITH monthly AS (
    SELECT strftime('%Y-%m', order_date) AS month,
           SUM(order_revenue)            AS revenue
    FROM   vw_order_revenue
    GROUP  BY month
)
SELECT  month,
        ROUND(revenue, 2) AS revenue,
        ROUND(SUM(revenue) OVER (ORDER BY month
              ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS cumulative_revenue
FROM    monthly
ORDER BY month;

-- Q4. Top 3 products in each category (RANK partitioned by category)
WITH product_sales AS (
    SELECT  p.category,
            p.product_name,
            SUM(oi.quantity)                    AS units_sold,
            SUM(oi.quantity * oi.unit_price)    AS revenue
    FROM    order_items oi
    JOIN    orders   o ON o.order_id   = oi.order_id AND o.status <> 'Cancelled'
    JOIN    products p ON p.product_id = oi.product_id
    GROUP BY p.category, p.product_name
),
ranked AS (
    SELECT *, RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk
    FROM   product_sales
)
SELECT category, rnk, product_name, units_sold, ROUND(revenue, 2) AS revenue
FROM   ranked
WHERE  rnk <= 3
ORDER BY category, rnk;

-- Q5. Top 5 customers by lifetime value (multi-table JOIN + aggregation)
SELECT  c.customer_id,
        c.full_name,
        c.city,
        COUNT(r.order_id)            AS orders,
        ROUND(SUM(r.order_revenue),2) AS lifetime_value
FROM    customers c
JOIN    vw_order_revenue r ON r.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name, c.city
ORDER BY lifetime_value DESC
LIMIT 5;

-- Q6. Customers who never placed an order (LEFT JOIN ... IS NULL anti-join)
SELECT  c.customer_id, c.full_name, c.city, c.signup_date
FROM    customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE   o.order_id IS NULL
ORDER BY c.customer_id;

-- Q7. Orders above the overall average order value (scalar subquery)
SELECT  order_id, customer_id, order_date, ROUND(order_revenue, 2) AS order_revenue
FROM    vw_order_revenue
WHERE   order_revenue > (SELECT AVG(order_revenue) FROM vw_order_revenue)
ORDER BY order_revenue DESC
LIMIT 10;

-- Q8. Repeat vs one-time buyers (CASE + nested aggregation)
WITH per_customer AS (
    SELECT customer_id, COUNT(*) AS orders, SUM(order_revenue) AS revenue
    FROM   vw_order_revenue
    GROUP  BY customer_id
)
SELECT  CASE WHEN orders = 1 THEN 'One-time' ELSE 'Repeat' END AS buyer_type,
        COUNT(*)                          AS customers,
        ROUND(SUM(revenue), 2)            AS total_revenue,
        ROUND(100.0 * SUM(revenue) / (SELECT SUM(revenue) FROM per_customer), 1) AS revenue_share_pct
FROM    per_customer
GROUP BY buyer_type;

-- Q9. Customer value tiers using NTILE (quartile segmentation)
WITH per_customer AS (
    SELECT customer_id, SUM(order_revenue) AS revenue
    FROM   vw_order_revenue
    GROUP  BY customer_id
),
tiered AS (
    SELECT customer_id, revenue,
           NTILE(4) OVER (ORDER BY revenue DESC) AS quartile
    FROM   per_customer
)
SELECT  CASE quartile WHEN 1 THEN 'Platinum' WHEN 2 THEN 'Gold'
                      WHEN 3 THEN 'Silver'   ELSE 'Bronze' END AS tier,
        COUNT(*)                     AS customers,
        ROUND(MIN(revenue), 2)       AS min_spend,
        ROUND(MAX(revenue), 2)       AS max_spend,
        ROUND(SUM(revenue), 2)       AS total_spend
FROM    tiered
GROUP BY quartile
ORDER BY quartile;

-- Q10. Revenue by state with share of total (JOIN + window over aggregate)
SELECT  c.state,
        ROUND(SUM(r.order_revenue), 2) AS revenue,
        ROUND(100.0 * SUM(r.order_revenue) / SUM(SUM(r.order_revenue)) OVER (), 1) AS share_pct
FROM    vw_order_revenue r
JOIN    customers c ON c.customer_id = r.customer_id
GROUP BY c.state
ORDER BY revenue DESC;

-- Q11. Cancellation rate by category (conditional aggregation)
SELECT  p.category,
        COUNT(DISTINCT o.order_id) AS orders,
        COUNT(DISTINCT CASE WHEN o.status = 'Cancelled' THEN o.order_id END) AS cancelled,
        ROUND(100.0 * COUNT(DISTINCT CASE WHEN o.status = 'Cancelled' THEN o.order_id END)
              / COUNT(DISTINCT o.order_id), 1) AS cancel_rate_pct
FROM    orders o
JOIN    order_items oi ON oi.order_id = o.order_id
JOIN    products p     ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY cancel_rate_pct DESC;

-- Q12. Days between a customer's consecutive orders (LAG + date arithmetic)
--      MySQL: DATEDIFF(order_date, prev_date) | PostgreSQL: order_date - prev_date
WITH ordered AS (
    SELECT customer_id, order_date,
           LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_date
    FROM   orders
    WHERE  status <> 'Cancelled'
)
SELECT  customer_id,
        COUNT(prev_date)                                           AS repeat_orders,
        ROUND(AVG(julianday(order_date) - julianday(prev_date)),1) AS avg_days_between_orders
FROM    ordered
WHERE   prev_date IS NOT NULL
GROUP BY customer_id
HAVING  COUNT(prev_date) >= 3
ORDER BY avg_days_between_orders;
