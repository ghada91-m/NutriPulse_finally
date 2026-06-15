import axios from 'axios';

const api = axios.create({ baseURL: import.meta.env.VITE_API_URL });
const authHeader = (token) => ({ headers: { Authorization: `Bearer ${token}` } });

export const getMealById = (token, id) =>
  api.get(`/api/meals/${id}`, authHeader(token));

export const updateMeal = (token, id, payload) =>
  api.put(`/api/meals/${id}`, payload, authHeader(token));

export const deleteMeal = (token, id) =>
  api.delete(`/api/meals/${id}`, authHeader(token));
