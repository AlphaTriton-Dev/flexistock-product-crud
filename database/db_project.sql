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
