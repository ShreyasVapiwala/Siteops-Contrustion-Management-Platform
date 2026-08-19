# SiteOps - Operation Management System

**Team Name:** How Did We Get Here
**Domain:** App
**PS ID:** SiteOps

## 🚀 Project Overview

**SiteOps** is a comprehensive, full-stack solution designed to revolutionize site operations management. It bridges the gap between on-site activities and centralized administration through a dual-platform approach: a robust **Mobile Application** for field workers and supervisors, and a powerful **Web-Based Admin Panel** for management.

The system emphasizes **security**, **efficiency**, and **offline capabilities**, featuring advanced technologies like Geofencing, Biometric Verification (Face Match), and real-time data synchronization.

Built for **HackFusion**.

---

## 📂 Repository Structure

The project follows a monorepo-style structure organized into three core operational units:

- **`admin_panel/`**: A modern React-based web dashboard for administrators to monitor sites, manage personnel, and track inventory.
- **`flutter/`**: A high-performance Flutter mobile application for workers and supervisors, featuring offline-first architecture and AI integration.
- **`backend/`**: A high-speed FastAPI server handling business logic, database operations, and API endpoints.

---

## 🛠️ Detailed Tech Stack

### **📱 Mobile Application (Flutter)**
Built for Android & iOS with an offline-first approach.

- **Framework**: [Flutter](https://flutter.dev/) (Dart)
- **State Management & Local DB**: 
  - `sqflite`: Robust local SQL database for offline data persistence.
  - `shared_preferences`: Lightweight key-value storage.
- **AI & Biometrics**:
  - `google_mlkit_face_detection`: On-device face detection.
  - `tflite_flutter`: TensorFlow Lite integration for MobileFaceNet (Face Recognition).
- **Location & Maps**:
  - `geolocator`: High-accuracy GPS tracking and Geofencing enforcement.
- **Background Services**:
  - `workmanager`: Handling periodic background tasks and data sync.
  - `connectivity_plus`: Smart network status detection for auto-sync validation.
- **Authentication**: Firebase Authentication (Google Sign-In).

### **💻 Admin Panel (Web)**
A responsive, type-safe dashboard built for performance and scale.

- **Core**: [React](https://react.dev/) + [Vite](https://vitejs.dev/) + [TypeScript](https://www.typescriptlang.org/)
- **UI & Styling**: 
  - [Tailwind CSS](https://tailwindcss.com/) for utility-first styling.
  - [Shadcn UI](https://ui.shadcn.com/) (built on Radix UI) for accessible, reusable components.
  - [Lucide React](https://lucide.dev/) for consistent iconography.
- **State & Data Fetching**: 
  - [TanStack Query](https://tanstack.com/query) v5 for powerful async state management and caching.
- **Forms & Validation**:
  - `react-hook-form`: Performant form handling.
  - `zod`: Schema declaration and validation.
- **Data Visualization**: `recharts` for dynamic charts and analytics.

### **🔧 Backend API**
High-performance asynchronous REST API.

- **Framework**: [FastAPI](https://fastapi.tiangolo.com/) (Python)
- **Database ORM**: [SQLModel](https://sqlmodel.tiangolo.com/) (combines SQLAlchemy + Pydantic).
- **Database**: PostgreSQL / SQLite supported.
- **Server**: Uvicorn (ASGI server).

---

## ✨ Key Features

### **Mobile App (Worker & Supervisor Views)**
- **Secure Check-In**: Geofencing ensures workers are accurately on-site; AI Face Match prevents proxy attendance.
- **Offline Mode**: Full functionality allows operations without internet; data syncs automatically when connectivity is restored.
- **Supervisor Tools**: 
  - **Site Logging**: Capture geo-tagged photos and site updates with descriptions.
  - **Team Management**: View and monitor worker attendance status in real-time.
- **Role-Based Access**: Distinct, secure interfaces and flows for Workers and Supervisors.

### **Admin Web Dashboard**
- **Live Analytics**: Real-time overview of active workers, site issues, and overall performance.
- **Resource Management**: Comprehensive CRUD operations for Workers, Coordinators, and Sites.
- **Inventory Control**: Track material usage, stock levels, and distribution across multiple sites.
- **Visual Reports**: Interactive charts for attendance trends, resource allocation, and issue tracking.

---

## 🏁 Getting Started

Follow these steps to deploy the SiteOps ecosystem locally.

### **1. Backend Setup**
Navigate to the `backend` directory:
```bash
cd backend
# Create a virtual environment (optional but recommended)
python -m venv venv
# Activate it: `venv\Scripts\activate` (Windows) or `source venv/bin/activate` (Mac/Linux)

# Install dependencies
pip install -r requirements.txt

# Run the server
fastapi dev main.py
# OR
uvicorn main:app --reload
```

### **2. Admin Panel Setup**
Navigate to the `admin_panel` directory:
```bash
cd admin_panel

# Install dependencies
npm install

# Start development server
npm run dev
```

### **3. Mobile App Setup**
Ensure Flutter SDK and an Android Emulator/Physical Device are ready.
```bash
cd flutter

# Install dependencies
flutter pub get

# Run the app
flutter run
```

---

## 👥 Contributors

- **Team Name:** How Did We Get Here
