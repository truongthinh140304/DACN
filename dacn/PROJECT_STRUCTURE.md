# Cấu trúc dự án KidTime

## 📁 Backend Structure

```
backend/
├── src/
│   ├── app.js                    # Entry point, server setup
│   ├── config/
│   │   └── db.js                 # Database connection (Sequelize)
│   ├── models/
│   │   ├── Parent.js             # Parent model
│   │   ├── Child.js              # Child model
│   │   ├── Schedule.js           # Schedule model
│   │   ├── Task.js               # Task model
│   │   ├── PointsHistory.js      # Points history model
│   │   ├── Emotion.js            # Emotion model
│   │   └── index.js              # Model associations
│   ├── controllers/
│   │   ├── authController.js     # Auth logic (register, login)
│   │   ├── parentController.js   # Parent CRUD
│   │   ├── childController.js    # Child CRUD
│   │   ├── scheduleController.js # Schedule CRUD
│   │   ├── taskController.js     # Task CRUD
│   │   ├── pointsController.js   # Points management
│   │   └── emotionController.js   # Emotion management
│   ├── routes/
│   │   ├── authRoutes.js         # /api/auth/*
│   │   ├── parentRoutes.js       # /api/parents/*
│   │   ├── childRoutes.js        # /api/children/*
│   │   ├── scheduleRoutes.js     # /api/schedules/*
│   │   ├── taskRoutes.js         # /api/tasks/*
│   │   ├── pointsRoutes.js       # /api/points/*
│   │   └── emotionRoutes.js      # /api/emotions/*
│   ├── middleware/
│   │   └── authMiddleware.js     # JWT authentication
│   └── seeders/
│       └── seed.js               # Sample data seeding
├── database.sql                  # SQL schema
├── package.json                  # Dependencies
├── .env.example                  # Environment variables template
├── .gitignore                    # Git ignore rules
├── README.md                     # Backend README
└── POSTMAN_GUIDE.md              # API testing guide
```

## 📱 Flutter Structure

```
lib/
├── main.dart                     # App entry point
├── core/
│   ├── constants/
│   │   ├── api_constants.dart    # API endpoints
│   │   └── app_colors.dart       # Color palette
│   └── services/
│       ├── api_service.dart      # HTTP client (Dio)
│       └── storage_service.dart  # Local storage
├── models/
│   ├── parent.dart               # Parent model
│   ├── child.dart                # Child model
│   ├── schedule.dart             # Schedule model
│   ├── task.dart                 # Task model
│   ├── points_history.dart       # Points history model
│   └── emotion.dart              # Emotion model
├── repositories/
│   ├── auth_repository.dart      # Auth API calls
│   ├── child_repository.dart     # Child API calls
│   ├── schedule_repository.dart  # Schedule API calls
│   ├── task_repository.dart      # Task API calls
│   ├── points_repository.dart    # Points API calls
│   └── emotion_repository.dart   # Emotion API calls
├── viewmodels/
│   ├── auth_viewmodel.dart       # Auth state management
│   ├── child_viewmodel.dart      # Child state management
│   ├── schedule_viewmodel.dart   # Schedule state management
│   ├── task_viewmodel.dart       # Task state management
│   ├── points_viewmodel.dart     # Points state management
│   └── emotion_viewmodel.dart    # Emotion state management
└── views/
    ├── auth/
    │   ├── login_screen.dart      # Login UI
    │   └── register_screen.dart   # Register UI
    ├── parent/
    │   ├── parent_home_screen.dart    # Parent dashboard
    │   ├── manage_children_screen.dart # Manage children
    │   ├── add_schedule_screen.dart    # Add schedule
    │   ├── add_task_screen.dart        # Add task
    │   └── reports_screen.dart          # Reports & analytics
    └── child/
        └── child_home_screen.dart      # Child dashboard
```

## 🔄 Data Flow

