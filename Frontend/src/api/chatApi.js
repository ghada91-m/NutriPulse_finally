import axios from 'axios';

const api = axios.create({ baseURL: import.meta.env.VITE_API_URL });
const authHeader = (token) => ({ headers: { Authorization: `Bearer ${token}` } });

/** GET /api/chat/messages — returns ChatMessageResponse[] ordered oldest→newest */
export const getChatMessages = (token) =>
  api.get('/api/chat/messages', authHeader(token));

/** POST /api/chat/messages — body: { content } → ChatMessageResponse */
export const sendChatMessage = (token, content) =>
  api.post('/api/chat/messages', { content }, authHeader(token));
