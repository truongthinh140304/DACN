# KidTime - Quản lý thời gian cho trẻ em

Ứng dụng quản lý thời gian và hoạt động cho trẻ em, giúp phụ huynh theo dõi lịch học, nhiệm vụ, cảm xúc và điểm thưởng của con.

## 🏗️ Cấu trúc dự án

```
dacn/
├── backend/                 # Backend Node.js + Express + MySQL
│   ├── src/
│   │   ├── app.js          # Entry point
│   │   ├── config/         # Database config
│   │   ├── models/         # Sequelize models
│   │   ├── controllers/    # Business logic
│   │   ├── routes/         # API routes
│   │   ├── middleware/     # Auth middleware
│   │   └── seeders/        # Sample data
│   ├── database.sql        # SQL schema
│   ├── package.json
│   └── .env.example
│
└── lib/                     # Flutter Frontend
    ├── core/               # Constants, services
    ├── models/             # Data models
    ├── repositories/       # API repositories
    ├── viewmodels/         # State management
    ├── views/              # UI screens
    │   ├── auth/           # Login, Register
    │   ├── parent/        # Parent screens
    │   └── child/          # Child screens
    └── main.dart
```

## 🚀 Hướng dẫn chạy Backend

### Yêu cầu
- Node.js >= 16.x
- MySQL >= 5.7
- npm hoặc yarn

### Cài đặt

1. **Di chuyển vào thư mục backend:**
```bash
cd backend
```

2. **Cài đặt dependencies:**
```bash
npm install
```

3. **Tạo file .env:**
```bash
cp .env.example .env
```

4. **Cấu hình .env:**
```env
DB_HOST=localhost
DB_PORT=3306
DB_NAME=kidtime_db
DB_USER=root
DB_PASSWORD=your_password

JWT_SECRET=your_super_secret_jwt_key_change_this_in_production
JWT_EXPIRES_IN=7d

PORT=3000
NODE_ENV=development
```

5. **Tạo database:**
```bash
# Option 1: Sử dụng MySQL command line
mysql -u root -p < database.sql

# Option 2: Import bằng MySQL Workbench hoặc phpMyAdmin
```

6. **Chạy seeding data (tùy chọn):**
```bash
npm run seed
```

7. **Khởi động server:**
```bash
# Development mode (với nodemon)
npm run dev

# Production mode
npm start
```

Server sẽ chạy tại: `http://localhost:3000`

## 📱 Hướng dẫn chạy Flutter App

### Yêu cầu
- Flutter SDK >= 3.10.0
- Dart >= 3.0.0
- Android Studio / Xcode (cho mobile)
- VS Code hoặc Android Studio với Flutter extension

### Cài đặt

1. **Cài đặt dependencies:**
```bash
flutter pub get
```

2. **Cấu hình API URL:**
Mở file `lib/core/constants/api_constants.dart` và cập nhật `baseUrl`:

```dart
// Cho Android Emulator
static const String baseUrl = 'http://10.0.2.2:3000/api';

// Cho iOS Simulator
static const String baseUrl = 'http://localhost:3000/api';

// Cho thiết bị thật (thay bằng IP máy tính của bạn)
static const String baseUrl = 'http://192.168.1.100:3000/api';
```

3. **Chạy ứng dụng:**
```bash
# Kiểm tra thiết bị
flutter devices

# Chạy app
flutter run
```

## 📚 API Documentation

### Base URL
```
http://localhost:3000/api
```

### Authentication

#### Đăng ký
```http
POST /auth/register
Content-Type: application/json

{
  "name": "Nguyễn Văn A",
  "email": "parent@example.com",
  "password": "password123"
}
```

#### Đăng nhập
```http
POST /auth/login
Content-Type: application/json

{
  "email": "parent@example.com",
  "password": "password123"
}
```