```
UI (Views)
    ↓
ViewModels (State Management)
    ↓
Repositories (API Layer)
    ↓
ApiService (HTTP Client)
    ↓
Backend API (Express)
    ↓
Controllers (Business Logic)
    ↓
Models (Sequelize)
    ↓
MySQL Database
```

## 📊 Database Schema

### Tables & Relationships

```
parents (1) ──< (N) children
children (1) ──< (N) schedules
children (1) ──< (N) tasks
children (1) ──< (N) points_history
children (1) ──< (N) emotions
```

### Key Fields

**parents:**
- id, name, email, password (hashed)

**children:**
- id, parent_id (FK), name, age

**schedules:**
- id, child_id (FK), type, start_time, end_time, date

**tasks:**
- id, child_id (FK), title, description, reward, status

**points_history:**
- id, child_id (FK), points, note, created_at

**emotions:**
- id, child_id (FK), mood, date, note

## 🔐 Authentication Flow

1. User registers/logs in
2. Backend returns JWT token
3. Token stored in SharedPreferences
4. Token attached to all API requests via Authorization header
5. Backend validates token via authMiddleware
6. Token expires after 7 days

## 🎯 Key Features Implementation

### Parent Features
- ✅ Multi-child management
- ✅ Schedule creation & tracking
- ✅ Task assignment & approval
- ✅ Points system monitoring
- ✅ Emotion tracking
- ✅ Reports & analytics

### Child Features
- ✅ Today's schedule view
- ✅ Task list & completion
- ✅ Emotion recording
- ✅ Points display
- ✅ Reward store (exchange points)

## 🛠️ Tech Stack

### Backend
- **Runtime:** Node.js
- **Framework:** Express.js
- **Database:** MySQL
- **ORM:** Sequelize
- **Auth:** JWT (jsonwebtoken)
- **Password:** bcryptjs

### Frontend
- **Framework:** Flutter 3.x
- **State Management:** Provider
- **HTTP Client:** Dio
- **Local Storage:** SharedPreferences
- **UI:** Material Design 3

## 📝 Environment Variables

### Backend (.env)
```env
DB_HOST=localhost
DB_PORT=3306
DB_NAME=kidtime_db
DB_USER=root
DB_PASSWORD=

JWT_SECRET=your_secret_key
JWT_EXPIRES_IN=7d

PORT=3000
NODE_ENV=development
```

### Flutter (api_constants.dart)
```dart
// Update baseUrl based on platform:
// - Android Emulator: http://10.0.2.2:3000/api
// - iOS Simulator: http://localhost:3000/api
// - Physical Device: http://<your-ip>:3000/api
```

## 🚀 Quick Start

1. **Backend:**
   ```bash
   cd backend
   npm install
   cp .env.example .env
   # Configure .env
   mysql -u root -p < database.sql
   npm run seed  # Optional
   npm run dev
   ```

2. **Frontend:**
   ```bash
   flutter pub get
   # Update api_constants.dart baseUrl
   flutter run
   ```

## 📚 API Endpoints Summary

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | /api/auth/register | No | Register parent |
| POST | /api/auth/login | No | Login parent |
| GET | /api/parents/:id | Yes | Get parent info |
| PUT | /api/parents/:id | Yes | Update parent |
| POST | /api/children | Yes | Create child |
| GET | /api/children/:parentId | Yes | Get children |
| GET | /api/children/detail/:id | Yes | Get child detail |
| POST | /api/schedules | Yes | Create schedule |
| GET | /api/schedules/:childId | Yes | Get schedules |
| POST | /api/tasks | Yes | Create task |
| GET | /api/tasks/:childId | Yes | Get tasks |
| PUT | /api/tasks/:taskId/complete | Yes | Complete task |
| POST | /api/points | Yes | Add points |
| GET | /api/points/:childId | Yes | Get points history |
| POST | /api/emotions | Yes | Create emotion |
| GET | /api/emotions/:childId | Yes | Get emotions |

---

**Happy Coding! 🎉**

