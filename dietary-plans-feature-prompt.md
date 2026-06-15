# Frontend Implementation Guide: Dietary Plans for NutriPulse

## Status

**Backend: COMPLETE.** All API endpoints are live. This document is a frontend-only implementation guide.

---

## Tech Stack & Project Layout

- **Framework:** React 19 + Vite
- **UI library:** MUI v6 — use MUI components only, no raw CSS classes
- **Router:** react-router-dom v7 (BrowserRouter)
- **HTTP:** axios, one file per domain in `src/api/`
- **Theme:** `src/theme/theme.js` — primary `#2e7d32` (green), secondary `#7b1fa2` (purple), Inter font
- **Auth:** JWT stored in `localStorage` under key `nutripulse_token`. `AuthContext` (`src/contexts/AuthContext.jsx`) exposes `isAuthenticated`, `login(token, roles)`, `logout()`, and `user` (decoded token payload).
- **API base URL:** `import.meta.env.VITE_API_URL` (e.g. `http://nutripulse.runasp.net`)
- **All authenticated requests** must include `Authorization: Bearer <token>` — look at how existing api files attach the token.

```
Frontend/src/
  api/            ← one JS file per domain
  components/     ← shared/reusable MUI components
  contexts/       ← AuthContext.jsx
  pages/          ← one JSX file per route
  theme/          ← theme.js
  utils/          ← apiError.js (extractErrorMessage helper)
  App.jsx         ← routes
  main.jsx
```

### Existing reusable components (use them — don't reinvent)

| Component | Purpose |
|-----------|---------|
| `AppNavbar` | Sticky top nav with tabs + mobile drawer. Receives no props — reads location internally |
| `ProtectedRoute` | Wraps private routes with `<Outlet />` — redirects to `/login` when unauthenticated |
| `StatCard` | Small metric card with label + value |
| `SubmitButton` | MUI Button with `loading` prop |
| `PasswordField` | TextField with show/hide toggle |
| `AuthCard` | Centered card wrapper for auth pages |
| `AuthNavButton` | Link-styled button for auth page navigation |
| `extractErrorMessage(err)` | Extracts a readable string from an Axios error |

---

## What Needs to Be Built

1. **Update `RegisterPage`** — add health profile fields to the registration form
2. **Create `src/api/dietaryPlansApi.js`** — API module for all plan endpoints
3. **Create `src/pages/MyPlanPage.jsx`** — shows the user's assigned weekly meal plan
4. **Create `src/pages/BrowsePlansPage.jsx`** — lists all plans with optional goal filter + manual select
5. **Update `AppNavbar`** — add "My Plan" nav entry
6. **Update `App.jsx`** — register the two new routes

---

## 1. Backend API Reference

All endpoints require `Authorization: Bearer <token>` unless stated otherwise.

---

### 1.1 Registration (updated)

**`POST /api/authentication/register`**

The register endpoint now accepts health profile fields. All new fields are **optional** — if omitted the account is still created but no plan will be auto-assigned until the profile is completed via `PUT /api/profile`.

**Request body:**
```json
{
  "userName": "john_doe",
  "email": "john@example.com",
  "password": "mypassword",
  "age": 25,
  "gender": "Male",
  "weightKg": 80.5,
  "heightCm": 178.0,
  "goal": "WeightLoss"
}
```

Valid values:
- `gender`: `"Male"` | `"Female"` | `null`
- `goal`: `"WeightLoss"` | `"Maintenance"` | `"WeightGain"` | `null`

**Success response `200`:**
```json
{
  "token": "<jwt>",
  "expiresAtUtc": "2027-01-01T00:00:00Z",
  "userName": "john_doe",
  "email": "john@example.com",
  "roles": ["User"]
}
```

**Error responses:**
- `400` — `{ "errors": ["Password too short", ...] }`
- `409` — `{ "message": "Email is already registered." }` or `{ "message": "Username is already taken." }`

---

### 1.2 Get My Assigned Plan

**`GET /api/dietaryplans/my-plan`**

**Success `200`:**
```json
{
  "planId": 2,
  "name": "Moderate Deficit Plan",
  "description": "A moderate calorie deficit plan...",
  "goal": "WeightLoss",
  "caloriesMin": 1600,
  "caloriesMax": 1999,
  "assignedAt": "2026-06-09T14:30:00Z",
  "weeklySchedule": [
    {
      "day": "Monday",
      "meals": [
        {
          "mealType": "Breakfast",
          "name": "Avocado Toast with Poached Eggs",
          "description": "Two poached eggs on whole-grain toast with smashed avocado and cherry tomatoes",
          "estimatedCalories": 420,
          "estimatedProteinG": 18.0,
          "estimatedCarbsG": 38.0
        },
        { "mealType": "Lunch", ... },
        { "mealType": "Dinner", ... },
        { "mealType": "Snack", ... }
      ]
    },
    { "day": "Tuesday", "meals": [...] },
    ...
    { "day": "Sunday", "meals": [...] }
  ]
}
```

