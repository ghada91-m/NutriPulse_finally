import axios from 'axios';

const api = axios.create({ baseURL: import.meta.env.VITE_API_URL });

const authHeader = (token) => ({ headers: { Authorization: `Bearer ${token}` } });

export const getProfile = (token) => api.get('/api/profile', authHeader(token));

export const updateProfile = (token, payload) =>
  api.put('/api/profile', payload, authHeader(token));
