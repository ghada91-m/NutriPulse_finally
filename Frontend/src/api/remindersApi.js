import axios from 'axios';

const api = axios.create({ baseURL: import.meta.env.VITE_API_URL });
const authHeader = (token) => ({ headers: { Authorization: `Bearer ${token}` } });

/** GET /api/reminders — returns ReminderResponse[] */
export const getReminders = (token) =>
  api.get('/api/reminders', authHeader(token));

/** GET /api/reminders/:id — returns ReminderResponse */
export const getReminderById = (token, id) =>
  api.get(`/api/reminders/${id}`, authHeader(token));

/** POST /api/reminders — body: { title, description, isEnabled } */
export const createReminder = (token, payload) =>
  api.post('/api/reminders', payload, authHeader(token));

/** PUT /api/reminders/:id — body: { title, description, isEnabled } */
export const updateReminder = (token, id, payload) =>
  api.put(`/api/reminders/${id}`, payload, authHeader(token));

/** PATCH /api/reminders/:id/toggle — toggles isEnabled, returns 204 */
export const toggleReminder = (token, id) =>
  api.patch(`/api/reminders/${id}/toggle`, null, authHeader(token));

/** DELETE /api/reminders/:id — returns 204 */
export const deleteReminder = (token, id) =>
  api.delete(`/api/reminders/${id}`, authHeader(token));
