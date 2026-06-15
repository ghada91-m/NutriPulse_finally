import axios from 'axios';

const api = axios.create({ baseURL: import.meta.env.VITE_API_URL });

const authHeader = (token) => ({ headers: { Authorization: `Bearer ${token}` } });

export const getDailyLog = (token, date) =>
  api.get('/api/dailylog', { ...authHeader(token), params: date ? { date } : undefined });

export const updateDailyActivity = (token, payload) =>
  api.put('/api/dailylog', payload, authHeader(token));

export const getTodaysMeals = (token, date) =>
  api.get('/api/meals', { ...authHeader(token), params: date ? { date } : undefined });

export const addMeal = (token, payload) =>
  api.post('/api/meals', payload, authHeader(token));
