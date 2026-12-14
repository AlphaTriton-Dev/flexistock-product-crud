# CRUD Map: FlexiStock POS

## Table → Pages → Roles

| Table | C | R | U | D | Pages | Who |
|-------|---|---|---|---|-------|-----|
| `store_profile` | ✓ | ✓ | ✓ | – | `settings.php` | Admin only. Never deleted — only one row exists. |
| `module` | – | ✓ | ✓ | – | `settings.php` | Admin only. Rows are fixed features; toggled on/off, never added or deleted by users. |
| `permission` | – | ✓ | – | – | `settings.php` | Admin: read only. Permissions are seeded by developers. |
| `role` | ✓ | ✓ | ✓ | – | `roles.php` | Admin only. Deactivated instead of deleted (staff depend on roles). |
| `role_permission` | ✓ | ✓ | ✓ | ✓ | `roles.php` (checkboxes) | Admin only. Link rows are freely added/removed. |
| `staff` | ✓ | ✓ | ✓ | – | `staff-list.php`, `staff-form.php` | Admin: all. Manager: R own. Cashier: R own. Set `is_active=0` instead of DELETE. |
| `category` | ✓ | ✓ | ✓ | – | `categories.php` | Admin only. No delete — products depend on categories; mark inactive instead. |
| `unit` | ✓ | ✓ | ✓ | – | `units.php` | Admin only. No delete — products and sale_items reference units. |
| `tax_rate` | ✓ | ✓ | ✓ | – | `tax-rates.php` | Admin only. No delete — referenced by products. |
| `product` | ✓ | ✓ | ✓ | – | `product-list.php`, `product-form.php`, `product-view.php` | Admin/Manager: all. Cashier: R (lookup during sale). Set `is_active=0` instead of DELETE. |
| `product_unit` | ✓ | ✓ | ✓ | ✓ | `product-form.php` (sub-section) | Admin/Manager. Rows deleted when a unit is removed from a product. |
| `custom_field` | ✓ | ✓ | ✓ | – | `settings.php` | Admin only. No delete — values exist in product_custom_value. |
| `product_custom_value` | ✓ | ✓ | ✓ | ✓ | `product-form.php` | Admin/Manager. Values are freely added/edited per product. |
| `supplier` | ✓ | ✓ | ✓ | – | `supplier-list.php`, `supplier-form.php` | Admin/Manager. No delete — purchase orders depend on suppliers. |
| `supplier_contact` | ✓ | ✓ | ✓ | ✓ | `supplier-form.php` (sub-section) | Admin/Manager. Contact rows freely managed. |
| `customer` | ✓ | ✓ | ✓ | – | `customer-list.php`, `customer-form.php` | Admin/Manager: all. Cashier: C (quick-add), R. Set `is_active=0` instead of DELETE. |
| `customer_contact` | ✓ | ✓ | ✓ | ✓ | `customer-form.php` (sub-section) | Same as customer. |
| `purchase_order` | ✓ | ✓ | ✓ | – | `po-list.php`, `po-form.php`, `po-view.php` | Manager: all. Admin: all. Cashier: none. Never deleted — financial record. |
| `purchase_order_item` | ✓ | ✓ | ✓ | ✓ | `po-form.php` (line items) | Manager/Admin. Items editable while PO is PENDING. |
| `stock_batch` | ✓ | ✓ | – | – | `po-view.php` (receive button), `stock-batches.php` | Manager/Admin on receive. No update/delete — inventory audit trail. |
| `stock_movement` | ✓ | ✓ | – | – | Auto-inserted by triggers on sale, return, receive. `stock-movements.php` (read). | System (triggers). Users: R only. Never updated or deleted. |
| `discount` | ✓ | ✓ | ✓ | – | `discounts.php` | Admin only. No delete — referenced by historical sales. Set `is_active=0`. |
| `payment_method` | ✓ | ✓ | ✓ | – | `settings.php` | Admin only. No delete — referenced by payments. |
| `sale` | ✓ | ✓ | ✓ | – | `sales-list.php`, `sale-form.php`, `sale-view.php` | Cashier: C (new sale), R own. Manager/Admin: all. Never deleted — financial record. VOID status replaces delete. |
| `sale_item` | ✓ | ✓ | – | – | `sale-form.php` (cart) | Auto-managed during sale creation. No update/delete after sale is PAID. |
| `payment` | ✓ | ✓ | – | – | `sale-form.php` (payment step), `sale-view.php` | Cashier: C. Manager/Admin: R. Never updated or deleted. |
| `sale_return` | ✓ | ✓ | – | – | `return-form.php`, `returns-list.php` | Cashier: C (process return). Manager/Admin: R. Never deleted. |
| `sale_return_item` | ✓ | ✓ | – | – | `return-form.php` (line items) | Same as sale_return. |

---

## Form Field Lists

### Table: `product` — Add/Edit Product Form

| Column | Form control | Required? |
|--------|-------------|-----------|
| `product_id` | Hidden `<input type="hidden">` on Edit; none on Add | – |
| `category_id` | `<select>` populated from `category` table | ✓ |
| `base_unit_id` | `<select>` populated from `unit` table | ✓ |
| `tax_rate_id` | `<select>` populated from `tax_rate` table | ✓ |
| `sku` | `<input type="text" maxlength="50">` | ✓ |
| `barcode` | `<input type="text" maxlength="50">` | – |
| `product_name` | `<input type="text" maxlength="150">` | ✓ |
| `selling_price` | `<input type="number" min="0" step="0.01">` | ✓ |
| `reorder_level` | `<input type="number" min="0" step="1">` | ✓ |
| `is_active` | `<input type="checkbox">` | – |

### Table: `sale` — New Sale Form (checkout screen)

| Column | Form control | Required? |
|--------|-------------|-----------|
| `sale_id` | Hidden `<input type="hidden">` (auto after save) | – |
| `staff_id` | Hidden — filled automatically from session | – |
| `customer_id` | `<select>` populated from `customer` table (default: Walk-in) | – |
| `discount_id` | `<select>` populated from active `discount` rows | – |
| `sale_datetime` | Auto-filled by MySQL `DEFAULT CURRENT_TIMESTAMP`; not on form | – |
| `due_date` | `<input type="date">` shown only when status = CREDIT | – |
| `status` | `<select>` with options OPEN / PAID / CREDIT | ✓ |
| `remarks` | `<textarea maxlength="255">` | – |
| *(sale items)* | Repeating product rows: product `<select>`, unit `<select>`, qty `<input type="number">` | ✓ at least 1 item |

---

## Schema Changes

No schema changes were made during planning. The original BCNF-normalized 28-table design from the Database project was used as-is.
