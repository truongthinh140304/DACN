# KidTime Backend API

Backend API cho ứng dụng KidTime - Quản lý thời gian cho trẻ em.

## Cài đặt

### Yêu cầu
- Node.js (v14 trở lên)
- MySQL (XAMPP hoặc MySQL Server)
- npm hoặc yarn

### Cài đặt với XAMPP (Khuyến nghị cho Windows)

**Xem hướng dẫn chi tiết:** [XAMPP_SETUP.md](./XAMPP_SETUP.md)

**Tóm tắt nhanh:**

1. Khởi động XAMPP và bật MySQL
2. Tạo database bằng phpMyAdmin hoặc import file `database.sql`
3. Tạo file `.env` trong thư mục `backend` với nội dung:
   ```env
   DB_HOST=localhost
   DB_PORT=3306
   DB_NAME=kidtime_db
   DB_USER=root
   DB_PASSWORD=
   JWT_SECRET=your_super_secret_jwt_key
   JWT_EXPIRES_IN=7d
   PORT=3000
   NODE_ENV=development
   ```
4. Cài đặt dependencies:
   ```bash
   npm install
   ```
5. Chạy seeding (tùy chọn):
   ```bash
   npm run seed
   ```
6. Khởi động server:
   ```bash
   npm run dev  # Development
   npm start    # Production
   ```

### Cài đặt với MySQL Server

1. Cài đặt dependencies:
```bash
npm install
```

2. Tạo file `.env` và cấu hình database

3. Tạo database:
```bash
mysql -u root -p < database.sql
```

4. Chạy seeding (tùy chọn):
```bash
npm run seed
```

5. Khởi động server:
```bash
npm run dev  # Development
npm start    # Production
```

## Cấu hình Database

### XAMPP (Windows)
- Host: `localhost`
- Port: `3306`
- User: `root`
- Password: (để trống nếu chưa đặt)

### MySQL Server
- Cấu hình theo setup của bạn

## API Endpoints

Xem file README.md ở thư mục gốc để biết chi tiết về API.

## Troubleshooting

Nếu gặp lỗi kết nối database, xem file [XAMPP_SETUP.md](./XAMPP_SETUP.md) để biết cách xử lý.

