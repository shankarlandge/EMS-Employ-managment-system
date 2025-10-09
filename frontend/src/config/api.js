// API Configuration
const getApiBaseUrl = () => {
  // In development, use localhost
  if (import.meta.env.DEV || window.location.hostname === 'localhost') {
    return 'http://localhost:8000';
  }
  
  // In production, use the /api path (nginx proxy handles this)
  return '';
};

export const API_BASE_URL = getApiBaseUrl();

// API helper function
export const apiCall = async (endpoint, options = {}) => {
  const url = `${API_BASE_URL}${endpoint}`;
  
  const defaultOptions = {
    headers: {
      'Content-Type': 'application/json',
      ...options.headers
    },
    ...options
  };

  // Add auth token if available
  const token = localStorage.getItem('token');
  if (token) {
    defaultOptions.headers.Authorization = `Bearer ${token}`;
  }

  const response = await fetch(url, defaultOptions);
  return response;
};