Response:
```json
{
  "success": true,
  "data": {
    "parent": {
      "id": 1,
      "name": "Nguyễn Văn A",
      "email": "parent@example.com"
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

### Protected Routes

Tất cả các route sau cần header:
```
Authorization: Bearer <token>
```

#### Children
- `POST /children` - Tạo trẻ mới
- `GET /children/:parentId` - Lấy danh sách trẻ
- `GET /children/detail/:id` - Lấy chi tiết trẻ

#### Schedules
- `POST /schedules` - Tạo lịch
- `GET /schedules/:childId` - Lấy lịch của trẻ

#### Tasks
- `POST /tasks` - Tạo nhiệm vụ
- `GET /tasks/:childId` - Lấy nhiệm vụ của trẻ
- `PUT /tasks/:taskId/complete` - Hoàn thành nhiệm vụ

#### Points
- `POST /points` - Thêm/trừ điểm
- `GET /points/:childId` - Lấy lịch sử điểm

#### Emotions
- `POST /emotions` - Ghi nhận cảm xúc
- `GET /emotions/:childId` - Lấy lịch sử cảm xúc

## 🧪 Test API với Postman

### 1. Import Collection

Tạo collection mới trong Postman và thêm các request sau:

### 2. Test Flow

**Bước 1: Đăng ký/Đăng nhập**
```
POST http://localhost:3000/api/auth/register
Body (JSON):
{
  "name": "Test User",
  "email": "test@example.com",
  "password": "password123"
}
```

**Bước 2: Copy token từ response**

**Bước 3: Set Authorization Header**
- Vào tab "Authorization"
- Chọn type: "Bearer Token"
- Paste token vào

**Bước 4: Test các API khác**

Ví dụ: Tạo trẻ
```
POST http://localhost:3000/api/children
Headers:
  Authorization: Bearer <your_token>
Body (JSON):
{
  "name": "Nguyễn Văn An",
  "age": 8
}
```

### 3. Environment Variables

Tạo environment trong Postman:
- `base_url`: `http://localhost:3000/api`
- `token`: (sẽ được set sau khi login)

## 📊 Database Schema

### Tables
- `parents` - Thông tin phụ huynh
- `children` - Thông tin trẻ
- `schedules` - Lịch học/chơi/ngủ
- `tasks` - Nhiệm vụ
- `points_history` - Lịch sử điểm
- `emotions` - Cảm xúc

Xem chi tiết trong file `backend/database.sql`

## 🎨 Tính năng chính

### Phụ huynh
- ✅ Đăng ký/Đăng nhập
- ✅ Quản lý thông tin trẻ
- ✅ Tạo lịch học/chơi/ngủ
- ✅ Tạo và theo dõi nhiệm vụ
- ✅ Xem báo cáo (điểm, cảm xúc, lịch)
- ✅ Duyệt nhiệm vụ hoàn thành

### Trẻ em
- ✅ Xem lịch hôm nay
- ✅ Xem danh sách nhiệm vụ
- ✅ Đánh dấu hoàn thành nhiệm vụ
- ✅ Ghi nhận cảm xúc
- ✅ Xem điểm thưởng
- ✅ Đổi thưởng bằng điểm

## 🛠️ Công nghệ sử dụng

### Backend
- Node.js + Express
- MySQL + Sequelize ORM
- JWT Authentication
- bcryptjs (password hashing)

### Frontend
- Flutter 3.x
- Provider (State Management)
- Dio (HTTP Client)
- SharedPreferences (Local Storage)
- Material Design 3

## 📝 Notes

- Backend mặc định chạy trên port 3000
- Database mặc định: `kidtime_db`
- JWT token hết hạn sau 7 ngày
- Password được hash bằng bcryptjs (10 rounds)

## 🐛 Troubleshooting

### Backend không kết nối được database
- Kiểm tra MySQL đã chạy chưa
- Kiểm tra thông tin trong `.env`
- Kiểm tra user MySQL có quyền tạo database

### Flutter không kết nối được API
- Kiểm tra backend đã chạy chưa
- Kiểm tra `baseUrl` trong `api_constants.dart`
- Cho Android Emulator: dùng `10.0.2.2` thay vì `localhost`
- Cho thiết bị thật: dùng IP máy tính, không dùng `localhost`

### Token expired
- Đăng nhập lại để lấy token mới

## 📄 License

MIT License

## 👨‍💻 Author

Senior Fullstack Engineer

---

**Happy Coding! 🚀**
