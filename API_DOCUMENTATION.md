# AI Fruit Calorie Detector — API Reference

**Base URL (local):** `http://127.0.0.1:8000`  
**Framework:** FastAPI  
**Model:** MobileNetV2 trained on fruit/vegetable images  
**CORS:** Open — all origins allowed (`*`)

---

## GET `/health`

Check that the server is running and the model is loaded.

**Request**
```
GET /health
```

**Response**
```json
{
  "status": "ok",
  "model": "fruit_mobilenetv2_normalized_full.pth",
  "classes": 39,
  "memory_items": 12
}
```

| Field | Type | Description |
|-------|------|-------------|
| `status` | string | Always `"ok"` when the server is up |
| `model` | string | Filename of the loaded AI model |
| `classes` | integer | Number of food categories the model knows |
| `memory_items` | integer | Number of user corrections stored in memory |

---

## GET `/categories`

Returns the full sorted list of food labels the AI can detect.  
Use this to populate a dropdown in your app (e.g., for the correction feature).

> **Note:** Labels use underscores (e.g., `bell_pepper`). Replace `_` with a space when displaying to the user.

**Request**
```
GET /categories
```

**Response**
```json
{
  "categories": [
    "almond",
    "apple",
    "avocado",
    "banana",
    "beans",
    "bell_pepper",
    "blackberry",
    "cabbage",
    "cantaloupe",
    "carrot",
    "cashew",
    "celery",
    "cherimoya",
    "cherry",
    "cucumber",
    "date",
    "eggplant",
    "ginger",
    "gooseberry",
    "grape",
    "hazelnut",
    "nectarine",
    "onion",
    "orange",
    "papaya",
    "peach",
    "peanut_shell_1x",
    "pear",
    "pistachio",
    "plum",
    "prickly_pear",
    "quince",
    "raspberry",
    "starfruit",
    "strawberry",
    "tomato",
    "zucchini",
    "zucchini_dark",
    "zucchini_green"
  ]
}
```

| Field | Type | Description |
|-------|------|-------------|
| `categories` | string[] | Sorted list of all detectable food keys |

---

## POST `/predict`

Upload a photo of a fruit or vegetable. The server runs the image through the AI model and returns the detected food name with nutritional values per **100g**.

**How it works internally:**
1. The image is tested **5 times** using different crops (center, slight zoom, left/right crop) to improve accuracy.
2. **Correction memory is checked first** — if a similar image was previously corrected by the user (similarity score ≥ 0.68), the memory result is used instead of the model.
3. If no memory match, the AI model averages probabilities across the 5 crops and picks the best label.
4. Nutrition values are looked up from `nutrition_db.json` and scaled to the requested gram amount (always 100g).

**Request**
- Content-Type: `multipart/form-data`
- The uploaded image is saved to `phone_uploads/` on the server.

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `file` | image file | ✅ | Any standard image (JPG, PNG, WEBP, etc.) |

**Response — success**

Food detected and nutrition data found.

```json
{
  "status": "success",
  "food": "apple",
  "source": "ai",
  "grams": 100,
  "calories": 52.0,
  "carbs": 13.8,
  "protein": 0.3,
  "fat": 0.2
}
```

| Field | Type | Description |
|-------|------|-------------|
| `status` | string | `"success"` |
| `food` | string | Detected food label (key from `/categories`) |
| `source` | string | `"ai"` — detected by the model · `"memory"` — matched from a previous user correction |
| `grams` | integer | Always `100` — all nutrition values are per 100g |
| `calories` | float | Kilocalories per 100g |
| `carbs` | float | Carbohydrates in grams per 100g |
| `protein` | float | Protein in grams per 100g |
| `fat` | float | Fat in grams per 100g |

**Response — nutrition missing**

Food was detected but no nutrition entry exists in `nutrition_db.json` for it.

```json
{
  "status": "nutrition_missing",
  "food": "some_food",
  "source": "ai",
  "grams": 100,
  "calories": null,
  "carbs": null,
  "protein": null,
  "fat": null,
  "message": "Nutrition data missing for some_food"
}
```

| Field | Type | Description |
|-------|------|-------------|
| `status` | string | `"nutrition_missing"` |
| `food` | string | Detected food label |
| `source` | string | `"ai"` or `"memory"` |
| `calories` / `carbs` / `protein` / `fat` | null | Not available |
| `message` | string | Human-readable explanation |

**Response — error**

Invalid image, corrupted file, or unexpected server error.

```json
{
  "status": "error",
  "message": "cannot identify image file"
}
```

---

## POST `/correct`

Submit a correction when the AI predicted the wrong food. The image embedding is stored in `correction_memory.json` and will influence future `/predict` calls for similar images.  
The image is also saved to `feedback_dataset/<label>/` for potential model retraining.

**Request**
- Content-Type: `multipart/form-data`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `file` | image file | ✅ | The same image that was predicted incorrectly |
| `label` | string | ✅ | The correct food name — must be an exact value from `/categories` |

**Response — success**

```json
{
  "status": "success",
  "message": "Correction saved",
  "label": "apple"
}
```

| Field | Type | Description |
|-------|------|-------------|
| `status` | string | `"success"` |
| `message` | string | Confirmation text |
| `label` | string | The label that was saved to memory |

**Response — invalid label**

Returned when `label` is not in the list from `/categories`.

```json
{
  "status": "error",
  "message": "Invalid category"
}
```

**Response — error**

```json
{
  "status": "error",
  "message": "some error description"
}
```
