import axios from 'axios';

const ai = axios.create({ baseURL: import.meta.env.VITE_AI_API_URL });

export const predictFood = (imageFile) => {
  const form = new FormData();
  form.append('file', imageFile);
  return ai.post('/predict', form, { headers: { 'Content-Type': 'multipart/form-data' } });
};

export const correctFood = (imageFile, label) => {
  const form = new FormData();
  form.append('file', imageFile);
  form.append('label', label);
  return ai.post('/correct', form, { headers: { 'Content-Type': 'multipart/form-data' } });
};

export const getAiCategories = () => ai.get('/categories');
