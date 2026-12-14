-- FlexiStock POS · Seed Data
-- Sample: 10 products, 3 suppliers, 3 customers, 3 staff, 12 sales
-- Includes a credit sale, a voided sale, returns, and an expired batch

-- ─── Store ────────────────────────────────────────────────────────────────────
INSERT INTO store_profile (store_name, address, contact_number, currency_code, receipt_footer) VALUES
('FlexiStock Demo Store', '123 Rizal St., Goa, Camarines Sur', '09171234567', 'PHP', 'Thank you for shopping!');

-- ─── Modules ─────────────────────────────────────────────────────────────────
INSERT INTO module (module_code, module_name, description, is_enabled) VALUES
('SALES',      'Sales',                'Point-of-sale transactions',     TRUE),
('INVENTORY',  'Inventory',            'Stock batches and movements',     TRUE),
('PURCHASING', 'Purchasing',           'Purchase orders and suppliers',   TRUE),
('DISCOUNTS',  'Discounts',            'Discount management',             TRUE),
('EXPIRY',     'Expiration Tracking',  'Batch expiry dates',              TRUE),
('BATCH',      'Batch/Lot Tracking',   'Batch numbers per stock receive', TRUE);

-- ─── Roles ───────────────────────────────────────────────────────────────────
INSERT INTO role (role_name, description) VALUES
('Admin',    'Full system access'),
('Cashier',  'Sales and returns only'),
('Manager',  'Sales, inventory, and purchasing')
ON CONFLICT (role_name) DO NOTHING;

-- ─── Staff ───────────────────────────────────────────────────────────────────
INSERT INTO staff (role_id, fullname, username, password_hash, contact_number) VALUES
(1, 'Lanz Enciso',    'lanz',    'hash_password123', '09171111111'),
(2, 'Juan dela Cruz', 'juandc',  'hash_cashier456', '09172222222'),
(3, 'Maria Santos',   'msantos', 'hash_manager789', '09173333333');

-- ─── Categories ──────────────────────────────────────────────────────────────
INSERT INTO category (category_name, description) VALUES
('Beverages',    'Drinks and juices'),
('Snacks',       'Chips, crackers, and biscuits'),
('Canned Goods', 'Canned and preserved food'),
('Personal Care','Hygiene and grooming products'),
('Stationery',   'School and office supplies');

-- ─── Units ───────────────────────────────────────────────────────────────────
INSERT INTO unit (unit_name, abbreviation) VALUES
('Piece',   'pc'),
('Pack',    'pk'),
('Box',     'bx'),
('Bottle',  'btl'),
('Kilogram','kg');

-- ─── Tax Rates ────────────────────────────────────────────────────────────────
INSERT INTO tax_rate (tax_name, rate_percent, is_active) VALUES
('VAT 12%',  12.00, TRUE),
('VAT Exempt', 0.00, TRUE);

-- ─── Products ────────────────────────────────────────────────────────────────
INSERT INTO product (category_id, base_unit_id, tax_rate_id, sku, barcode, product_name, selling_price, reorder_level) VALUES
(1, 4, 1, 'BEV-001', '4800888011054', 'Royal Tru-Orange 500ml',    22.00, 24),
(1, 1, 1, 'BEV-002', '4800444020019', 'C2 Apple Green Tea 230ml',  16.00, 36),
(2, 2, 1, 'SNK-001', '4800016011507', 'Lays Classic 48g',          25.00, 20),
(2, 1, 1, 'SNK-002', '4800041201101', 'Rebisco Crackers 10pc',     12.00, 30),
(3, 1, 1, 'CAN-001', '4800016085069', 'Century Tuna Chunks 155g',  39.75, 24),
(3, 1, 1, 'CAN-002', '4800016085076', 'Argentina Corned Beef 150g',48.00, 24),
(4, 4, 2, 'CAR-001', '4800088601012', 'Head & Shoulders 170ml',    89.00, 12),
(4, 1, 2, 'CAR-002', '4800088400019', 'Safeguard Bar Soap 90g',    30.50, 36),
(5, 1, 2, 'STA-001', '4800041300055', 'Mongol Pencil No.2',         8.00, 50),
(5, 2, 2, 'STA-002', '4800041300062', 'Pad Paper A4 (100s)',        55.00, 15),
(1, 4, 1, 'BEV-003', '4801981112345', 'Coke Mismo 300ml',          20.00, 24),
(2, 1, 1, 'SNK-003', '4807770270123', 'Piattos Cheese 40g',        18.00, 30),
(3, 1, 1, 'CAN-003', '4800024567890', '555 Sardines 155g',         28.00, 24),
(4, 1, 2, 'CAR-003', '4800888123456', 'Colgate Toothpaste 90g',    65.00, 12),
(5, 1, 2, 'STA-003', '4801234567899', 'Notebook 80 Leaves',        35.00, 20);

