import express from "express";
import cors from "cors";
import dotenv from "dotenv";
import { query } from "./db.js";
import { parsePositiveInt, validateProduct } from "./validate.js";

dotenv.config();

const app = express();

const allowedOrigin = process.env.CLIENT_URL;
app.use(
  cors({
    origin: function (origin, callback) {
      // allow requests with no origin (curl, Postman)
      if (!origin) return callback(null, true);
      // always allow localhost dev
      if (origin.startsWith("http://localhost")) return callback(null, true);
      // allow the production client URL
      if (allowedOrigin && origin === allowedOrigin) return callback(null, true);
      // allow any Vercel preview deployment from the same project
      if (origin.match(/https:\/\/flexistock-product-crud.*\.vercel\.app$/)) return callback(null, true);
      callback(new Error("Not allowed by CORS"));
    },
  })
);
app.use(express.json());

function logError(context, err) {
  console.error(`[${context}]`, err?.message || err);
}

function badRequest(res, details) {
  return res.status(400).json({ error: { message: "Please check the form fields.", details } });
}

function notFound(res, message = "Product not found.") {
  return res.status(404).json({ error: { message } });
}

function serverError(res) {
  return res.status(500).json({ error: { message: "Something went wrong. Please try again." } });
}

const productSelect = `
  SELECT
    p.product_id,
    p.sku,
    p.barcode,
    p.product_name,
    p.category_id,
    c.category_name,
    p.base_unit_id,
    u.unit_name,
    u.abbreviation AS unit_abbreviation,
    p.tax_rate_id,
    t.tax_name,
    t.rate_percent,
    p.selling_price,
    p.reorder_level,
    p.is_active
  FROM product p
  JOIN category c ON c.category_id = p.category_id
  JOIN unit u ON u.unit_id = p.base_unit_id
  JOIN tax_rate t ON t.tax_rate_id = p.tax_rate_id
`;

app.get("/api/health", (_req, res) => {
  res.json({ ok: true });
});

// Lookup tables (read-only) for dropdowns / filters
app.get("/api/categories", async (_req, res) => {
  try {
    const result = await query(
      "SELECT category_id, category_name FROM category ORDER BY category_name ASC"
    );
    res.json(result.rows);
  } catch (err) {
    logError("GET /api/categories", err);
    serverError(res);
  }
});

app.get("/api/units", async (_req, res) => {
  try {
    const result = await query(
      "SELECT unit_id, unit_name, abbreviation FROM unit ORDER BY unit_name ASC"
    );
    res.json(result.rows);
  } catch (err) {
    logError("GET /api/units", err);
    serverError(res);
  }
});

app.get("/api/tax-rates", async (_req, res) => {
  try {
    const result = await query(
      "SELECT tax_rate_id, tax_name, rate_percent FROM tax_rate ORDER BY tax_name ASC"
    );
    res.json(result.rows);
  } catch (err) {
    logError("GET /api/tax-rates", err);
    serverError(res);
  }
});

// Products CRUD
app.get("/api/products", async (req, res) => {
  try {
    const q = typeof req.query.q === "string" ? req.query.q.trim() : "";
    const categoryId = typeof req.query.category_id === "string" ? parsePositiveInt(req.query.category_id) : null;
    const status = typeof req.query.status === "string" ? req.query.status : "";
    const includeInactive = req.query.include_inactive === "true";

    const where = [];
    const values = [];

    if (!includeInactive && status !== "all") {
      if (status === "inactive") {
        where.push("p.is_active = false");
      } else {
        where.push("p.is_active = true");
      }
    }

    if (q) {
      values.push(`%${q}%`);
      const idx = values.length;
      where.push(`(p.product_name ILIKE $${idx} OR p.sku ILIKE $${idx} OR COALESCE(p.barcode, '') ILIKE $${idx})`);
    }

    if (categoryId) {
      values.push(categoryId);
      where.push(`p.category_id = $${values.length}`);
    }

    const sql = `
      ${productSelect}
      ${where.length ? `WHERE ${where.join(" AND ")}` : ""}
      ORDER BY p.product_id DESC
    `;

    const result = await query(sql, values);
    res.json(result.rows);
  } catch (err) {
    logError("GET /api/products", err);
    serverError(res);
  }
});

