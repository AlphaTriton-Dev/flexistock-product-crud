# FlexiStock POS - Final Project (WS1)

A full-stack CRUD web app built for the WS1 Final Project, based on our existing **FlexiStock POS** Database project.

This submission implements full CRUD for the **`product`** table (major table) with lookup tables (`category`, `unit`, `tax_rate`) used for dropdowns and readable names.

> Why `product` and not a full POS screen? The final project requires one major table with complete CRUD (list/search/view/add/edit/delete). `product` is the main catalog table of FlexiStock and is the right graded scope. The landing page is included as an extra.

## Live URLs

- **Web app (Vercel):** https://flexistock-product-crud-2iw3.vercel.app
- **API (Vercel):** https://flexistock-product-crud.vercel.app

## Team

| Member            | Role                                                               |
| Lanz P. Enciso    | Backend (Express API, database schema, Supabase setup, deployment) |
| John Ian B. Dolor | Frontend (React components, UI/UX, styling, testing)               |

Same group as the Database project.

## What the App Does

- **List products** (newest first) with category/unit/tax names (JOINed, no raw IDs)
- **Search** by product name, SKU, or barcode
- **Filter** by category and status
- **View** a product detail page
- **Add** a product
- **Edit** a product (pre-filled form)
- **Delete** a product with confirmation (soft delete: sets `is_active = false`, so it disappears from the active list safely)

## Tech Stack

- **Frontend:** React + Vite + React Router
- **Backend:** Node.js + Express (REST API)
- **Database:** PostgreSQL on Supabase (`pg` library)
- **Deployment:** Vercel (separate client and server projects)

## Major Table: `product`

| Column | Type | Notes |
|---|---|---|
| `product_id` | SERIAL (PK) | Auto-increment primary key |
| `category_id` | INTEGER (FK) | References `category(category_id)` |
| `base_unit_id` | INTEGER (FK) | References `unit(unit_id)` |
| `tax_rate_id` | INTEGER (FK) | References `tax_rate(tax_rate_id)` |
| `sku` | VARCHAR(50) | Required, unique |
| `barcode` | VARCHAR(50) | Optional, unique |
| `product_name` | VARCHAR(150) | Required |
| `selling_price` | DECIMAL(12,2) | Required, `>= 0` |
| `reorder_level` | INTEGER | Required, `>= 0` |
| `is_active` | BOOLEAN | Default `true` (used for safe delete/hide) |

### Lookup tables (read-only in the app)
- `category` (`category_id`, `category_name`)
- `unit` (`unit_id`, `unit_name`, `abbreviation`)
- `tax_rate` (`tax_rate_id`, `tax_name`, `rate_percent`)

## API Routes

| Method | Route | Purpose | Success | Errors |
|---|---|---|---|---|
| GET | `/api/products` | List products (`?q=`, `?category_id=`, `?status=`) | 200 + array | 500 |
| GET | `/api/products/:id` | Get one product | 200 + object | 404, 500 |
| POST | `/api/products` | Create product | 201 + object | 400, 500 |
| PUT | `/api/products/:id` | Update product | 200 + object | 400, 404, 500 |
| DELETE | `/api/products/:id` | Soft-delete product (`is_active=false`) | 204 | 404, 500 |
| GET | `/api/categories` | Category dropdown options | 200 + array | 500 |
| GET | `/api/units` | Unit dropdown options | 200 + array | 500 |
| GET | `/api/tax-rates` | Tax rate dropdown options | 200 + array | 500 |
| GET | `/api/health` | Health check | 200 | - |

## Repository Structure

```text
.
├── client/                 # React (Vite) frontend
│   ├── public/landing.html # Extra landing page
│   ├── src/
│   └── vercel.json         # SPA rewrite for deep links
├── server/                 # Express API
│   ├── index.js            # Routes + app export
│   ├── db.js               # pg pool
│   ├── validate.js         # Server-side validation
│   └── vercel.json
├── database/
│   ├── schema.sql              # Original MySQL schema (Database project)
│   ├── seed.sql                # Original MySQL seed (Database project)
│   ├── db_project.sql          # Copy of original MySQL export (required)
│   ├── supabase_schema.sql     # PostgreSQL-converted schema for Supabase
│   └── supabase_seed.sql       # PostgreSQL-friendly seed (adds products to reach 15+)
├── docs/                   # Design package (brief, CRUD map, wireframes, style guide)
├── prototype/              # Static HTML/CSS prototype
└── README.md
```

