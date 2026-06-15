import axios from 'axios';

const api = axios.create({ baseURL: import.meta.env.VITE_API_URL });

const authHeader = (token) => ({ headers: { Authorization: `Bearer ${token}` } });

export const getMyPlan = (token) =>
  api.get('/api/dietaryplans/my-plan', authHeader(token));

export const getAllPlans = (token, goal) =>
  api.get('/api/dietaryplans', { ...authHeader(token), params: goal ? { goal } : undefined });

export const getPlanById = (token, id) =>
  api.get(`/api/dietaryplans/${id}`, authHeader(token));

export const selectPlan = (token, id) =>
  api.post(`/api/dietaryplans/${id}/select`, null, authHeader(token));
