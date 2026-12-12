# Plan: Generic Domain Palette (Fix 4b)

**Goal:** Replace domain-specific palette JavaScript (`egyptian.js`) with a
generic `domainPalette.js` that dynamically builds palette tabs, filters, and
buttons from `/api/templates` metadata — no JS changes needed for new domains.

**Branch:** `feature/generic-domain-palette`

---

## Current State

### What exists

- **`/api/templates` endpoint** (server.rs:830) — returns all templates with
  `name`, `category`, `glyph`, `svg`, `metadata` from `std_template_lib/`
- **`static/js/egyptian.js`** (~284 lines) — hardcoded Egyptian palette:
  - Fetches `/api/templates`, filters by `category.startsWith('egyptian_')`
  - Separates compositions (`egyptian_composition`) from glyphs
  - Builds hardcoded filter dropdowns: `sign_shape` (Tall/Flat/Small),
    `sign_type` (Uni/Bi/Tri/Det)
  - Renders buttons with SVG images from `t.svg`
  - Groups glyphs by sub-category (e.g., `egyptian_A_man` → "A man")
  - Caches templates in `state.egyptianTemplatesCache`
  - Has `validateQuadratPlacement()` for domain-specific validation
  - `insertEgyptianGlyph()` duplicates logic from `palette.js`
- **`static/index.html`** — hardcoded palette tabs (lines 951-961), including
  a hardcoded `<button onclick="showEgyptianPalette(this)">Egyptian</button>`
- **`static/js/main.js`** — imports and exposes Egyptian functions on `window`

### What each domain-specific palette does (the pattern)

```
1. Fetch /api/templates
2. Filter by domain prefix (e.g., category.startsWith('egyptian_'))
3. Separate compositions (multi-arg templates) from atoms (zero-arg)
4. Build composition buttons with SVG diagrams
5. Build filter dropdowns from metadata keys
6. Group atoms by sub-category
7. Render atom buttons (SVG image or unicode fallback)
8. Register templates in templateMap + astTemplates
9. Wire filtering logic
```

---

## Phase 1: Add Electronics Domain (`.kleist` only)

Create `std_template_lib/electronics.kleist` with ~20 templates using
metadata keys that differ from Egyptian:

```
@template resistor {
    pattern: "resistor()"
    typst: "#box(image(\"static/svg/electronics/resistor.svg\", width: 1.5em, height: 1em, fit: \"contain\"))"
    unicode: "⏚"
    category: "electronics_passive"
    glyph: "R"
    mode: "content"
    svg: "static/svg/electronics/resistor.svg"
    component_type: "Passive"
    package: "Through-hole"
    symbol_standard: "IEC"
}
```

Metadata keys for electronics: `component_type`, `package`, `symbol_standard`
Metadata keys for Egyptian: `sign_shape`, `sign_type`, `sound`

**No JS changes in this phase.** Just data files + SVG assets.

### Electronics component list (~20)

Passive: resistor, capacitor, inductor, diode, LED, zener diode
Active: NPN transistor, PNP transistor, N-MOSFET, P-MOSFET, op-amp
Sources: DC voltage, AC voltage, DC current, ground
Connectors: wire junction, no-connect, terminal
Composition: series, parallel (multi-arg templates, like quadrats)

### SVG assets

Source simple IEC-style symbols as SVG. Place in `static/svg/electronics/`.

---

## Phase 2: Implement `electronics.js` (hardcoded, mirrors `egyptian.js`)

Create `static/js/electronics.js` copying the structure of `egyptian.js`:
- Fetch `/api/templates`, filter `category.startsWith('electronics_')`
- Separate compositions (`electronics_composition`) from components
- Build filter dropdowns: Component Type, Package, Symbol Standard
- Group by sub-category (`electronics_passive` → "Passive")
- Render buttons with SVG images

Add tab in `index.html`:
```html
<button class="palette-tab" onclick="showElectronicsPalette(this)">Electronics</button>
```

Add `<div id="palette-electronics">` container.

Wire in `main.js`: import + `window.showElectronicsPalette = ...`

### Side-by-side comparison

At this point, `egyptian.js` and `electronics.js` will be nearly identical
except for:
1. Domain prefix string (`'egyptian_'` vs `'electronics_'`)
2. Composition button labels/SVGs
3. Filter metadata keys and their display names
4. Cache variable name
5. Validation function (Egyptian has `validateQuadratPlacement`)

---

## Phase 3: Extract `domainPalette.js` (the generalization)

### Core API

