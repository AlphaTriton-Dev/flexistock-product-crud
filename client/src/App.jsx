import React from "react";
import { Routes, Route, Navigate, Link, useLocation } from "react-router-dom";
import ProductList from "./pages/ProductList.jsx";
import ProductForm from "./pages/ProductForm.jsx";
import ProductDetail from "./pages/ProductDetail.jsx";

function Layout({ children }) {
  const location = useLocation();
  const isProducts = location.pathname.startsWith("/products");
  return (
    <div className="wrapper">
      <aside className="sidebar">
        <div className="sidebar-logo">
          <div className="logo-mark">FS</div>
          <span>FlexiStock</span>
        </div>
        <nav aria-label="Main navigation">
          <span className="nav-link muted" aria-disabled="true">Dashboard</span>
          <Link to="/products" className={isProducts ? "nav-link active" : "nav-link"}>Products</Link>
          <span className="nav-link muted" aria-disabled="true">Sales</span>
          <span className="nav-link muted" aria-disabled="true">Settings</span>
        </nav>
        <div className="sidebar-footer">
          <div>FlexiStock POS v1.0</div>
          <a className="landing-link" href="/landing.html">Landing page</a>
        </div>
      </aside>
      <div className="main">
        <header className="topbar">
          <div className="topbar-title">FlexiStock POS</div>
          <div className="user-pill">
            <div className="user-avatar" aria-hidden="true">FS</div>
            <span>Admin</span>
          </div>
        </header>
        <main className="content">{children}</main>
      </div>
    </div>
  );
}

export default function App() {
  return (
    <Layout>
      <Routes>
        <Route path="/" element={<Navigate to="/landing.html" replace />} />
        <Route path="/products" element={<ProductList />} />
        <Route path="/products/new" element={<ProductForm mode="create" />} />
        <Route path="/products/:id" element={<ProductDetail />} />
        <Route path="/products/:id/edit" element={<ProductForm mode="edit" />} />
        <Route path="*" element={<div className="card"><h2>Page not found</h2><p className="muted-text">The page you requested does not exist.</p><Link className="btn btn-primary" to="/products">Go to Products</Link></div>} />
      </Routes>
    </Layout>
  );
}
