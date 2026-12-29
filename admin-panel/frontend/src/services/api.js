import axios from 'axios';
import { auth } from './firebase';

// Axios instance pointing to backend
const rawApiUrl = (import.meta.env.VITE_API_URL || '').trim().replace(/\/+$/, '');
const api = axios.create({
  baseURL: rawApiUrl ? `${rawApiUrl}/api` : '/api',
  timeout: 30000,
  withCredentials: true,
});

// Request interceptor: attach Firebase ID token
api.interceptors.request.use(async (config) => {
  const user = auth.currentUser;
  if (user) {
    const token = await user.getIdToken();
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// Response interceptor: handle errors globally
api.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401 && window.location.pathname !== '/login') {
      // Token expired — redirect to login
      window.location.href = '/login';
    }
    return Promise.reject(error);
  }
);

// ─── News API ─────────────────────────────────────────────────────────────────
export const newsApi = {
  list: (params) => api.get('/news', { params }),
  get: (id) => api.get(`/news/${id}`),
  create: (data) => api.post('/news', data),
  update: (id, data) => api.put(`/news/${id}`, data),
  delete: (id) => api.delete(`/news/${id}`),
  stats: () => api.get('/news/stats/summary'),
};

// ─── Notifications API ────────────────────────────────────────────────────────
export const notificationsApi = {
  list: (params) => api.get('/notifications', { params }),
  stats: () => api.get('/notifications/stats'),
  send: (data) => api.post('/notifications/send', data),
  delete: (id) => api.delete(`/notifications/${id}`),
};

// ─── Scheduled Notifications API ──────────────────────────────────────────────
export const scheduledNotificationsApi = {
  list: (params) => api.get('/scheduled-notifications', { params }),
  create: (data) => api.post('/scheduled-notifications', data),
  update: (id, data) => api.put(`/scheduled-notifications/${id}`, data),
  delete: (id) => api.delete(`/scheduled-notifications/${id}`),
  sync: (data) => api.post('/scheduled-notifications/sync', data),
  sendNow: (id) => api.post(`/scheduled-notifications/${id}/send-now`),
};

// ─── Wallpapers API ───────────────────────────────────────────────────────────
export const wallpapersApi = {
  list: (params) => api.get('/wallpapers', { params }),
  upload: (formData) =>
    api.post('/wallpapers', formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
      timeout: 60000,
    }),
  update: (id, data) => api.put(`/wallpapers/${id}`, data),
  delete: (id) => api.delete(`/wallpapers/${id}`),
};

// ─── Users API ────────────────────────────────────────────────────────────────
export const usersApi = {
  list: (params) => api.get('/users', { params }),
  stats: () => api.get('/users/stats'),
  delete: (id) => api.delete(`/users/${id}`),
};

// ─── Upload API ───────────────────────────────────────────────────────────────
export const uploadApi = {
  image: (formData) =>
    api.post('/upload/image', formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
    }),
  deleteImage: (publicId) => api.delete('/upload/image', { data: { publicId } }),
};

// ─── Auth API ─────────────────────────────────────────────────────────────────
export const authApi = {
  verify: () => api.post('/auth/verify'),
};

export default api;