app.get("/api/products/:id", async (req, res) => {
  const id = parsePositiveInt(req.params.id);
  if (!id) return notFound(res);

  try {
    const result = await query(`${productSelect} WHERE p.product_id = $1`, [id]);
    if (result.rowCount === 0) return notFound(res);
    res.json(result.rows[0]);
  } catch (err) {
    logError("GET /api/products/:id", err);
    serverError(res);
  }
});

app.post("/api/products", async (req, res) => {
  const parsed = validateProduct(req.body || {});
  if (!parsed.ok) return badRequest(res, parsed.errors);
  const v = parsed.value;

  try {
    const result = await query(
      `INSERT INTO product
        (category_id, base_unit_id, tax_rate_id, sku, barcode, product_name, selling_price, reorder_level, is_active)
       VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9)
       RETURNING product_id`,
      [v.category_id, v.base_unit_id, v.tax_rate_id, v.sku, v.barcode, v.product_name, v.selling_price, v.reorder_level, v.is_active]
    );
    const created = await query(`${productSelect} WHERE p.product_id = $1`, [result.rows[0].product_id]);
    res.status(201).json(created.rows[0]);
  } catch (err) {
    if (err?.code === "23505") {
      const detail = String(err?.constraint || "").includes("barcode")
        ? { barcode: "Barcode already exists." }
        : { sku: "SKU already exists." };
      return badRequest(res, detail);
    }
    if (err?.code === "23503") {
      return badRequest(res, { category_id: "Selected category/unit/tax rate does not exist." });
    }
    logError("POST /api/products", err);
    serverError(res);
  }
});

app.put("/api/products/:id", async (req, res) => {
  const id = parsePositiveInt(req.params.id);
  if (!id) return notFound(res);

  const parsed = validateProduct(req.body || {});
  if (!parsed.ok) return badRequest(res, parsed.errors);
  const v = parsed.value;

  try {
    const result = await query(
      `UPDATE product
       SET category_id=$1, base_unit_id=$2, tax_rate_id=$3, sku=$4, barcode=$5,
           product_name=$6, selling_price=$7, reorder_level=$8, is_active=$9
       WHERE product_id=$10`,
      [v.category_id, v.base_unit_id, v.tax_rate_id, v.sku, v.barcode, v.product_name, v.selling_price, v.reorder_level, v.is_active, id]
    );
    if (result.rowCount === 0) return notFound(res);
    const updated = await query(`${productSelect} WHERE p.product_id = $1`, [id]);
    res.json(updated.rows[0]);
  } catch (err) {
    if (err?.code === "23505") {
      const detail = String(err?.constraint || "").includes("barcode")
        ? { barcode: "Barcode already exists." }
        : { sku: "SKU already exists." };
      return badRequest(res, detail);
    }
    if (err?.code === "23503") {
      return badRequest(res, { category_id: "Selected category/unit/tax rate does not exist." });
    }
    logError("PUT /api/products/:id", err);
    serverError(res);
  }
});

// Soft delete (sets is_active=false) so the record disappears from the list but FK refs remain safe.
app.delete("/api/products/:id", async (req, res) => {
  const id = parsePositiveInt(req.params.id);
  if (!id) return notFound(res);

  try {
    const result = await query(
      "UPDATE product SET is_active = false WHERE product_id = $1 AND is_active = true",
      [id]
    );
    if (result.rowCount === 0) {
      // Either missing or already inactive; treat missing as 404.
      const exists = await query("SELECT product_id FROM product WHERE product_id = $1", [id]);
      if (exists.rowCount === 0) return notFound(res);
    }
    return res.status(204).send();
  } catch (err) {
    logError("DELETE /api/products/:id", err);
    serverError(res);
  }
});

// 404 for unknown API routes
app.use("/api", (_req, res) => {
  res.status(404).json({ error: { message: "Not found." } });
});

const port = process.env.PORT || 4000;
// Only listen when run directly (local dev). Vercel imports the app.
if (process.env.VERCEL !== "1") {
  app.listen(port, () => {
    console.log(`FlexiStock API listening on http://localhost:${port}`);
  });
}

export default app;
