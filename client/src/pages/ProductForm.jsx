import React, { useEffect, useState } from "react";
import { Link, useNavigate, useParams } from "react-router-dom";
import { api } from "../api.js";

const empty = {
  sku: "",
  barcode: "",
  product_name: "",
  category_id: "",
  base_unit_id: "",
  tax_rate_id: "",
  selling_price: "",
  reorder_level: "0",
  is_active: true,
};

export default function ProductForm({ mode }) {
  const isEdit = mode === "edit";
  const { id } = useParams();
  const navigate = useNavigate();
  const [form, setForm] = useState(empty);
  const [categories, setCategories] = useState([]);
  const [units, setUnits] = useState([]);
  const [taxRates, setTaxRates] = useState([]);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState("");
  const [fieldErrors, setFieldErrors] = useState({});

  useEffect(() => {
    let ignore = false;
    async function load() {
      setLoading(true);
      setError("");
      try {
        const [cats, unitsRes, taxes, product] = await Promise.all([
          api.getCategories(),
          api.getUnits(),
          api.getTaxRates(),
          isEdit ? api.getProduct(id) : Promise.resolve(null),
        ]);
        if (ignore) return;
        setCategories(cats);
        setUnits(unitsRes);
        setTaxRates(taxes);
        if (product) {
          setForm({
            sku: product.sku || "",
            barcode: product.barcode || "",
            product_name: product.product_name || "",
            category_id: String(product.category_id ?? ""),
            base_unit_id: String(product.base_unit_id ?? ""),
            tax_rate_id: String(product.tax_rate_id ?? ""),
            selling_price: String(product.selling_price ?? ""),
            reorder_level: String(product.reorder_level ?? "0"),
            is_active: !!product.is_active,
          });
        }
      } catch (err) {
        if (!ignore) setError(err.message || "Could not load the form.");
      } finally {
        if (!ignore) setLoading(false);
      }
    }
    load();
    return () => { ignore = true; };
  }, [id, isEdit]);

  function setField(name, value) {
    setForm((prev) => ({ ...prev, [name]: value }));
    setFieldErrors((prev) => {
      if (!prev[name]) return prev;
      const next = { ...prev };
      delete next[name];
      return next;
    });
  }

  function validateLocal() {
    const errs = {};
    const sku = form.sku.trim();
    const name = form.product_name.trim();
    const barcode = form.barcode.trim();
    if (!sku) errs.sku = "SKU is required.";
    else if (sku.length > 50) errs.sku = "SKU must be 50 characters or less.";
    if (barcode.length > 50) errs.barcode = "Barcode must be 50 characters or less.";
    if (!name) errs.product_name = "Product name is required.";
    else if (name.length > 150) errs.product_name = "Product name must be 150 characters or less.";
    if (!form.category_id) errs.category_id = "Category is required.";
    if (!form.base_unit_id) errs.base_unit_id = "Base unit is required.";
    if (!form.tax_rate_id) errs.tax_rate_id = "Tax rate is required.";
    if (form.selling_price === "" || Number.isNaN(Number(form.selling_price)) || Number(form.selling_price) < 0) {
      errs.selling_price = "Selling price must be a number 0 or greater.";
    }
    if (!/^\d+$/.test(String(form.reorder_level)) || Number(form.reorder_level) < 0) {
      errs.reorder_level = "Reorder level must be a whole number 0 or greater.";
    }
    return errs;
  }

  async function handleSubmit(e) {
    e.preventDefault();
    setError("");
    const localErrs = validateLocal();
    if (Object.keys(localErrs).length > 0) {
      setFieldErrors(localErrs);
      setError("Please fix the highlighted fields.");
      return;
    }

    const payload = {
      sku: form.sku.trim(),
      barcode: form.barcode.trim() || null,
      product_name: form.product_name.trim(),
      category_id: Number(form.category_id),
      base_unit_id: Number(form.base_unit_id),
      tax_rate_id: Number(form.tax_rate_id),
      selling_price: Number(form.selling_price),
      reorder_level: Number(form.reorder_level),
      is_active: !!form.is_active,
    };

    setSaving(true);
    try {
      if (isEdit) {
        await api.updateProduct(id, payload);
        navigate("/products?notice=" + encodeURIComponent("Product updated successfully."));
      } else {
        await api.createProduct(payload);
        navigate("/products?notice=" + encodeURIComponent("Product added successfully."));
      }
    } catch (err) {
      setError(err.message || "Could not save the product.");
      if (err.details && typeof err.details === "object") setFieldErrors(err.details);
    } finally {
      setSaving(false);
    }
  }

  if (loading) {
    return <div className="card"><div className="state-box" role="status">Loading form...</div></div>;
  }

  return (
    <div>
      <div className="page-header">
        <div>
          <h2>{isEdit ? "Edit Product" : "Add Product"}</h2>
          <p>{isEdit ? "Update the product details and save your changes." : "Fill in the details below. Fields marked * are required."}</p>
        </div>
        <div className="header-actions">
          <Link to="/products" className="btn btn-secondary">Back to List</Link>
        </div>
      </div>

      {error && <div className="alert alert-error" role="alert">{error}</div>}

      <form className="form-card" onSubmit={handleSubmit} noValidate>
        <div className="form-section-title">Basic Information</div>
        <div className="form-row">
          <div className="form-group">
            <label htmlFor="sku">SKU <span className="required-mark">*</span></label>
            <input id="sku" name="sku" className={`form-input ${fieldErrors.sku ? "input-error" : ""}`} maxLength={50} required value={form.sku}
              onChange={(e) => setField("sku", e.target.value)} placeholder="e.g. BEV-001" />
            {fieldErrors.sku && <p className="form-error">{fieldErrors.sku}</p>}
            <span className="form-hint">Must be unique across all products.</span>
          </div>
          <div className="form-group">
            <label htmlFor="barcode">Barcode</label>
            <input id="barcode" name="barcode" className={`form-input ${fieldErrors.barcode ? "input-error" : ""}`} maxLength={50} value={form.barcode}
              onChange={(e) => setField("barcode", e.target.value)} placeholder="Optional" />
            {fieldErrors.barcode && <p className="form-error">{fieldErrors.barcode}</p>}
          </div>
        </div>

        <div className="form-group full">
          <label htmlFor="product_name">Product Name <span className="required-mark">*</span></label>
          <input id="product_name" name="product_name" className={`form-input ${fieldErrors.product_name ? "input-error" : ""}`} maxLength={150} required value={form.product_name}
            onChange={(e) => setField("product_name", e.target.value)} placeholder="e.g. Royal Tru-Orange 500ml" />
          {fieldErrors.product_name && <p className="form-error">{fieldErrors.product_name}</p>}
        </div>

        <div className="form-section-title">Classification</div>
        <div className="form-row">
          <div className="form-group">
            <label htmlFor="category_id">Category <span className="required-mark">*</span></label>
            <select id="category_id" name="category_id" className={`form-input ${fieldErrors.category_id ? "input-error" : ""}`} required value={form.category_id}
              onChange={(e) => setField("category_id", e.target.value)}>
              <option value="">Choose one</option>
              {categories.map((c) => <option key={c.category_id} value={c.category_id}>{c.category_name}</option>)}
            </select>
            {fieldErrors.category_id && <p className="form-error">{fieldErrors.category_id}</p>}
          </div>
          <div className="form-group">
            <label htmlFor="base_unit_id">Base Unit <span className="required-mark">*</span></label>
            <select id="base_unit_id" name="base_unit_id" className={`form-input ${fieldErrors.base_unit_id ? "input-error" : ""}`} required value={form.base_unit_id}
              onChange={(e) => setField("base_unit_id", e.target.value)}>
              <option value="">Choose one</option>
              {units.map((u) => <option key={u.unit_id} value={u.unit_id}>{u.unit_name} ({u.abbreviation})</option>)}
            </select>
            {fieldErrors.base_unit_id && <p className="form-error">{fieldErrors.base_unit_id}</p>}
          </div>
        </div>

        <div className="form-row">
          <div className="form-group">
            <label htmlFor="tax_rate_id">Tax Rate <span className="required-mark">*</span></label>
            <select id="tax_rate_id" name="tax_rate_id" className={`form-input ${fieldErrors.tax_rate_id ? "input-error" : ""}`} required value={form.tax_rate_id}
              onChange={(e) => setField("tax_rate_id", e.target.value)}>
              <option value="">Choose one</option>
              {taxRates.map((t) => <option key={t.tax_rate_id} value={t.tax_rate_id}>{t.tax_name} ({Number(t.rate_percent).toFixed(2)}%)</option>)}
            </select>
            {fieldErrors.tax_rate_id && <p className="form-error">{fieldErrors.tax_rate_id}</p>}
          </div>
          <div className="form-group">
            <div className="checkbox-row">
              <input id="is_active" name="is_active" type="checkbox" checked={form.is_active} onChange={(e) => setField("is_active", e.target.checked)} />
              <label htmlFor="is_active">Active (visible in product list)</label>
            </div>
            <span className="form-hint">Uncheck to hide this product from the active list.</span>
          </div>
        </div>

        <div className="form-section-title">Pricing & Stock</div>
        <div className="form-row">
          <div className="form-group">
            <label htmlFor="selling_price">Selling Price (₱) <span className="required-mark">*</span></label>
            <input id="selling_price" name="selling_price" type="number" min="0" step="0.01" required
              className={`form-input ${fieldErrors.selling_price ? "input-error" : ""}`} value={form.selling_price}
              onChange={(e) => setField("selling_price", e.target.value)} placeholder="0.00" />
            {fieldErrors.selling_price && <p className="form-error">{fieldErrors.selling_price}</p>}
          </div>
          <div className="form-group">
            <label htmlFor="reorder_level">Reorder Level <span className="required-mark">*</span></label>
            <input id="reorder_level" name="reorder_level" type="number" min="0" step="1" required
              className={`form-input ${fieldErrors.reorder_level ? "input-error" : ""}`} value={form.reorder_level}
              onChange={(e) => setField("reorder_level", e.target.value)} placeholder="e.g. 24" />
            {fieldErrors.reorder_level && <p className="form-error">{fieldErrors.reorder_level}</p>}
            <span className="form-hint">Alert threshold for low stock.</span>
          </div>
        </div>

        <div className="form-actions">
          <button type="submit" className="btn btn-primary" disabled={saving}>{saving ? "Saving..." : (isEdit ? "Save Changes" : "Save Product")}</button>
          <Link to="/products" className="btn btn-secondary">Cancel</Link>
        </div>
      </form>
    </div>
  );
}