Days always arrive in order: Monday → Sunday.
Meals within each day always arrive in order: Breakfast → Lunch → Dinner → Snack.

**Error `404`:**
```json
{ "message": "No plan assigned. Please complete your profile first." }
```

---

### 1.3 Browse All Plans

**`GET /api/dietaryplans`**

Optional query param: `?goal=WeightLoss` | `?goal=Maintenance` | `?goal=WeightGain`

**Success `200`:** array of:
```json
[
  {
    "id": 1,
    "name": "Low-Calorie Weight Loss",
    "description": "A structured low-calorie plan...",
    "goal": "WeightLoss",
    "caloriesMin": 1000,
    "caloriesMax": 1599
  },
  ...
]
```

Returns all 9 plans (or filtered subset). Always sorted by goal then by caloriesMin.

---

### 1.4 Get Plan Detail

**`GET /api/dietaryplans/{id}`**

Same response shape as `my-plan` (with `weeklySchedule`), but `assignedAt` will be `"0001-01-01T00:00:00"` — ignore it for plan detail views.

**Error `404`:** `{ "message": "Dietary plan not found." }`

---

### 1.5 Manually Select a Plan

**`POST /api/dietaryplans/{id}/select`**

No request body needed.

**Success `200`:**
```json
{ "message": "Plan 'Moderate Deficit Plan' has been assigned to your account." }
```

**Error `400`:** Goal mismatch — the selected plan's goal doesn't match the user's profile goal.
```json
{ "message": "This plan targets 'Maintenance' but your profile goal is 'WeightLoss'. Update your profile goal first." }
```

**Error `404`:** `{ "message": "Dietary plan not found." }`

---

## 2. Implementation Details

---

### 2.1 Update `src/api/authApi.js`

No structural changes needed — the existing `register(payload)` function already passes the payload through. Just make sure the `RegisterPage` sends the additional fields.

---

### 2.2 Create `src/api/dietaryPlansApi.js`

Follow the same pattern as `authApi.js` and `profileApi.js` — create an axios instance with the base URL and attach the Bearer token.

```js
// Functions to export:
getMyPlan()                        // GET /api/dietaryplans/my-plan
getAllPlans(goal)                   // GET /api/dietaryplans?goal=<goal>  (goal optional)
getPlanById(id)                    // GET /api/dietaryplans/{id}
selectPlan(id)                     // POST /api/dietaryplans/{id}/select
```

Look at how `profileApi.js` or `dailyLogApi.js` attach the auth token and replicate that pattern exactly.

---

### 2.3 Update `src/pages/RegisterPage.jsx`

The registration form currently collects: `userName`, `email`, `age`, `password`, `confirmPassword`.

Add these fields **after Age, before Password** in the form. All are **optional** but encouraged with a helper message:

| Field | UI element | Values |
|-------|------------|--------|
| Gender | MUI `Select` (`Male` / `Female`) | optional |
| Weight (kg) | `TextField` type `number`, min 1, max 500 | optional |
| Height (cm) | `TextField` type `number`, min 1, max 300 | optional |
| Goal | MUI `Select` (`Weight Loss` / `Maintenance` / `Weight Gain`) | optional |

**Label mapping for the API payload:**
- "Weight Loss" → `"WeightLoss"`
- "Maintenance" → `"Maintenance"`
- "Weight Gain" → `"WeightGain"`

Show a helper text under the health fields group, e.g.:
> "Providing your health details lets us auto-assign the best dietary plan for you."

