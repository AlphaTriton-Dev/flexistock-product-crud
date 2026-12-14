import React, { useEffect, useState } from "react";
import { Link, useNavigate, useParams } from "react-router-dom";
import { api } from "../api.js";
import StatusBadge from "../components/StatusBadge.jsx";
import ConfirmDialog from "../components/ConfirmDialog.jsx";

export default function ProductDetail() {
  const { id } = useParams();
  const navigate = useNavigate();
  const [product, setProduct] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [confirmOpen, setConfirmOpen] = useState(false);
  const [deleting, setDeleting] = useState(false);

  useEffect(() => {
    let ignore = false;
    async function load() {
      setLoading(true);
      setError("");
      try {
        const data = await api.getProduct(id);
        if (!ignore) setProduct(data);
      } catch (err) {
        if (!ignore) setError(err.status === 404 ? "Product not found." : (err.message || "Could not load product."));
      } finally {
        if (!ignore) setLoading(false);
      }
    }
    load();
    return () => { ignore = true; };
  }, [id]);

  async function handleDelete() {
    setDeleting(true);
    try {
      await api.deleteProduct(id);
      navigate("/products?notice=" + encodeURIComponent("Product deleted successfully."));
    } catch (err) {
      setError(err.message || "Could not delete the product.");
      setDeleting(false);
      setConfirmOpen(false);
    }
  }

  if (loading) return <div className="card"><div className="state-box" role="status">Loading product...</div></div>;

  if (error || !product) {
    return (
      <div className="card">
        <div className="state-box error" role="alert">
          <div className="state-title">{error || "Product not found."}</div>
          <p>The product may have been removed or the link may be incorrect.</p>
          <p style={{ marginTop: 12 }}><Link className="btn btn-primary" to="/products">Back to Products</Link></p>
        </div>
      </div>
    );
  }

  return (
    <div>
      <div className="page-header">
        <div>
          <h2>{product.product_name}</h2>
          <p>Product details and inventory settings.</p>
        </div>
        <div className="header-actions">
          <Link className="btn btn-secondary" to="/products">Back to List</Link>
          <Link className="btn btn-primary" to={`/products/${product.product_id}/edit`}>Edit</Link>
          <button className="btn btn-danger" onClick={() => setConfirmOpen(true)} disabled={!product.is_active}>Delete</button>
        </div>
      </div>

      {error && <div className="alert alert-error" role="alert">{error}</div>}

      <div className="card">
        <div className="detail-grid">
          <div className="detail-label">Status</div>
          <div className="detail-value"><StatusBadge isActive={product.is_active} /></div>

          <div className="detail-label">SKU</div>
          <div className="detail-value mono">{product.sku}</div>

          <div className="detail-label">Barcode</div>
          <div className="detail-value">{product.barcode || <span className="muted-text">None</span>}</div>

          <div className="detail-label">Product Name</div>
          <div className="detail-value">{product.product_name}</div>

          <div className="detail-label">Category</div>
          <div className="detail-value">{product.category_name}</div>

          <div className="detail-label">Base Unit</div>
          <div className="detail-value">{product.unit_name} ({product.unit_abbreviation})</div>

          <div className="detail-label">Tax Rate</div>
          <div className="detail-value">{product.tax_name} ({Number(product.rate_percent).toFixed(2)}%)</div>

          <div className="detail-label">Selling Price</div>
          <div className="detail-value">₱ {Number(product.selling_price).toFixed(2)}</div>

          <div className="detail-label">Reorder Level</div>
          <div className="detail-value">{product.reorder_level}</div>

          <div className="detail-label">Product ID</div>
          <div className="detail-value mono">{product.product_id}</div>
        </div>

        <div className="detail-section">
          <h3>Notes</h3>
          <p className="muted-text">This product is the major table record for the FlexiStock CRUD app. Category, unit, and tax rate are lookup tables shown by name.</p>
        </div>
      </div>

      <ConfirmDialog
        open={confirmOpen}
        title="Delete product?"
        message={`“${product.product_name}” will be removed from the active product list.`}
        confirmLabel="Delete"
        busy={deleting}
        onCancel={() => { if (!deleting) setConfirmOpen(false); }}
        onConfirm={handleDelete}
      />
    </div>
  );
}
