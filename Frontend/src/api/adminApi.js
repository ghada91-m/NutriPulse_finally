import axios from 'axios';

const api = axios.create({
  baseURL: import.meta.env.VITE_API_URL,
});

// Attach the JWT token from localStorage to every request
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('nutripulse_token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

export const getUserCount = () => api.get('/api/admin/users/count');
export const getUsers = (page = 1, pageSize = 100, search = '') =>
  api.get('/api/admin/users', { params: { page, pageSize, ...(search ? { search } : {}) } });
export const updateUser = (id, data) => api.put(`/api/admin/users/${id}`, data);
export const deleteUser = (id) => api.delete(`/api/admin/users/${id}`);
export const getGoalDistribution = () => api.get('/api/admin/stats/goal-distribution');
export const getGenderDistribution = () => api.get('/api/admin/stats/gender-distribution');

export const getConversations = () => api.get('/api/admin/chat/conversations');
export const getConversation = (userId) => api.get(`/api/admin/chat/conversations/${userId}`);
export const sendAdminMessage = (userId, content) =>
  api.post(`/api/admin/chat/conversations/${userId}`, { content });

export const getUserMeals = (userId, date) =>
  api.get(`/api/admin/meals/users/${userId}`, { params: { date } });
export const updateAdminMeal = (mealId, data) => api.put(`/api/admin/meals/${mealId}`, data);
export const deleteAdminMeal = (mealId) => api.delete(`/api/admin/meals/${mealId}`);
export const getAdminIngredients = () => api.get('/api/ingredients');