When submitting, include the health fields only if they have a value — send `null` (or omit) for empty selects and empty number fields. The form is still valid without them (don't block submission).

Update `isFormValid` to only require `userName`, `email`, `age`, `password`, `confirmPassword` — the health fields remain optional.

---

### 2.4 Create `src/pages/MyPlanPage.jsx`

**Route:** `/my-plan` (protected)

**Behaviour:**
- On mount, call `getMyPlan()`.
- If `404` → show an info state: "No plan assigned yet. Complete your profile to get a personalised plan." with a button that navigates to `/profile`.
- If success → render the plan.

**Layout:**

```
┌─────────────────────────────────────────────┐
│  [Plan Name]               [Goal chip]       │
│  [Description]                               │
│  Calories: 1600–1999 kcal    Assigned: Jun 9 │
└─────────────────────────────────────────────┘

[ Monday ] [ Tuesday ] [ Wednesday ] … tabs

┌──────────────┐  ┌──────────────┐
│  Breakfast   │  │   Lunch      │
│  Name        │  │   Name       │
│  Desc        │  │   Desc       │
│  420 kcal    │  │   480 kcal   │
│  18g protein │  │   38g protein│
│  38g carbs   │  │   45g carbs  │
└──────────────┘  └──────────────┘
… (Dinner, Snack)
```

- Use MUI `Tabs` for the day selector (7 tabs, Mon–Sun). Default to today's day if it's a weekday, otherwise Monday.
- Meals within a day: display as a 2-column `Grid` of MUI `Card`s on desktop, 1-column on mobile.
- Each card: title = meal type (`Breakfast`, `Lunch`, etc.), subtitle = meal name, body = description, footer = `{calories} kcal · {protein}g protein · {carbs}g carbs`.
- Add a "Browse Other Plans" button in the header that navigates to `/plans`.
- Use a MUI `Chip` for the goal with colour: `WeightLoss` → warning, `Maintenance` → info, `WeightGain` → success.

---

### 2.5 Create `src/pages/BrowsePlansPage.jsx`

**Route:** `/plans` (protected)

**Behaviour:**
- On mount, call `getAllPlans()` to load all 9 plans.
- Also call `getMyPlan()` to know which plan is currently assigned (to highlight it).
- Filter bar at the top: three toggle buttons or `ToggleButtonGroup` — "All", "Weight Loss", "Maintenance", "Weight Gain". Filters client-side (no refetch needed).
- Each plan is a `Card`. If this plan's `id === currentPlanId`, highlight it with a green border/badge "Current Plan".
- A "View Details" button opens the plan detail — navigate to `/plans/{id}`.
- A "Select This Plan" button calls `selectPlan(id)`. On success, show a snackbar and refetch `getMyPlan()`. On `400` error, show the error message from the API (goal mismatch).

**Layout:**

```
Browse Dietary Plans
[ All ] [ Weight Loss ] [ Maintenance ] [ Weight Gain ]

┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐
│ Low-Calorie      │  │ Moderate Deficit │✓ │ Active Weight    │
│ Weight Loss      │  │ Weight Loss      │  │ Loss             │
│ 1000–1599 kcal   │  │ 1600–1999 kcal   │  │ 2000–2499 kcal   │
│ [View] [Select]  │  │ [View] [Select]  │  │ [View] [Select]  │
└──────────────────┘  └──────────────────┘  └──────────────────┘
```

---

### 2.6 (Optional) Create `src/pages/PlanDetailPage.jsx`

**Route:** `/plans/:id` (protected)

- Call `getPlanById(id)`.
- Same layout as `MyPlanPage` (day tabs + meal cards) but without the "assigned at" info.
- Show a "Select This Plan" button in the header (same logic as BrowsePlansPage).
- Back button → `/plans`.

---

### 2.7 Update `src/components/AppNavbar.jsx`

Add a new tab entry to `NAV_TABS`:

```js
{ label: 'My Plan', path: '/my-plan', icon: <MenuBook fontSize="small" /> }
```

Import `MenuBook` from `@mui/icons-material`. Place it between "Food Tracking" and "Progress".

---

### 2.8 Update `src/App.jsx`

Add inside the `<Route element={<ProtectedRoute />}>` block:

```jsx
<Route path="/my-plan" element={<MyPlanPage />} />
<Route path="/plans" element={<BrowsePlansPage />} />
<Route path="/plans/:id" element={<PlanDetailPage />} />
```

Import the new page components at the top.

---

## 3. Coding Conventions to Follow

- **No TypeScript** — plain `.jsx` / `.js` files only
- **MUI only** — no raw CSS, no Tailwind. Use `sx` prop for one-off styles.
- **Named exports** from api files, **default export** from page/component files
- **Error handling:** wrap API calls in `try/catch`, use `extractErrorMessage(err)` from `src/utils/apiError.js` for user-facing messages
- **Loading states:** use a boolean `loading` state; show `<CircularProgress />` or disable buttons while pending
- **`axios` instances:** replicate the pattern from existing api files — same base URL, same token attachment
- Keep all state local to the page component (`useState`). No global state beyond `AuthContext`.
- Responsive: use MUI `Grid`, `useMediaQuery`, or `sx` breakpoints. Target mobile-first.

---

## 4. Goal Display Mapping

The API returns goals as PascalCase strings. Map to human-readable labels in the UI:

| API value | Display label | MUI Chip colour |
|-----------|--------------|-----------------|
| `"WeightLoss"` | "Weight Loss" | `warning` |
| `"Maintenance"` | "Maintenance" | `info` |
| `"WeightGain"` | "Weight Gain" | `success` |

---

## 5. Complete File Checklist

| File | Action |
|------|--------|
| `src/api/dietaryPlansApi.js` | **Create** |
| `src/pages/MyPlanPage.jsx` | **Create** |
| `src/pages/BrowsePlansPage.jsx` | **Create** |
| `src/pages/PlanDetailPage.jsx` | **Create** (optional but recommended) |
| `src/pages/RegisterPage.jsx` | **Update** — add health profile fields |
| `src/components/AppNavbar.jsx` | **Update** — add My Plan tab |
| `src/App.jsx` | **Update** — add new routes |