```javascript
export async function showDomainPalette(domainPrefix, paletteElementId, btn, config) {
    // config = {
    //   compositionLabels: { 'quadrat_h': { tip: '...', label: '<svg>...' }, ... },
    //   filterKeys: ['sign_shape', 'sign_type'],  // auto-discovered if omitted
    //   filterLabels: { 'sign_shape': 'Shape', 'sign_type': 'Type' },
    //   validation: (ast, path, name) => string|null,  // optional
    // }
}

export function filterDomainGlyphs(domainPrefix) { ... }

export function insertDomainGlyph(domainPrefix, name) { ... }
```

### Auto-discovery of filter dropdowns

If `config.filterKeys` is omitted, scan all templates in the domain and
collect unique metadata keys (excluding `mode`, `sound`, and other
non-filterable keys). For each key, collect distinct values across all
templates. Build a `<select>` dropdown for each key, with options populated
from the distinct values.

```javascript
function discoverFilterKeys(templates) {
    const keyCounts = {};
    const skipKeys = new Set(['mode', 'sound']);
    for (const t of templates) {
        if (!t.metadata) continue;
        for (const [key, val] of Object.entries(t.metadata)) {
            if (skipKeys.has(key)) continue;
            if (!keyCounts[key]) keyCounts[key] = new Set();
            keyCounts[key].add(val);
        }
    }
    // Only create dropdowns for keys with 2+ distinct values
    return Object.entries(keyCounts)
        .filter(([_, vals]) => vals.size >= 2)
        .map(([key, vals]) => ({ key, values: [...vals].sort() }));
}
```

### Config per domain

Each domain provides a small config object (can live in a JSON file or
inline). The config is NOT code — it's data:

```javascript
const DOMAIN_CONFIGS = {
    egyptian: {
        compositionLabels: { quadrat_h: {...}, quadrat_v: {...} },
        filterLabels: { sign_shape: 'Shape', sign_type: 'Type' },
        validation: validateQuadratPlacement,
    },
    electronics: {
        compositionLabels: { series: {...}, parallel: {...} },
        filterLabels: { component_type: 'Component', package: 'Package' },
    },
};
```

### Dynamic palette tabs

Replace hardcoded Egyptian tab button in `index.html` with a dynamic
approach: on page load, fetch `/api/templates`, discover which domain
prefixes exist, and generate tab buttons for each domain. Math palette
tabs remain hardcoded (they're built differently).

```javascript
async function initDomainPalettes() {
    const res = await fetch(`${API_BASE}/templates`);
    const templates = await res.json();
    const domains = new Set();
    for (const t of templates) {
        if (t.category) {
            const prefix = t.category.split('_')[0];
            if (prefix !== 'math') domains.add(prefix);
        }
    }
    for (const domain of domains) {
        // Create tab button + palette container
        // Wire onclick to showDomainPalette(domain, ...)
    }
}
```

---

## Phase 4: Cleanup

1. Delete `static/js/egyptian.js`
2. Delete `static/js/electronics.js` (if created in Phase 2)
3. Remove Egyptian-specific imports/exports from `main.js`
4. Remove hardcoded Egyptian tab from `index.html`
5. Remove `state.egyptianTemplatesCache` — replace with generic
   `state.domainTemplatesCache[domain]`
6. Update `main.js` to import from `domainPalette.js` and wire
   `window.showDomainPalette`, `window.filterDomainGlyphs`, etc.

---

## Files Changed

| File | Change |
|------|--------|
| `std_template_lib/electronics.kleist` | NEW — ~20 electronics templates |
| `static/svg/electronics/*.svg` | NEW — ~20 IEC component SVGs |
| `static/js/domainPalette.js` | NEW — generic domain palette module |
| `static/js/egyptian.js` | DELETE |
| `static/js/main.js` | Update imports, replace Egyptian window bindings |
| `static/js/state.js` | Replace `egyptianTemplatesCache` with `domainTemplatesCache` |
| `static/index.html` | Remove hardcoded Egyptian tab, add dynamic container |

**No Rust changes.** The server already serves everything needed via
`/api/templates`.

---

## Testing

- [ ] Math palettes still work (no regression)
- [ ] Egyptian palette loads, filters work, glyphs insert correctly
- [ ] Electronics palette loads, filters work, components insert correctly
- [ ] Adding a third domain (e.g., `chemistry.kleist`) creates a palette
      tab automatically with zero JS changes
- [ ] Composition templates (quadrat, series/parallel) insert correctly
- [ ] Inline editing works with domain templates
- [ ] No console errors

---

## Risk Assessment

**Low risk.** All infrastructure exists. The pattern is well-understood from
`egyptian.js`. The only unknown is whether auto-discovery of filter keys
produces sensible dropdowns without explicit config — but we have the
fallback of per-domain config objects.

**Estimated effort:** ~2-3 hours across all 4 phases.
