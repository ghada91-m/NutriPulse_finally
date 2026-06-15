# Design System Document: The Editorial Vitality Framework

## 1. Overview & Creative North Star: "The Organic Curator"
This design system rejects the "clinical" feel of traditional health tracking in favor of a high-end, editorial experience. Our Creative North Star is **The Organic Curator**. 

The goal is to move beyond a standard grid of boxes. We achieve this through "breathable" layouts, intentional asymmetry, and a focus on content as art. By leveraging high-contrast typography scales and overlapping elements, we create an environment that feels motivating and premium—positioning nutrition as an aspirational lifestyle rather than a chore.

---

## 2. Colors & Surface Philosophy
The palette is rooted in botanical greens and soft, atmospheric neutrals. We treat color as a structural tool, not just an accent.

### The "No-Line" Rule
**Prohibit 1px solid borders for sectioning.** Boundaries must be defined solely through background color shifts or tonal transitions. Use `surface-container-low` sections against a `surface` background to denote change.

### Surface Hierarchy & Nesting
Treat the UI as physical layers of fine paper.
- **Base Layer:** `surface` (#f9f9f9)
- **Secondary Sectioning:** `surface-container-low` (#f2f4f4)
- **Primary Content Cards:** `surface-container-lowest` (#ffffff) for a "pop" effect.
- **Interactive Layers:** `surface-container-high` (#e6e9e9) for pressed states or subtle differentiation.

### The "Glass & Gradient" Rule
To elevate the experience, floating headers or action bars should utilize **Glassmorphism**:
- **Background:** `surface` at 70% opacity.
- **Effect:** `backdrop-filter: blur(20px)`.
- **Signature Gradient:** For primary CTAs, use a linear gradient from `primary` (#126d3a) to `primary_dim` (#006030) at a 135° angle to add "soul" and depth.

---

## 3. Typography: The Editorial Voice
We use a dual-sans pairing to balance personality with extreme legibility.

*   **Display & Headlines:** *Plus Jakarta Sans*. This typeface provides a modern, geometric friendliness. Use `display-lg` and `headline-lg` with tight letter-spacing (-2%) to create an authoritative, editorial look.
*   **Body & Labels:** *Manrope*. A highly functional sans-serif that ensures nutritional data remains readable at small scales. 

### Typographic Hierarchy
- **Primary Data Points:** Use `display-md` in `on_surface` for calorie counts or macros.
- **Section Headers:** Use `headline-sm` to introduce new categories, providing clear visual anchors.
- **Captions:** Use `label-md` in `on_surface_variant` for metadata, ensuring a soft contrast that doesn't distract from core content.

---

## 4. Elevation & Depth: Tonal Layering
We do not use shadows to create "distance"; we use them to create "atmosphere."

*   **The Layering Principle:** Achieve lift by stacking. A `surface-container-lowest` card sitting on a `surface-container-low` background creates a natural, soft lift without a single pixel of shadow.
*   **Ambient Shadows:** For elevated elements (like a FAB or floating meal card), use a shadow with a `24px` blur, `0px` offset, and `4%` opacity using a tinted color derived from `on_surface`.
*   **The "Ghost Border" Fallback:** If a border is required for accessibility, use the `outline-variant` token at **15% opacity**. Never use 100% opaque lines.

---

## 5. Components

### Cards & Lists
*   **The Rule:** No divider lines. Use `1.5rem` (xl) spacing or a subtle shift to `surface-container-low` to separate items.
*   **Styling:** Use `rounded-xl` (1.5rem) for main dashboard cards. Cards should feel like soft, tactile objects.

### Circular Progress Bars (The "Vitality Ring")
*   **Track:** `surface-container-highest`.
*   **Indicator:** `primary` (#126d3a). 
*   **Detail:** Use rounded caps on the stroke. For high-priority goals, use a gradient from `primary` to `primary_container` to indicate momentum.

### Buttons
*   **Primary:** `primary` background with `on_primary` text. Use `rounded-full` for a friendly, approachable feel.
*   **Secondary:** `secondary_container` background with `on_secondary_container` text. No border.
*   **Tertiary:** Ghost style. `on_surface` text with no background.

### Input Fields
*   **Structure:** Soft-filled containers using `surface-container-highest` rather than outlined boxes.
*   **Focus State:** A 2px "Ghost Border" using `primary` at 40% opacity.
*   **Error:** Use `error` (#a73b21) for text, but keep the container background at `error_container` with 20% opacity.

### Nutritional Chips
*   **Macro Chips:** Small, `rounded-md` (0.75rem) chips using `tertiary_container` for protein, `secondary_container` for fats, etc. These add "joy" through varied but muted tones.

---

## 6. Do’s and Don’ts

### Do:
*   **Do** use asymmetrical margins (e.g., more padding on the top than the sides) to create an editorial feel.
*   **Do** allow images of food to bleed to the edges of cards or the screen.
*   **Do** use `primary_fixed_dim` for icons to keep them "friendly" but legible against white backgrounds.

### Don’t:
*   **Don’t** use pure black (#000000). Always use `on_surface` (#2f3334) for text to maintain a premium, soft look.
*   **Don’t** use harsh 90-degree corners. Everything in nutrition is organic; our corners should be at least `0.5rem` (DEFAULT).
*   **Don’t** use "Alert Red" for warnings. Use the sophisticated `error` (#a73b21) which feels professional, not alarming.