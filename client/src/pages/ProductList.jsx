import React, { useEffect, useMemo, useState } from "react";
import { Link, useSearchParams } from "react-router-dom";
import { api } from "../api.js";
import StatusBadge from "../components/StatusBadge.jsx";
import ConfirmDialog from "../components/ConfirmDialog.jsx";

export default function ProductList() {
  const [searchParams, setSearchParams] = useSearchParams();
  const [products, setProducts] = useState([]);
  const [categories, setCategories] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [notice, setNotice] = useState(searchParams.get("notice") || "");
  const [q, setQ] = useState(searchParams.get("q") || "");
  const [categoryId, setCategoryId] = useState(searchParams.get("category_id") || "");
  const [status, setStatus] = useState(searchParams.get("status") || "active");
  const [pendingDelete, setPendingDelete] = useState(null);
  const [deleting, setDeleting] = useState(false);

  // keep URL in sync for share/refresh
  useEffect(() => {
    const next = {};
    if (q.trim()) next.q = q.trim();
    if (categoryId) next.category_id = categoryId;
    if (status && status !== "active") next.status = status;
    if (notice) next.notice = notice;
    setSearchParams(next, { replace: true });
  }, [q, categoryId, status, notice, setSearchParams]);

  useEffect(() => {
    let ignore = false;
    api.getCategories()
      .then((rows) => { if (!ignore) setCategories(rows); })
      .catch(() => { /* categories filter is non-critical */ });
    return () => { ignore = true; };
  }, []);

  async function load() {
    setLoading(true);
    setError("");
    try {
      const rows = await api.getProducts({ q: q.trim(), category_id: categoryId, status });
      setProducts(rows);
    } catch (err) {
      setError(err.message || "Could not load products.");
      setProducts([]);
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    const t = setTimeout(() => { load(); }, 250); // small debounce for typing
    return () => clearTimeout(t);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [q, categoryId, status]);

  const summary = useMemo(() => {
    const total = products.length;
    const active = products.filter((p) => p.is_active).length;
    return { total, active };
  }, [products]);

  async function handleDelete() {
    if (!pendingDelete) return;
    setDeleting(true);
    setError("");
    try {
      await api.deleteProduct(pendingDelete.product_id);
      setNotice(`"${pendingDelete.product_name}" was deleted.`);
      setPendingDelete(null);
      await load();
    } catch (err) {
      setError(err.message || "Could not delete the product.");
    } finally {
      setDeleting(false);
    }
  }

  return (
    <div>
      <div className="page-header">
        <div>
          <h2>Products</h2>
          <p>Manage your catalog. Showing {summary.total} product{summary.total === 1 ? "" : "s"} ({summary.active} active).</p>
        </div>
        <div className="header-actions">
          <Link className="btn btn-primary" to="/products/new">+ Add Product</Link>
        </div>
      </div>

      {notice && <div className="alert alert-success" role="status">{notice}</div>}
      {error && <div className="alert alert-error" role="alert">{error}</div>}

      <div className="toolbar" aria-label="Product filters">
        <div className="search-wrap">
          <span className="search-icon" aria-hidden="true">⌕</span>
          <input
            type="search"
            aria-label="Search products"
            placeholder="Search by name, SKU, or barcode..."
            value={q}
            onChange={(e) => setQ(e.target.value)}
          />
        </div>
        <select aria-label="Filter by category" value={categoryId} onChange={(e) => setCategoryId(e.target.value)}>
          <option value="">All Categories</option>
          {categories.map((c) => (
            <option key={c.category_id} value={c.category_id}>{c.category_name}</option>
          ))}
        </select>
        <select aria-label="Filter by status" value={status} onChange={(e) => setStatus(e.target.value)}>
          <option value="active">Active only</option>
          <option value="inactive">Inactive only</option>
          <option value="all">All statuses</option>
        </select>
      </div>

      <div className="table-wrap">
        {loading ? (
          <div className="state-box" role="status">Loading products...</div>
        ) : error && products.length === 0 ? (
          <div className="state-box error" role="alert">
            <div className="state-title">Could not load products</div>
            <p>Check that the API server is running and the database is connected.</p>
            <p style={{ marginTop: 12 }}><button className="btn btn-secondary" onClick={load}>Try again</button></p>
          </div>
        ) : products.length === 0 ? (
          <div className="state-box">
            <div className="state-title">No products found</div>
            <p>{q || categoryId || status !== "active" ? "Try a different search or filter." : "Add your first product to get started."}</p>
            <p style={{ marginTop: 12 }}><Link className="btn btn-primary" to="/products/new">Add Product</Link></p>
          </div>
        ) : (
          <div className="table-scroll">
            <table className="data-table">
              <thead>
                <tr>
                  <th>SKU</th>
                  <th>Product Name</th>
                  <th>Category</th>
                  <th>Unit</th>
                  <th>Price</th>
                  <th>Reorder</th>
                  <th>Status</th>
                  <th>Actions</th>
                </tr>
              </thead>
              <tbody>
                {products.map((p) => (
                  <tr key={p.product_id}>
                    <td><span className="mono">{p.sku}</span></td>
                    <td>
                      <Link className="link-name" to={`/products/${p.product_id}`}>{p.product_name}</Link>
                      <span className="td-muted">{p.barcode ? `Barcode: ${p.barcode}` : "No barcode"}</span>
                    </td>
                    <td>{p.category_name}</td>
                    <td>{p.abbreviation || p.unit_name}</td>
                    <td>₱ {Number(p.selling_price).toFixed(2)}</td>
                    <td>{p.reorder_level}</td>
                    <td><StatusBadge isActive={p.is_active} /></td>
                    <td>
                      <div className="td-actions">
                        <Link className="btn btn-secondary btn-sm" to={`/products/${p.product_id}/edit`}>Edit</Link>
                        <button className="btn btn-danger btn-sm" onClick={() => setPendingDelete(p)} disabled={!p.is_active}>
                          Delete
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      <ConfirmDialog
        open={!!pendingDelete}
        title="Delete product?"
        message={pendingDelete ? `“${pendingDelete.product_name}” will be removed from the active product list. This action can be reversed in the database by an admin.` : ""}
        confirmLabel="Delete"
        busy={deleting}
        onCancel={() => { if (!deleting) setPendingDelete(null); }}
        onConfirm={handleDelete}
      />
    </div>
  );
}
