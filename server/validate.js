export function asTrimmedString(value) {
  if (value === undefined || value === null) return "";
  return String(value).trim();
}

export function isPositiveInt(value) {
  return Number.isInteger(value) && value > 0;
}

export function parsePositiveInt(value) {
  if (typeof value === "number" && Number.isInteger(value) && value > 0) return value;
  if (typeof value === "string" && /^\d+$/.test(value.trim())) {
    const n = Number(value);
    if (Number.isInteger(n) && n > 0) return n;
  }
  return null;
}

export function parseMoney(value) {
  const raw = asTrimmedString(value);
  if (!/^\d+(\.\d{1,2})?$/.test(raw)) return null;
  const n = Number(raw);
  if (!Number.isFinite(n) || n < 0) return null;
  return n;
}

export function parseNonNegativeInt(value) {
  if (typeof value === "number" && Number.isInteger(value) && value >= 0) return value;
  if (typeof value === "string" && /^\d+$/.test(value.trim())) {
    const n = Number(value);
    if (Number.isInteger(n) && n >= 0) return n;
  }
  return null;
}

export function validateProduct(body) {
  const errors = {};
  const sku = asTrimmedString(body.sku);
  const barcodeRaw = asTrimmedString(body.barcode);
  const productName = asTrimmedString(body.product_name);
  const categoryId = parsePositiveInt(body.category_id);
  const baseUnitId = parsePositiveInt(body.base_unit_id);
  const taxRateId = parsePositiveInt(body.tax_rate_id);
  const sellingPrice = parseMoney(body.selling_price);
  const reorderLevel = parseNonNegativeInt(body.reorder_level);
  const isActive = body.is_active === false || body.is_active === "false" || body.is_active === 0 || body.is_active === "0" ? false : true;

  if (!sku) errors.sku = "SKU is required.";
  else if (sku.length > 50) errors.sku = "SKU must be 50 characters or less.";

  if (barcodeRaw.length > 50) errors.barcode = "Barcode must be 50 characters or less.";

  if (!productName) errors.product_name = "Product name is required.";
  else if (productName.length > 150) errors.product_name = "Product name must be 150 characters or less.";

  if (!categoryId) errors.category_id = "Category is required.";
  if (!baseUnitId) errors.base_unit_id = "Base unit is required.";
  if (!taxRateId) errors.tax_rate_id = "Tax rate is required.";

  if (sellingPrice === null) errors.selling_price = "Selling price must be a number 0 or greater.";
  if (reorderLevel === null) errors.reorder_level = "Reorder level must be a whole number 0 or greater.";

  return {
    ok: Object.keys(errors).length === 0,
    errors,
    value: {
      sku,
      barcode: barcodeRaw || null,
      product_name: productName,
      category_id: categoryId,
      base_unit_id: baseUnitId,
      tax_rate_id: taxRateId,
      selling_price: sellingPrice,
      reorder_level: reorderLevel,
      is_active: isActive,
    },
  };
}
