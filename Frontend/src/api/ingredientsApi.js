import axios from 'axios';

const api = axios.create({ baseURL: import.meta.env.VITE_API_URL });
const authHeader = (token) => ({ headers: { Authorization: `Bearer ${token}` } });

export const getAllIngredients = (token) =>
  api.get('/api/ingredients', authHeader(token));

export const getIngredientByBarcode = (token, barcode) =>
  api.get(`/api/ingredients/barcode/${encodeURIComponent(barcode)}`, authHeader(token));
