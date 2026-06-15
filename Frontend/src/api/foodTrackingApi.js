import axios from 'axios';

const api = axios.create({ baseURL: import.meta.env.VITE_API_URL });
const authHeader = (token) => ({ headers: { Authorization: `Bearer ${token}` } });

export const searchIngredients = (token, q) =>
  api.get('/api/ingredients', { ...authHeader(token), params: q ? { q } : undefined });

export const getRecentMeals = (token) =>
  api.get('/api/meals', authHeader(token));

export const getDailyProgress = (token) =>
  api.get('/api/dailylog', authHeader(token));
