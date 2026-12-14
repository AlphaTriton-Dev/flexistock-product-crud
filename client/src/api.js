const BASE = (import.meta.env.VITE_API_URL || "http://localhost:4000").replace(/\/$/, "");

async function request(path, options = {}) {
  const res = await fetch(`${BASE}${path}`, {
    headers: { "Content-Type": "application/json", ...(options.headers || {}) },
    ...options,
  });

  if (res.status === 204) return null;

  const data = await res.json().catch(() => null);

  if (!res.ok) {
    const message = data?.error?.message || "Request failed.";
    const details = data?.error?.details || {};
    const err = new Error(message);
    err.status = res.status;
    err.details = details;
    throw err;
  }

  return data;
}

export const api = {
  getProducts(params = {}) {
    const sp = new URLSearchParams();
    if (params.q) sp.set("q", params.q);
    if (params.category_id) sp.set("category_id", params.category_id);
    if (params.status) sp.set("status", params.status);
    const qs = sp.toString();
    return request(`/api/products${qs ? `?${qs}` : ""}`);
  },
  getProduct(id) {
    return request(`/api/products/${id}`);
  },
  createProduct(payload) {
    return request("/api/products", { method: "POST", body: JSON.stringify(payload) });
  },
  updateProduct(id, payload) {
    return request(`/api/products/${id}`, methodOrBody("PUT", payload));
  },
  deleteProduct(id) {
    return request(`/api/products/${id}`, { method: "DELETE" });
  },
  getCategories() {
    return request("/api/categories");
  },
  getUnits() {
    return request("/api/units");
  },
  getTaxRates() {
    return request("/api/tax-rates");
  },
};

function methodOrBody(method, payload) {
  return { method, body: JSON.stringify(payload) };
}
