# Project Brief: FlexiStock POS

## 1. The problem

Small and medium retail businesses — hardware stores, sari-sari stores, pharmacies, and campus canteens — track sales in a notebook, stock in a spreadsheet, and write receipts by hand. This causes wrong totals, missed entries, and stock counts that drift away from actual sales. There is no single place where a sale, its receipt, and the resulting stock deduction all happen together.

## 2. Users and what they need to do

| User role | What they need to do in the app |
|-----------|--------------------------------|
| Admin     | Manage staff and roles, configure modules on/off, manage categories, units, tax rates, discounts, and payment methods, view all reports |
| Manager   | Create and receive purchase orders, manage products and suppliers, view sales and inventory reports |
| Cashier   | Process sales (add items, apply discount, collect payment), issue receipts, process returns |
| Guest (unauthenticated) | View the landing/login page only; no data access |

## 3. The database behind it

**Database name:** `flexistock_pos`  
**Tables:** 28 tables in 6 groups, normalized to BCNF

| Table | Purpose |
|-------|---------|
| `store_profile` | Stores the business name, address, currency, and receipt footer |
| `module` | Feature flags (e.g. expiry tracking, discounts) that can be toggled on/off per store |
| `permission` | Granular action codes linked to a module |
| `role` | Named staff roles (Admin, Manager, Cashier) |
| `role_permission` | Links roles to the permissions they may use |
| `staff` | Staff accounts with username, hashed password, and role |
| `category` | Product categories (Beverages, Snacks, etc.) |
| `unit` | Units of measure (pc, pack, bottle, kg) |
| `tax_rate` | VAT rates (12% VAT, VAT-exempt) |
| `product` | Master product list with SKU, barcode, price, and reorder level |
| `product_unit` | Alternate units per product with their own conversion factor and selling price |
| `custom_field` | Extra field definitions (e.g. "Color", "Expiry Class") configurable per store |
| `product_custom_value` | Stores the actual custom field values per product |
| `supplier` | Supplier company records |
| `supplier_contact` | Phone/email contacts per supplier |
| `customer` | Customer records with credit limit |
| `customer_contact` | Phone/email contacts per customer |
| `purchase_order` | PO headers: supplier, staff, PO number, dates, status |
| `purchase_order_item` | Line items per PO: product, quantity ordered, unit cost |
| `stock_batch` | Received stock batches with batch number, expiry date, and quantity |
| `stock_movement` | Audit log of every stock change (receive, sale, return, adjustment) |
| `discount` | Named discounts (percent or fixed) with active date ranges |
| `payment_method` | Accepted payment methods (Cash, GCash, Maya) |
| `sale` | Sale headers: cashier, customer, discount, receipt number, status |
| `sale_item` | Line items per sale: product, unit, quantity, unit price, tax rate |
| `payment` | Payments per sale: method, amount, timestamp |
| `sale_return` | Return headers linked to the original sale |
| `sale_return_item` | Items returned: quantity and whether to restock |

## 4. Must-have features (for the final project)

1. **Log in** as a staff member with a username and password
2. **Process a sale** — add products, apply a discount, collect payment, and auto-generate a receipt
3. **View the product list** with current stock level, search by name or SKU, and filter by category
4. **Add and edit a product** including category, unit, price, tax rate, and optional custom fields
5. **Record a stock receive** (purchase order → stock batch) so inventory is updated automatically
6. **View a sales report** — total sales per day, top-selling products, overdue credit sales
7. **Process a return** against an existing sale and optionally restock the item

## 5. Nice-to-have features (only if there's time)

1. **Expiry alert dashboard** — list all batches expiring within 30 days
2. **Barcode scanner input** on the sales screen to look up products instantly
3. **Print/export receipt** as a PDF or thermal-printer-ready format

## 6. Similar apps I looked at

| App | Idea I'll borrow |
|-----|-----------------|
| **Square POS** (squareup.com) | Clean split-screen layout on the sales page: product grid on the left, running cart on the right. I'll use a similar two-column layout for the sale form. |
| **Clover POS** (clover.com) | Dashboard with large at-a-glance metric cards (today's sales, low-stock alerts). I'll put a summary strip at the top of the dashboard page. |
