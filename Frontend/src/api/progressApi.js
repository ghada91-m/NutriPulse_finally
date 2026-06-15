import axios from 'axios';

const api = axios.create({ baseURL: import.meta.env.VITE_API_URL });
const authHeader = (token) => ({ headers: { Authorization: `Bearer ${token}` } });

export const getHealthScore    = (token)        => api.get('/api/progress/summary',        authHeader(token));
export const getHealthStatus   = (token)        => api.get('/api/progress/health-status',  authHeader(token));
export const getGoalProgress   = (token)        => api.get('/api/progress/goal-progress',  authHeader(token));
export const getWeightTrend    = (token, period) => api.get('/api/progress/weight-trend',  { ...authHeader(token), params: { period } });
export const getNutrition      = (token, days)  => api.get('/api/progress/nutrition',      { ...authHeader(token), params: { days } });
export const getHydration      = (token, days)  => api.get('/api/progress/hydration',      { ...authHeader(token), params: { days } });
export const getActivity       = (token, days)  => api.get('/api/progress/activity',       { ...authHeader(token), params: { days } });
export const getSleep          = (token, days)  => api.get('/api/progress/sleep',          { ...authHeader(token), params: { days } });
export const getWeeklySummary  = (token)        => api.get('/api/progress/weekly-summary', authHeader(token));
export const getAiCoach        = (token)        => api.get('/api/progress/ai-coach',       authHeader(token));
