-- FlexiStock POS · Schema
-- BCNF-normalized · 28 tables in 6 groups

-- ─── GROUP 1: Configuration and Access ───────────────────────────────────────

CREATE TABLE store_profile (
  profile_id      INT UNSIGNED NOT NULL AUTO_INCREMENT,
  store_name      VARCHAR(100) NOT NULL,
  address         VARCHAR(255) NULL,
  contact_number  VARCHAR(30)  NULL,
  currency_code   CHAR(3)      NOT NULL DEFAULT 'PHP',
  receipt_footer  VARCHAR(255) NULL,
  CONSTRAINT pk_store_profile PRIMARY KEY (profile_id)
) ENGINE=InnoDB;

CREATE TABLE module (
  module_id    INT UNSIGNED NOT NULL AUTO_INCREMENT,
  module_code  VARCHAR(50)  NOT NULL,
  module_name  VARCHAR(100) NOT NULL,
  description  VARCHAR(255) NULL,
  is_enabled   TINYINT(1)   NOT NULL DEFAULT 1,
  CONSTRAINT pk_module  PRIMARY KEY (module_id),
  CONSTRAINT uq_module_code UNIQUE (module_code)
) ENGINE=InnoDB;

CREATE TABLE permission (
  permission_id   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  module_id       INT UNSIGNED NOT NULL,
  permission_code VARCHAR(100) NOT NULL,
  description     VARCHAR(255) NULL,
  CONSTRAINT pk_permission PRIMARY KEY (permission_id),
  CONSTRAINT uq_permission_code UNIQUE (permission_code),
  CONSTRAINT fk_perm_module FOREIGN KEY (module_id) REFERENCES module (module_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE role (
  role_id     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  role_name   VARCHAR(50)  NOT NULL,
  description VARCHAR(255) NULL,
  CONSTRAINT pk_role     PRIMARY KEY (role_id),
  CONSTRAINT uq_role_name UNIQUE (role_name)
) ENGINE=InnoDB;

CREATE TABLE role_permission (
  role_id       INT UNSIGNED NOT NULL,
  permission_id INT UNSIGNED NOT NULL,
  CONSTRAINT pk_role_permission PRIMARY KEY (role_id, permission_id),
  CONSTRAINT fk_rp_role       FOREIGN KEY (role_id)       REFERENCES role (role_id)       ON DELETE CASCADE,
  CONSTRAINT fk_rp_permission FOREIGN KEY (permission_id) REFERENCES permission (permission_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE staff (
  staff_id      INT UNSIGNED NOT NULL AUTO_INCREMENT,
  role_id       INT UNSIGNED NOT NULL,
  fullname      VARCHAR(100) NOT NULL,
  username      VARCHAR(50)  NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  contact_number VARCHAR(30) NULL,
  is_active     TINYINT(1)   NOT NULL DEFAULT 1,
  CONSTRAINT pk_staff    PRIMARY KEY (staff_id),
  CONSTRAINT uq_username UNIQUE (username),
  CONSTRAINT fk_staff_role FOREIGN KEY (role_id) REFERENCES role (role_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ─── GROUP 2: Catalog ─────────────────────────────────────────────────────────

CREATE TABLE category (
  category_id   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  category_name VARCHAR(100) NOT NULL,
  description   VARCHAR(255) NULL,
  CONSTRAINT pk_category    PRIMARY KEY (category_id),
  CONSTRAINT uq_category_name UNIQUE (category_name)
) ENGINE=InnoDB;

CREATE TABLE unit (
  unit_id      INT UNSIGNED NOT NULL AUTO_INCREMENT,
  unit_name    VARCHAR(50)  NOT NULL,
  abbreviation VARCHAR(10)  NOT NULL,
  CONSTRAINT pk_unit       PRIMARY KEY (unit_id),
  CONSTRAINT uq_unit_name  UNIQUE (unit_name),
  CONSTRAINT uq_unit_abbr  UNIQUE (abbreviation)
) ENGINE=InnoDB;

CREATE TABLE tax_rate (
  tax_rate_id  INT UNSIGNED   NOT NULL AUTO_INCREMENT,
  tax_name     VARCHAR(50)    NOT NULL,
  rate_percent DECIMAL(5,2)   NOT NULL CHECK (rate_percent >= 0),
  is_active    TINYINT(1)     NOT NULL DEFAULT 1,
  CONSTRAINT pk_tax_rate  PRIMARY KEY (tax_rate_id),
  CONSTRAINT uq_tax_name  UNIQUE (tax_name)
) ENGINE=InnoDB;

CREATE TABLE product (
  product_id    INT UNSIGNED   NOT NULL AUTO_INCREMENT,
  category_id   INT UNSIGNED   NOT NULL,
  base_unit_id  INT UNSIGNED   NOT NULL,
  tax_rate_id   INT UNSIGNED   NOT NULL,
  sku           VARCHAR(50)    NOT NULL,
  barcode       VARCHAR(50)    NULL,
  product_name  VARCHAR(150)   NOT NULL,
  selling_price DECIMAL(12,2)  NOT NULL CHECK (selling_price >= 0),
  reorder_level INT UNSIGNED   NOT NULL DEFAULT 0,
  is_active     TINYINT(1)     NOT NULL DEFAULT 1,
  CONSTRAINT pk_product  PRIMARY KEY (product_id),
  CONSTRAINT uq_sku      UNIQUE (sku),
  CONSTRAINT uq_barcode  UNIQUE (barcode),
  CONSTRAINT fk_prod_cat  FOREIGN KEY (category_id)  REFERENCES category (category_id) ON DELETE RESTRICT,
  CONSTRAINT fk_prod_unit FOREIGN KEY (base_unit_id) REFERENCES unit (unit_id)         ON DELETE RESTRICT,
  CONSTRAINT fk_prod_tax  FOREIGN KEY (tax_rate_id)  REFERENCES tax_rate (tax_rate_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE product_unit (
  product_id        INT UNSIGNED  NOT NULL,
  unit_id           INT UNSIGNED  NOT NULL,
  conversion_factor DECIMAL(12,4) NOT NULL CHECK (conversion_factor > 0),
  selling_price     DECIMAL(12,2) NOT NULL CHECK (selling_price >= 0),
  CONSTRAINT pk_product_unit PRIMARY KEY (product_id, unit_id),
  CONSTRAINT fk_pu_product FOREIGN KEY (product_id) REFERENCES product (product_id) ON DELETE CASCADE,
  CONSTRAINT fk_pu_unit    FOREIGN KEY (unit_id)    REFERENCES unit (unit_id)       ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE custom_field (
  field_id   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  field_name VARCHAR(100) NOT NULL,
  data_type  VARCHAR(20)  NOT NULL,
  CONSTRAINT pk_custom_field PRIMARY KEY (field_id),
  CONSTRAINT uq_field_name   UNIQUE (field_name)
) ENGINE=InnoDB;

CREATE TABLE product_custom_value (
  product_id  INT UNSIGNED NOT NULL,
  field_id    INT UNSIGNED NOT NULL,
  field_value TEXT         NULL,
  CONSTRAINT pk_pcv PRIMARY KEY (product_id, field_id),
  CONSTRAINT fk_pcv_product FOREIGN KEY (product_id) REFERENCES product (product_id) ON DELETE CASCADE,
  CONSTRAINT fk_pcv_field   FOREIGN KEY (field_id)   REFERENCES custom_field (field_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ─── GROUP 3: People ──────────────────────────────────────────────────────────

CREATE TABLE supplier (
  supplier_id   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  supplier_name VARCHAR(150) NOT NULL,
  address       VARCHAR(255) NULL,
  is_active     TINYINT(1)   NOT NULL DEFAULT 1,
  CONSTRAINT pk_supplier    PRIMARY KEY (supplier_id),
  CONSTRAINT uq_supplier_name UNIQUE (supplier_name)
) ENGINE=InnoDB;

CREATE TABLE supplier_contact (
  contact_id      INT UNSIGNED NOT NULL AUTO_INCREMENT,
  supplier_id     INT UNSIGNED NOT NULL,
  contact_type    VARCHAR(30)  NOT NULL,
  contact_value   VARCHAR(100) NOT NULL,
  contact_person  VARCHAR(100) NULL,
  is_primary      TINYINT(1)   NOT NULL DEFAULT 0,
  CONSTRAINT pk_supplier_contact PRIMARY KEY (contact_id),
  CONSTRAINT fk_sc_supplier FOREIGN KEY (supplier_id) REFERENCES supplier (supplier_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE customer (
  customer_id INT UNSIGNED   NOT NULL AUTO_INCREMENT,
  full_name   VARCHAR(150)   NOT NULL,
  address     VARCHAR(255)   NULL,
  credit_limit DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  is_active   TINYINT(1)     NOT NULL DEFAULT 1,
  CONSTRAINT pk_customer PRIMARY KEY (customer_id)
) ENGINE=InnoDB;

CREATE TABLE customer_contact (
  contact_id    INT UNSIGNED NOT NULL AUTO_INCREMENT,
  customer_id   INT UNSIGNED NOT NULL,
  contact_type  VARCHAR(30)  NOT NULL,
  contact_value VARCHAR(100) NOT NULL,
  is_primary    TINYINT(1)   NOT NULL DEFAULT 0,
  CONSTRAINT pk_customer_contact PRIMARY KEY (contact_id),
  CONSTRAINT fk_cc_customer FOREIGN KEY (customer_id) REFERENCES customer (customer_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ─── GROUP 4: Purchasing and Inventory ───────────────────────────────────────

CREATE TABLE purchase_order (
  po_id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  supplier_id   INT UNSIGNED NOT NULL,
  staff_id      INT UNSIGNED NOT NULL,
  po_number     VARCHAR(50)  NOT NULL,
  order_date    DATE         NOT NULL,
  expected_date DATE         NULL,
  status        VARCHAR(20)  NOT NULL DEFAULT 'PENDING'
    CHECK (status IN ('PENDING','RECEIVED','CANCELLED')),
  CONSTRAINT pk_purchase_order PRIMARY KEY (po_id),
  CONSTRAINT uq_po_number      UNIQUE (po_number),
  CONSTRAINT fk_po_supplier FOREIGN KEY (supplier_id) REFERENCES supplier (supplier_id) ON DELETE RESTRICT,
  CONSTRAINT fk_po_staff    FOREIGN KEY (staff_id)    REFERENCES staff (staff_id)       ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE purchase_order_item (
  po_id            INT UNSIGNED   NOT NULL,
  product_id       INT UNSIGNED   NOT NULL,
  quantity_ordered DECIMAL(12,3)  NOT NULL CHECK (quantity_ordered > 0),
  unit_cost        DECIMAL(12,2)  NOT NULL CHECK (unit_cost >= 0),
  CONSTRAINT pk_purchase_order_item PRIMARY KEY (po_id, product_id),
  CONSTRAINT fk_poi_po      FOREIGN KEY (po_id)      REFERENCES purchase_order (po_id) ON DELETE CASCADE,
  CONSTRAINT fk_poi_product FOREIGN KEY (product_id) REFERENCES product (product_id)  ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE stock_batch (
  batch_id          INT UNSIGNED   NOT NULL AUTO_INCREMENT,
  product_id        INT UNSIGNED   NOT NULL,
  po_id             INT UNSIGNED   NULL,
  batch_number      VARCHAR(50)    NOT NULL,
  expiry_date       DATE           NULL,
  received_date     DATE           NOT NULL,
  quantity_received DECIMAL(12,3)  NOT NULL CHECK (quantity_received > 0),
  unit_cost         DECIMAL(12,2)  NOT NULL CHECK (unit_cost >= 0),
  CONSTRAINT pk_stock_batch PRIMARY KEY (batch_id),
  CONSTRAINT uq_batch UNIQUE (product_id, batch_number),
  CONSTRAINT fk_sb_product FOREIGN KEY (product_id) REFERENCES product (product_id) ON DELETE RESTRICT,
  CONSTRAINT fk_sb_po      FOREIGN KEY (po_id)      REFERENCES purchase_order (po_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE stock_movement (
  movement_id       BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  batch_id          INT UNSIGNED    NOT NULL,
  staff_id          INT UNSIGNED    NOT NULL,
  sale_item_id      BIGINT UNSIGNED NULL,
  return_item_id    INT UNSIGNED    NULL,
  movement_type     VARCHAR(10)     NOT NULL
    CHECK (movement_type IN ('RECEIVE','SALE','VOID','RETURN_IN','ADJUSTMENT','DAMAGE')),
  quantity_change   DECIMAL(12,3)   NOT NULL,
  movement_datetime DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  remarks           VARCHAR(255)    NULL,
  CONSTRAINT pk_stock_movement PRIMARY KEY (movement_id),
  CONSTRAINT fk_sm_batch FOREIGN KEY (batch_id)  REFERENCES stock_batch (batch_id) ON DELETE RESTRICT,
  CONSTRAINT fk_sm_staff FOREIGN KEY (staff_id)  REFERENCES staff (staff_id)       ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ─── GROUP 5: Sales ───────────────────────────────────────────────────────────

CREATE TABLE discount (
  discount_id    INT UNSIGNED   NOT NULL AUTO_INCREMENT,
  discount_name  VARCHAR(100)   NOT NULL,
  discount_type  VARCHAR(10)    NOT NULL CHECK (discount_type IN ('PERCENT','FIXED')),
  discount_value DECIMAL(12,2)  NOT NULL CHECK (discount_value >= 0),
  start_date     DATE           NULL,
  end_date       DATE           NULL,
  is_active      TINYINT(1)     NOT NULL DEFAULT 1,
  CONSTRAINT pk_discount    PRIMARY KEY (discount_id),
  CONSTRAINT uq_discount_name UNIQUE (discount_name)
) ENGINE=InnoDB;

CREATE TABLE payment_method (
  method_id   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  method_name VARCHAR(50)  NOT NULL,
  is_active   TINYINT(1)   NOT NULL DEFAULT 1,
  CONSTRAINT pk_payment_method PRIMARY KEY (method_id),
  CONSTRAINT uq_method_name    UNIQUE (method_name)
) ENGINE=InnoDB;

CREATE TABLE sale (
  sale_id        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  staff_id       INT UNSIGNED NOT NULL,
  customer_id    INT UNSIGNED NULL,
  discount_id    INT UNSIGNED NULL,
  receipt_number VARCHAR(30)  NOT NULL,
  sale_datetime  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  due_date       DATE         NULL,
  status         VARCHAR(10)  NOT NULL DEFAULT 'OPEN'
    CHECK (status IN ('OPEN','PAID','CREDIT','VOID')),
  remarks        VARCHAR(255) NULL,
  CONSTRAINT pk_sale           PRIMARY KEY (sale_id),
  CONSTRAINT uq_receipt_number UNIQUE (receipt_number),
  CONSTRAINT fk_sale_staff    FOREIGN KEY (staff_id)    REFERENCES staff (staff_id)       ON DELETE RESTRICT,
  CONSTRAINT fk_sale_customer FOREIGN KEY (customer_id) REFERENCES customer (customer_id) ON DELETE RESTRICT,
  CONSTRAINT fk_sale_discount FOREIGN KEY (discount_id) REFERENCES discount (discount_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE sale_item (
  sale_item_id     BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  sale_id          INT UNSIGNED    NOT NULL,
  product_id       INT UNSIGNED    NOT NULL,
  unit_id          INT UNSIGNED    NOT NULL,
  quantity         DECIMAL(12,3)   NOT NULL CHECK (quantity > 0),
  unit_price       DECIMAL(12,2)   NOT NULL CHECK (unit_price >= 0),
  tax_rate_percent DECIMAL(5,2)    NOT NULL DEFAULT 0.00,
  CONSTRAINT pk_sale_item PRIMARY KEY (sale_item_id),
  CONSTRAINT uq_sale_item UNIQUE (sale_id, product_id, unit_id),
  CONSTRAINT fk_si_sale    FOREIGN KEY (sale_id)    REFERENCES sale (sale_id)       ON DELETE RESTRICT,
  CONSTRAINT fk_si_product FOREIGN KEY (product_id) REFERENCES product (product_id) ON DELETE RESTRICT,
  CONSTRAINT fk_si_unit    FOREIGN KEY (unit_id)    REFERENCES unit (unit_id)       ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE payment (
  payment_id       INT UNSIGNED   NOT NULL AUTO_INCREMENT,
  sale_id          INT UNSIGNED   NOT NULL,
  method_id        INT UNSIGNED   NOT NULL,
  amount           DECIMAL(12,2)  NOT NULL CHECK (amount > 0),
  paid_at          DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  reference_number VARCHAR(100)   NULL,
  CONSTRAINT pk_payment PRIMARY KEY (payment_id),
  CONSTRAINT fk_pay_sale   FOREIGN KEY (sale_id)   REFERENCES sale (sale_id)             ON DELETE RESTRICT,
  CONSTRAINT fk_pay_method FOREIGN KEY (method_id) REFERENCES payment_method (method_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ─── GROUP 6: Returns ─────────────────────────────────────────────────────────

CREATE TABLE sale_return (
  return_id       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  sale_id         INT UNSIGNED NOT NULL,
  staff_id        INT UNSIGNED NOT NULL,
  return_datetime DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  reason          VARCHAR(255) NULL,
  CONSTRAINT pk_sale_return PRIMARY KEY (return_id),
  CONSTRAINT fk_sr_sale  FOREIGN KEY (sale_id)  REFERENCES sale (sale_id)   ON DELETE RESTRICT,
  CONSTRAINT fk_sr_staff FOREIGN KEY (staff_id) REFERENCES staff (staff_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE sale_return_item (
  return_item_id    INT UNSIGNED   NOT NULL AUTO_INCREMENT,
  return_id         INT UNSIGNED   NOT NULL,
  sale_item_id      BIGINT UNSIGNED NOT NULL,
  quantity_returned DECIMAL(12,3)  NOT NULL CHECK (quantity_returned > 0),
  restock           TINYINT(1)     NOT NULL DEFAULT 1,
  CONSTRAINT pk_sale_return_item PRIMARY KEY (return_item_id),
  CONSTRAINT uq_sri UNIQUE (return_id, sale_item_id),
  CONSTRAINT fk_sri_return    FOREIGN KEY (return_id)    REFERENCES sale_return (return_id) ON DELETE RESTRICT,
  CONSTRAINT fk_sri_sale_item FOREIGN KEY (sale_item_id) REFERENCES sale_item (sale_item_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ─── SEED DATA ────────────────────────────────────────────────────────────────

INSERT INTO store_profile (store_name, address, contact_number, currency_code, receipt_footer) VALUES
('FlexiStock Demo Store', '123 Rizal St., Goa, Camarines Sur', '09171234567', 'PHP', 'Thank you for shopping!');

INSERT INTO module (module_code, module_name, description, is_enabled) VALUES
('SALES',      'Sales',               'Point-of-sale transactions',     1),
('INVENTORY',  'Inventory',           'Stock batches and movements',     1),
('PURCHASING', 'Purchasing',          'Purchase orders and suppliers',   1),
('DISCOUNTS',  'Discounts',           'Discount management',             1),
('EXPIRY',     'Expiration Tracking', 'Batch expiry dates',              1),
('BATCH',      'Batch/Lot Tracking',  'Batch numbers per stock receive', 1);

INSERT INTO role (role_name, description) VALUES
('Admin',   'Full system access'),
('Cashier', 'Sales and returns only'),
('Manager', 'Sales, inventory, and purchasing');

INSERT INTO staff (role_id, fullname, username, password_hash, contact_number) VALUES
(1, 'Lanz Enciso',    'lanz',    'hash_password123', '09171111111'),
(2, 'Juan dela Cruz', 'juandc',  'hash_cashier456',  '09172222222'),
(3, 'Maria Santos',   'msantos', 'hash_manager789',  '09173333333');

INSERT INTO category (category_name, description) VALUES
('Beverages',    'Drinks and juices'),
('Snacks',       'Chips, crackers, and biscuits'),
('Canned Goods', 'Canned and preserved food'),
('Personal Care','Hygiene and grooming products'),
('Stationery',   'School and office supplies');

INSERT INTO unit (unit_name, abbreviation) VALUES
('Piece',    'pc'),
('Pack',     'pk'),
('Box',      'bx'),
('Bottle',   'btl'),
('Kilogram', 'kg');

INSERT INTO tax_rate (tax_name, rate_percent, is_active) VALUES
('VAT 12%',    12.00, 1),
('VAT Exempt',  0.00, 1);

INSERT INTO product (category_id, base_unit_id, tax_rate_id, sku, barcode, product_name, selling_price, reorder_level, is_active) VALUES
(1, 4, 1, 'BEV-001', '4800888011054', 'Royal Tru-Orange 500ml',     22.00, 24, 1),
(1, 1, 1, 'BEV-002', '4800444020019', 'C2 Apple Green Tea 230ml',   16.00, 36, 1),
(2, 2, 1, 'SNK-001', '4800016011507', 'Lays Classic 48g',           25.00, 20, 1),
(2, 1, 1, 'SNK-002', '4800041201101', 'Rebisco Crackers 10pc',      12.00, 30, 1),
(3, 1, 1, 'CAN-001', '4800016085069', 'Century Tuna Chunks 155g',   39.75, 24, 1),
(3, 1, 1, 'CAN-002', '4800016085076', 'Argentina Corned Beef 150g', 48.00, 24, 1),
(4, 4, 2, 'CAR-001', '4800088601012', 'Head & Shoulders 170ml',     89.00, 12, 1),
(4, 1, 2, 'CAR-002', '4800088400019', 'Safeguard Bar Soap 90g',     30.50, 36, 1),
(5, 1, 2, 'STA-001', '4800041300055', 'Mongol Pencil No.2',          8.00, 50, 1),
(5, 2, 2, 'STA-002', '4800041300062', 'Pad Paper A4 (100s)',        55.00, 15, 1),
(1, 4, 1, 'BEV-003', '4801981112345', 'Coke Mismo 300ml',           20.00, 24, 1),
(2, 1, 1, 'SNK-003', '4807770270123', 'Piattos Cheese 40g',         18.00, 30, 1),
(3, 1, 1, 'CAN-003', '4800024567890', '555 Sardines 155g',          28.00, 24, 1),
(4, 1, 2, 'CAR-003', '4800888123456', 'Colgate Toothpaste 90g',     65.00, 12, 1),
(5, 1, 2, 'STA-003', '4801234567899', 'Notebook 80 Leaves',         35.00, 20, 1);

INSERT INTO supplier (supplier_name, address, is_active) VALUES
('San Miguel Foods Inc.',   'Mandaluyong City, Metro Manila', 1),
('Monde Nissin Corp.',      'San Pedro, Laguna',              1),
('Procter & Gamble Phils.', 'Makati City, Metro Manila',      1);

INSERT INTO supplier_contact (supplier_id, contact_type, contact_value, contact_person, is_primary) VALUES
(1, 'phone', '(02) 8-632-3000',       'Mark Reyes',  1),
(1, 'email', 'orders@smfoods.com.ph', 'Mark Reyes',  0),
(2, 'phone', '(049) 523-9000',        'Ana Lim',     1),
(3, 'phone', '(02) 8-812-9000',       'Jose Garcia', 1);

INSERT INTO customer (full_name, address, credit_limit, is_active) VALUES
('Walk-in Customer',  NULL,                     0.00,    1),
('Pedro Reyes',       '45 Magsaysay St., Goa',  500.00,  1),
('Lorna Villanueva',  '12 Luna Ave., Goa',      1000.00, 1);

INSERT INTO customer_contact (customer_id, contact_type, contact_value, is_primary) VALUES
(2, 'phone', '09181234567', 1),
(3, 'phone', '09189876543', 1);

INSERT INTO payment_method (method_name, is_active) VALUES
('Cash',  1),
('GCash', 1),
('Maya',  1);

INSERT INTO discount (discount_name, discount_type, discount_value, start_date, end_date, is_active) VALUES
('Senior Citizen 20%', 'PERCENT', 20.00, '2026-01-01', '2026-12-31', 1),
('Loyalty Peso-Off',   'FIXED',   50.00, '2026-11-01', '2026-11-30', 1);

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
(5,  'BT-2025-EXP', '2026-01-31', '2025-07-01', 24,  27.00);

INSERT INTO sale (staff_id, customer_id, receipt_number, sale_datetime, status) VALUES
(2, 1, 'RCP-001', '2026-11-10 09:15:00', 'PAID'),
(2, 1, 'RCP-002', '2026-11-10 10:30:00', 'PAID'),
(2, 2, 'RCP-003', '2026-11-11 08:45:00', 'PAID'),
(3, 2, 'RCP-004', '2026-11-12 11:00:00', 'CREDIT'),
(2, 1, 'RCP-005', '2026-11-13 13:20:00', 'VOID'),
(2, 1, 'RCP-006', '2026-11-13 14:00:00', 'PAID'),
(2, 3, 'RCP-007', '2026-11-14 09:00:00', 'PAID'),
(3, 1, 'RCP-008', '2026-11-15 10:30:00', 'PAID'),
(2, 1, 'RCP-009', '2026-11-16 15:00:00', 'PAID'),
(2, 2, 'RCP-010', '2026-11-17 11:00:00', 'PAID'),
(3, 3, 'RCP-011', '2026-11-18 09:45:00', 'PAID'),
(2, 1, 'RCP-012', '2026-11-19 16:30:00', 'PAID');

INSERT INTO sale_item (sale_id, product_id, unit_id, quantity, unit_price, tax_rate_percent) VALUES
(1,  1, 4, 2, 22.00, 12.00),
(1,  3, 2, 1, 25.00, 12.00),
(2,  7, 4, 1, 89.00,  0.00),
(2,  8, 1, 2, 30.50,  0.00),
(3,  5, 1, 3, 39.75, 12.00),
(3,  6, 1, 2, 48.00, 12.00),
(4, 10, 2, 2, 55.00,  0.00),
(4,  9, 1, 5,  8.00,  0.00),
(5,  2, 1, 1, 16.00, 12.00),
(6,  4, 1, 3, 12.00, 12.00),
(7,  1, 4, 4, 22.00, 12.00),
(8,  3, 2, 2, 25.00, 12.00),
(9,  6, 1, 1, 48.00, 12.00),
(10, 5, 1, 2, 39.75, 12.00),
(11, 2, 1, 6, 16.00, 12.00),
(12, 8, 1, 4, 30.50,  0.00);

INSERT INTO payment (sale_id, method_id, amount, paid_at) VALUES
(1,  1,  69.00, '2026-11-10 09:15:30'),
(2,  2, 150.00, '2026-11-10 10:31:00'),
(3,  1, 230.00, '2026-11-11 08:46:00'),
(4,  1,  70.00, '2026-11-12 11:01:00'),
(6,  1,  36.00, '2026-11-13 14:01:00'),
(7,  3,  88.00, '2026-11-14 09:01:00'),
(8,  1,  50.00, '2026-11-15 10:31:00'),
(9,  2,  48.00, '2026-11-16 15:01:00'),
(10, 1,  79.50, '2026-11-17 11:01:00'),
(11, 1,  96.00, '2026-11-18 09:46:00'),
(12, 1, 122.00, '2026-11-19 16:31:00');

INSERT INTO sale_return (sale_id, staff_id, return_datetime, reason) VALUES
(1, 2, '2026-11-10 10:00:00', 'Customer changed mind');

INSERT INTO sale_return_item (return_id, sale_item_id, quantity_returned, restock) VALUES
(1, 1, 1, 1);
