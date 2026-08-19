import axios from 'axios';

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8000';

// Create axios instance
export const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

// API endpoints

// Workers
export const workersApi = {
  getAll: (sid?: number) => 
    sid ? api.get(`/workers/site/${sid}`) : api.get('/workers/'),
  getById: (wid: number) => api.get(`/workers/${wid}`),
  create: (data: any) => api.post('/workers/', data),
  updateImei: (wid: number, imei: number) => api.put(`/workers/${wid}/imei`, null, { params: { imei } }),
};

// Sites
export const sitesApi = {
  getAll: () => api.get('/sites/'),
  create: (data: any) => api.post('/sites/', data),
  updateProgress: (sid: number, progress: number) => 
    api.put(`/sites/${sid}/progress`, null, { params: { progress } }),
};

// Attendance
export const attendanceApi = {
  sync: (records: any[]) => api.post('/attendance/sync', records),
  getByWorker: (wid: number) => api.get(`/attendance/worker/${wid}`),
  flagAttendance: (aid: number, flag: boolean) => 
    api.put(`/attendance/${aid}/flag`, null, { params: { flag } }),
  evaluate: (aid: number) => api.post(`/attendance/evaluate/${aid}`),
};

// Materials
export const materialsApi = {
  getAll: () => api.get('/materials/'),
  getBySite: (sid: number) => api.get(`/materials/site/${sid}`),
  create: (data: any) => api.post('/materials/', data),
  updateQuantity: (mid: number, quantity: number) => 
    api.put(`/materials/${mid}`, null, { params: { quantity } }),
};

// Coordinators
export const coordinatorsApi = {
  getAll: () => api.get('/coordinators/'),
  getBySite: (sid: number) => api.get(`/coordinators/site/${sid}`),
  create: (data: any) => api.post('/coordinators/', data),
};

// Devices
export const devicesApi = {
  verify: (wid: number, imei: number) => 
    api.post('/devices/verify', null, { params: { wid, imei } }),
};

// Wages
export const wagesApi = {
  updateRate: (wid: number, wage: number) => 
    api.put(`/wages/worker/${wid}/rate`, null, { params: { wage } }),
  calculate: (wid: number) => api.get(`/wages/worker/${wid}/calculate`),
  makePayment: (wid: number, amount: number, method: string = 'cash') => 
    api.post(`/wages/worker/${wid}/pay`, null, { params: { amount, method } }),
  getPaymentHistory: (wid: number) => api.get(`/wages/worker/${wid}/payments`),
};

// Material Cost
export const materialCostApi = {
  updatePrice: (mid: number, price: number) => 
    api.put(`/material-cost/${mid}/price`, null, { params: { price } }),
  getTotalCost: (sid: number) => api.get(`/material-cost/site/${sid}/total-cost`),
  getCost: (mid: number) => api.get(`/material-cost/${mid}/cost`),
};

// Geolocation
export const geolocationApi = {
  setGeofence: (sid: number, latitude: number, longitude: number, radius: number) => 
    api.post(`/geo/site/${sid}/geofence`, null, { params: { latitude, longitude, radius } }),
  updateRadius: (sid: number, radius: number) => 
    api.put(`/geo/site/${sid}/radius`, null, { params: { radius } }),
  validate: (sid: number, lat: number, lon: number) => 
    api.post('/geo/validate', null, { params: { sid, lat, lon } }),
};
