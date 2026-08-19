// Data types and loader for the construction project management system
// All actual data is stored in data.json for easy backend integration

import jsonData from './data.json';

export interface Worker {
  id: string;
  name: string;
  role: string;
  department: string;
  phone: string;
  email: string;
  trustScore: number;
  status: 'active' | 'on-leave' | 'inactive';
  joinDate: string;
  projectsCompleted: number;
  currentProject: string;
  avatar?: string;
  skills: string[];
  attendance: number;
  safetyRating: number;
}

export interface Coordinator {
  id: string;
  name: string;
  role: string;
  department: string;
  phone: string;
  email: string;
  trustScore: number;
  status: 'active' | 'on-leave' | 'inactive';
  joinDate: string;
  projectsManaged: number;
  currentProject: string;
  avatar?: string;
  teamSize: number;
  certifications: string[];
}

export interface Material {
  id: string;
  name: string;
  category: string;
  quantity: number;
  unit: string;
  stockStatus: 'In Stock' | 'Low Stock' | 'Out of Stock';
  unitPrice: number;
  supplier: string;
  lastRestocked: string;
  reorderLevel: number;
}

export interface ProjectFeedItem {
  id: string;
  title: string;
  description: string;
  status: 'success' | 'scheduled' | 'urgent' | 'info';
  time: string;
  assignee: string;
  location?: string;
}

export interface DashboardStats {
  activeWorkers: number;
  coordinatorsOnline: number;
  pendingDeliveries: number;
  overallCompletion: number;
  completionChange: number;
  weeksToDeadline: number;
  estimatedCompletion: string;
  currentProject: string;
  currentPhase: string;
  currentFocus: string;
  currentZone: string;
}

export interface Admin {
  id: string;
  name: string;
  initials: string;
  role: string;
  email: string;
  phone: string;
  department: string;
  joinDate: string;
  projectsManaged: number;
  certifications: string[];
  bio: string;
}

// Export data from JSON file
// When ready to connect to backend, replace these with API calls
export const workers: Worker[] = jsonData.workers as Worker[];
export const coordinators: Coordinator[] = jsonData.coordinators as Coordinator[];
export const materials: Material[] = jsonData.materials as Material[];
export const projectFeed: ProjectFeedItem[] = jsonData.projectFeed as ProjectFeedItem[];
export const dashboardStats: DashboardStats = jsonData.dashboardStats as DashboardStats;
export const admin: Admin = jsonData.admin as Admin;
