# Style Guide: FlexiStock POS

## Colors

| Role | Name | Hex | Usage |
|------|------|-----|-------|
| Primary | Deep Gold | `#7A5C0A` | Buttons, links, headings, active states |
| Primary Light | Amber | `#C8930A` | Hover states, icons, badges |
| Accent | Warm Yellow | `#F5C842` | Borders, highlights, tags |
| Background | Off-White | `#FAFAF7` | Page background |
| Surface | White | `#FFFFFF` | Cards, modals, table backgrounds |
| Text | Near-Black | `#1A1A18` | Body text |
| Muted | Warm Gray | `#6B6B62` | Labels, secondary text, placeholders |
| Border | Light Gray | `#E8E8E2` | Input borders, table dividers |
| Success | Forest Green | `#1E6B3A` | Success messages, in-stock badges |
| Error | Dark Red | `#B91C1C` | Error messages, low-stock warnings |
| Warning | Amber | `#B45309` | Credit due, expiry alerts |

### Contrast Check (WCAG AA — minimum 4.5:1)

| Foreground | Background | Ratio | Pass? |
|------------|------------|-------|-------|
| `#1A1A18` (Text) | `#FAFAF7` (BG) | **17.8 : 1** | ✓ AAA |
| `#7A5C0A` (Primary) | `#FFFFFF` (White) | **6.1 : 1** | ✓ AA |
| `#FFFFFF` (White) | `#7A5C0A` (Primary btn) | **6.1 : 1** | ✓ AA |
| `#FFFFFF` (White) | `#1E6B3A` (Success) | **7.4 : 1** | ✓ AAA |
| `#FFFFFF` (White) | `#B91C1C` (Error) | **5.9 : 1** | ✓ AA |

---

## Typography

| Role | Font | Weight | Size |
|------|------|--------|------|
| Heading (h1–h2) | **Inter** | 800 | 2rem / 1.6rem |
| Heading (h3–h4) | **Inter** | 700 | 1.15rem / 1rem |
| Body text | **Inter** | 400 | 1rem (16px base) |
| Labels & captions | **Inter** | 500 | 0.875rem |
| Table data | **Inter** | 400 | 0.9rem |

Google Fonts import:
```html
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
```

---

## Components

### Primary Button
```html
<button class="btn btn-primary">Save Product</button>
```
- Background: `#7A5C0A` → hover `#C8930A`
- Text: `#FFFFFF`, font-weight 600
- Padding: `10px 24px`, border-radius: `8px`
- Box-shadow on hover: `0 4px 12px rgba(122,92,10,0.3)`

### Secondary Button
```html
<a href="list.html" class="btn btn-secondary">Cancel</a>
```
- Background: `#FFFFFF`, border: `2px solid #F5C842`
- Text: `#7A5C0A`, font-weight 600
- Padding: `8px 22px`, border-radius: `8px`
- Hover background: `#FEF9E7`

### Danger Button
```html
<button class="btn btn-danger">Delete</button>
```
- Background: `#B91C1C`, text: `#FFFFFF`
- Hover: `#991B1B`

### Text Input
```html
<input type="text" class="form-input" name="product_name" required>
```
- Border: `1px solid #E8E8E2`, border-radius: `6px`
- Padding: `10px 14px`, font-size: `0.95rem`
- Focus: border `#C8930A`, outline none, box-shadow `0 0 0 3px rgba(200,147,10,0.2)`

### Select / Dropdown
```html
<select class="form-input" name="category_id" required>
  <option value="">Choose one</option>
  <option value="1">Beverages</option>
</select>
```
- Same styling as text input, with a custom dropdown arrow via `appearance: none`

### Error Message (inline)
```html
<p class="form-error">Please enter a product name.</p>
```
- Color: `#B91C1C`, font-size: `0.82rem`, margin-top: `4px`
- Preceded by a `✕` icon: `content: "✕ "`

### Badge: Stock Status
```html
<span class="badge badge-ok">In Stock</span>
<span class="badge badge-low">Low Stock</span>
<span class="badge badge-out">Out of Stock</span>
```
- Shared: `border-radius: 100px; padding: 3px 10px; font-size: 0.75rem; font-weight: 600`
- `badge-ok`:  bg `#DCFCE7`, text `#1E6B3A`
- `badge-low`: bg `#FEF9C3`, text `#B45309`
- `badge-out`: bg `#FEE2E2`, text `#B91C1C`

---

## CSS Custom Properties

```css
:root {
  /* Colors */
  --color-primary:    #7A5C0A;   /* buttons, links, headings */
  --color-primary-lt: #C8930A;   /* hover, icons */
  --color-accent:     #F5C842;   /* borders, highlights */
  --color-bg:         #FAFAF7;   /* page background */
  --color-surface:    #FFFFFF;   /* cards, modals */
  --color-text:       #1A1A18;   /* body text — contrast on bg: 17.8:1 ✓ */
  --color-muted:      #6B6B62;   /* secondary text */
  --color-border:     #E8E8E2;   /* inputs, tables */
  --color-success:    #1E6B3A;   /* success states */
  --color-error:      #B91C1C;   /* error states */
  --color-warning:    #B45309;   /* warnings */

  /* Typography */
  --font-body:    "Inter", Arial, sans-serif;
  --font-heading: "Inter", Arial, sans-serif;
  --font-size-base: 16px;

  /* Spacing & Shape */
  --radius-sm:  4px;
  --radius:     8px;
  --radius-lg: 12px;

  /* Shadows */
  --shadow-sm:  0 1px 3px rgba(0,0,0,0.08);
  --shadow-md:  0 4px 12px rgba(0,0,0,0.10);
}
```