-- ─── Suppliers ────────────────────────────────────────────────────────────────
INSERT INTO supplier (supplier_name, address) VALUES
('San Miguel Foods Inc.',  'Mandaluyong City, Metro Manila'),
('Monde Nissin Corp.',     'San Pedro, Laguna'),
('Procter & Gamble Phils.','Makati City, Metro Manila');

INSERT INTO supplier_contact (supplier_id, contact_type, contact_value, contact_person, is_primary) VALUES
(1, 'phone', '(02) 8-632-3000', 'Mark Reyes',    TRUE),
(1, 'email', 'orders@smfoods.com.ph', 'Mark Reyes', FALSE),
(2, 'phone', '(049) 523-9000', 'Ana Lim',       TRUE),
(3, 'phone', '(02) 8-812-9000', 'Jose Garcia',   TRUE);

-- ─── Customers ───────────────────────────────────────────────────────────────
INSERT INTO customer (full_name, address, credit_limit) VALUES
('Walk-in Customer',     NULL,                     0.00),
('Pedro Reyes',          '45 Magsaysay St., Goa', 500.00),
('Lorna Villanueva',     '12 Luna Ave., Goa',     1000.00);

INSERT INTO customer_contact (customer_id, contact_type, contact_value, is_primary) VALUES
(2, 'phone', '09181234567', TRUE),
(3, 'phone', '09189876543', TRUE);

-- ─── Payment Methods ─────────────────────────────────────────────────────────
INSERT INTO payment_method (method_name) VALUES
('Cash'),
('GCash'),
('Maya');

-- ─── Discounts ───────────────────────────────────────────────────────────────
INSERT INTO discount (discount_name, discount_type, discount_value, start_date, end_date, is_active) VALUES
('Senior Citizen 20%', 'PERCENT', 20.00, '2026-01-01', '2026-12-31', TRUE),
('Loyalty Peso-Off',   'FIXED',   50.00, '2026-11-01', '2026-11-30', TRUE);

-- ─── Stock Batches ────────────────────────────────────────────────────────────
INSERT INTO stock_batch (product_id, batch_number, expiry_date, received_date, quantity_received, unit_cost) VALUES
(1,  'BT-2026-001', '2027-03-01', '2026-10-01', 48,  15.00),
(2,  'BT-2026-002', '2027-01-15', '2026-10-01', 72,  10.50),
(3,  'BT-2026-003', '2027-06-30', '2026-10-05', 40,  18.00),
(4,  'BT-2026-004', '2027-08-01', '2026-10-05', 60,   8.00),
(5,  'BT-2026-005', '2027-09-20', '2026-10-10', 48,  28.00),
(6,  'BT-2026-006', '2027-10-05', '2026-10-10', 48,  35.00),
(7,  'BT-2026-007', '2028-01-01', '2026-10-15', 24,  65.00),
(8,  'BT-2026-008', '2028-02-01', '2026-10-15', 72,  22.00),
(9,  'BT-2026-009', NULL,         '2026-10-20', 100,  5.50),
(10, 'BT-2026-010', NULL,         '2026-10-20', 30,  40.00),
-- expired batch for pharmacy demo
(5,  'BT-2025-EXP', '2026-01-31', '2025-07-01', 24,  27.00);

