import axios from 'axios';

// Dynamic API base URL for different environments
const getApiBaseUrl = () => {
  // Check if we're in development
  if (window.location.hostname === 'localhost' || window.location.hostname === '127.0.0.1') {
    return 'http://localhost:8000/api';
  }
  
  // Production configuration for Formonex domain
  if (window.location.hostname === 'ems.formonex.in') {
    // Use relative path to leverage nginx proxy setup
    return '/api';
  }
  
  // For other production environments, try relative path first
  const protocol = window.location.protocol;
  const hostname = window.location.hostname;
  
  // Try relative API path first (works with nginx proxy)
  if (window.location.port === '80' || window.location.port === '443' || !window.location.port) {
    return '/api';
  }
  
  // For custom ports, use full URL
  return `${protocol}//${hostname}:8000/api`;
};

const API_BASE_URL = getApiBaseUrl();

const api = axios.create({
  baseURL: API_BASE_URL,
  timeout: 30000, // Increased timeout for production
  headers: {
    'Content-Type': 'application/json',
  },
  withCredentials: false, // Explicit setting for CORS
});

// Request interceptor to add auth token
api.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => {
    return Promise.reject(error);
  }
);

// Response interceptor to handle errors
api.interceptors.response.use(
  (response) => {
    return response;
  },
  (error) => {
    // Handle network errors
    if (!error.response) {
      // Network error - connection failed
      error.code = 'NETWORK_ERROR';
      error.message = 'Network connection failed. Please check your connection.';
    }
    
    // Only redirect to login on 401 if it's not the auth verification endpoint
    if (error.response?.status === 401 && !error.config?.url?.includes('/auth/me')) {
      // Token expired or invalid for regular API calls
      localStorage.removeItem('token');
      localStorage.removeItem('user');
      
      // Only redirect if we're not already on login page
      if (window.location.pathname !== '/login') {
        window.location.href = '/login';
      }
    }
    
    return Promise.reject(error);
  }
);

export default api;