## How to Run Locally

### 1) Prerequisites
- Node.js 18+ (Node 20+ recommended)
- A Supabase PostgreSQL project (or any PostgreSQL database)

### 2) Database setup (Supabase)
1. Create a Supabase project.
2. Open **SQL Editor** and run `database/supabase_schema.sql`.
3. Import seed data (use `database/supabase_seed.sql` or import CSVs). Import lookup tables first (`category`, `unit`, `tax_rate`) then `product`.
4. If you inserted explicit IDs, reset sequences (examples are at the bottom of the SQL files).

### 3) Run the API
```bash
cd server
npm install
copy .env.example .env
# edit .env and set DATABASE_URL
npm run dev
```
API runs on `http://localhost:4000`.

### 4) Run the React app
```bash
cd client
npm install
copy .env.example .env
# VITE_API_URL should point to the API (default http://localhost:4000)
npm run dev
```
App runs on `http://localhost:5173`.

## Environment Variables

### `server/.env` (see `server/.env.example`)
- `PORT` - local API port (default `4000`)
- `DATABASE_URL` - Supabase/Postgres connection string (**use Supabase transaction pooler URI, port 6543**)
- `CLIENT_URL` - deployed client URL for CORS (e.g. `https://your-app.vercel.app`)

### `client/.env` (see `client/.env.example`)
- `VITE_API_URL` - API base URL (e.g. `https://your-api.vercel.app`) **no trailing slash**

## Deployment (Vercel + Supabase)

1. Push this repo to GitHub.
2. Deploy **server** as a Vercel project with **Root Directory = `server`**.
   - Add env var `DATABASE_URL`.
   - After deploy, confirm `https://<api>.vercel.app/api/products` returns JSON.
3. Deploy **client** as a Vercel project with **Root Directory = `client`**.
   - Add env var `VITE_API_URL` = your server URL.
4. Set `CLIENT_URL` in the server Vercel project to the client URL and redeploy server.
5. Test full CRUD on the live client URL.

`client/vercel.json` includes a rewrite so refreshing deep links (e.g. `/products/3`) works.

## Security Notes (SR1-SR7)

- **SR1:** All SQL uses parameterized queries (`pg` with `$1, $2, ...`) - no string-built SQL.
- **SR2:** Secrets are in environment variables; `.env` files are gitignored; `.env.example` files are committed.
- **SR3:** Validation runs in the browser and again on the server for every `POST`/`PUT`.
- **SR4:** React renders values normally (no `dangerouslySetInnerHTML` with user data).
- **SR5:** API returns generic error messages; details are logged on the server.
- **SR6:** `:id` is validated as a positive integer before SQL.
- **SR7:** Use a dedicated Supabase DB password (not a personal password) and never commit it.

## Changes from the Database Project

- Added `database/supabase_schema.sql`: converted MySQL schema to PostgreSQL/Supabase (SERIAL/BOOLEAN/TIMESTAMP, removed MySQL-only options).
- Added `database/supabase_seed.sql`: PostgreSQL-friendly seed and extra product rows so the major table has 15+ realistic rows.
- Added `DELETE` behavior as **soft delete** (`is_active = false`) for products to satisfy CRUD while preserving FK references from sales/purchase records.
- Kept the original MySQL files (`schema.sql`, `seed.sql`, `db_project.sql`) as the source record.

## Screenshots

**Product List (desktop)**
![Product List](docs/screenshots/01-product-list.png)

**Add/Edit Form with validation error**
![Product Form](docs/screenshots/02-product-form.png)

**Mobile view (360px)**
![Mobile View](docs/screenshots/03-mobile.png)

## Individual Reflection (each member submits separately)

Each member submits a 200-300 word reflection in Google Classroom covering:
- what you built
- the hardest bug and how you fixed it
- what you would do differently
- percent contribution for each member