-- ─── Sales (12 transactions) ──────────────────────────────────────────────────
-- Sale 1 – normal cash sale, walk-in
INSERT INTO sale (staff_id, customer_id, receipt_number, sale_datetime, status) VALUES
(2, 1, 'RCP-001', '2026-11-10 09:15:00', 'PAID');
INSERT INTO sale_item (sale_id, product_id, unit_id, quantity, unit_price, tax_rate_percent) VALUES
(1, 1, 4, 2, 22.00, 12.00),
(1, 3, 2, 1, 25.00, 12.00);
INSERT INTO payment (sale_id, method_id, amount, paid_at) VALUES (1, 1, 69.00, '2026-11-10 09:15:30');

-- Sale 2 – GCash
INSERT INTO sale (staff_id, customer_id, receipt_number, sale_datetime, status) VALUES
(2, 1, 'RCP-002', '2026-11-10 10:30:00', 'PAID');
INSERT INTO sale_item (sale_id, product_id, unit_id, quantity, unit_price, tax_rate_percent) VALUES
(2, 7, 4, 1, 89.00, 0.00),
(2, 8, 1, 2, 30.50, 0.00);
INSERT INTO payment (sale_id, method_id, amount, paid_at) VALUES (2, 2, 150.00, '2026-11-10 10:31:00');

-- Sale 3 – Senior Citizen discount
INSERT INTO sale (staff_id, customer_id, discount_id, receipt_number, sale_datetime, status) VALUES
(2, 2, 1, 'RCP-003', '2026-11-11 08:45:00', 'PAID');
INSERT INTO sale_item (sale_id, product_id, unit_id, quantity, unit_price, tax_rate_percent) VALUES
(3, 5, 1, 3, 39.75, 12.00),
(3, 6, 1, 2, 48.00, 12.00);
INSERT INTO payment (sale_id, method_id, amount, paid_at) VALUES (3, 1, 230.00, '2026-11-11 08:46:00');

-- Sale 4 – Credit sale (Pedro Reyes owes)
INSERT INTO sale (staff_id, customer_id, receipt_number, sale_datetime, due_date, status) VALUES
(3, 2, 'RCP-004', '2026-11-12 11:00:00', '2026-11-19', 'CREDIT');
INSERT INTO sale_item (sale_id, product_id, unit_id, quantity, unit_price, tax_rate_percent) VALUES
(4, 10, 2, 2, 55.00, 0.00),
(4, 9,  1, 5,  8.00, 0.00);
INSERT INTO payment (sale_id, method_id, amount, paid_at) VALUES (4, 1, 70.00, '2026-11-12 11:01:00');

-- Sale 5 – Void
INSERT INTO sale (staff_id, customer_id, receipt_number, sale_datetime, status, remarks) VALUES
(2, 1, 'RCP-005', '2026-11-13 13:20:00', 'VOID', 'Wrong item scanned');
INSERT INTO sale_item (sale_id, product_id, unit_id, quantity, unit_price, tax_rate_percent) VALUES
(5, 2, 1, 1, 16.00, 12.00);

-- Sales 6–12 – regular transactions
INSERT INTO sale (staff_id, customer_id, receipt_number, sale_datetime, status) VALUES
(2, 1, 'RCP-006', '2026-11-13 14:00:00', 'PAID'),
(2, 3, 'RCP-007', '2026-11-14 09:00:00', 'PAID'),
(3, 1, 'RCP-008', '2026-11-15 10:30:00', 'PAID'),
(2, 1, 'RCP-009', '2026-11-16 15:00:00', 'PAID'),
(2, 2, 'RCP-010', '2026-11-17 11:00:00', 'PAID'),
(3, 3, 'RCP-011', '2026-11-18 09:45:00', 'PAID'),
(2, 1, 'RCP-012', '2026-11-19 16:30:00', 'PAID');

INSERT INTO sale_item (sale_id, product_id, unit_id, quantity, unit_price, tax_rate_percent) VALUES
(6,  4, 1, 3, 12.00, 12.00),
(7,  1, 4, 4, 22.00, 12.00),
(8,  3, 2, 2, 25.00, 12.00),
(9,  6, 1, 1, 48.00, 12.00),
(10, 5, 1, 2, 39.75, 12.00),
(11, 2, 1, 6, 16.00, 12.00),
(12, 8, 1, 4, 30.50,  0.00);

