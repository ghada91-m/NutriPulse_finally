import axios from 'axios';

const api = axios.create({
  baseURL: import.meta.env.VITE_API_URL,
});

export const login = (credentials) =>
  api.post('/api/authentication/login', credentials);

export const register = (payload) =>
  api.post('/api/authentication/register', payload);

export const forgotPassword = (email) =>
  api.post('/api/authentication/forgot-password', { email });

export const resetPassword = (payload) =>
  api.post('/api/authentication/reset-password', payload);