INSERT INTO payment (sale_id, method_id, amount, paid_at) VALUES
(6,  1,  36.00, '2026-11-13 14:01:00'),
(7,  3,  88.00, '2026-11-14 09:01:00'),
(8,  1,  50.00, '2026-11-15 10:31:00'),
(9,  2,  48.00, '2026-11-16 15:01:00'),
(10, 1,  79.50, '2026-11-17 11:01:00'),
(11, 1,  96.00, '2026-11-18 09:46:00'),
(12, 1, 122.00, '2026-11-19 16:31:00');

-- ─── Return (Sale 1, 1 bottle returned) ──────────────────────────────────────
INSERT INTO sale_return (sale_id, staff_id, return_datetime, reason) VALUES
(1, 2, '2026-11-10 10:00:00', 'Customer changed mind');
INSERT INTO sale_return_item (return_id, sale_item_id, quantity_returned, restock) VALUES
(1, 1, 1, TRUE);


-- After importing, reset sequences (important when IDs were inserted implicitly by SERIAL):
SELECT setval(pg_get_serial_sequence('store_profile','profile_id'), COALESCE((SELECT MAX(profile_id) FROM store_profile),1));
SELECT setval(pg_get_serial_sequence('module','module_id'), COALESCE((SELECT MAX(module_id) FROM module),1));
SELECT setval(pg_get_serial_sequence('role','role_id'), COALESCE((SELECT MAX(role_id) FROM role),1));
SELECT setval(pg_get_serial_sequence('staff','staff_id'), COALESCE((SELECT MAX(staff_id) FROM staff),1));
SELECT setval(pg_get_serial_sequence('category','category_id'), COALESCE((SELECT MAX(category_id) FROM category),1));
SELECT setval(pg_get_serial_sequence('unit','unit_id'), COALESCE((SELECT MAX(unit_id) FROM unit),1));
SELECT setval(pg_get_serial_sequence('tax_rate','tax_rate_id'), COALESCE((SELECT MAX(tax_rate_id) FROM tax_rate),1));
SELECT setval(pg_get_serial_sequence('product','product_id'), COALESCE((SELECT MAX(product_id) FROM product),1));
SELECT setval(pg_get_serial_sequence('supplier','supplier_id'), COALESCE((SELECT MAX(supplier_id) FROM supplier),1));
SELECT setval(pg_get_serial_sequence('supplier_contact','contact_id'), COALESCE((SELECT MAX(contact_id) FROM supplier_contact),1));
SELECT setval(pg_get_serial_sequence('customer','customer_id'), COALESCE((SELECT MAX(customer_id) FROM customer),1));
SELECT setval(pg_get_serial_sequence('customer_contact','contact_id'), COALESCE((SELECT MAX(contact_id) FROM customer_contact),1));
SELECT setval(pg_get_serial_sequence('discount','discount_id'), COALESCE((SELECT MAX(discount_id) FROM discount),1));
SELECT setval(pg_get_serial_sequence('payment_method','method_id'), COALESCE((SELECT MAX(method_id) FROM payment_method),1));
SELECT setval(pg_get_serial_sequence('stock_batch','batch_id'), COALESCE((SELECT MAX(batch_id) FROM stock_batch),1));
SELECT setval(pg_get_serial_sequence('sale','sale_id'), COALESCE((SELECT MAX(sale_id) FROM sale),1));
SELECT setval(pg_get_serial_sequence('sale_item','sale_item_id'), COALESCE((SELECT MAX(sale_item_id) FROM sale_item),1));
SELECT setval(pg_get_serial_sequence('payment','payment_id'), COALESCE((SELECT MAX(payment_id) FROM payment),1));
SELECT setval(pg_get_serial_sequence('sale_return','return_id'), COALESCE((SELECT MAX(return_id) FROM sale_return),1));
SELECT setval(pg_get_serial_sequence('sale_return_item','return_item_id'), COALESCE((SELECT MAX(return_item_id) FROM sale_return_item),1));
