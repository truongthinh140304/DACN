# Hướng dẫn nhanh - Kết nối XAMPP MySQL

## Bước 1: Khởi động XAMPP
1. Mở **XAMPP Control Panel**
2. Click **Start** cho **MySQL**

## Bước 2: Tạo Database
Mở trình duyệt: `http://localhost/phpmyadmin`

**Cách 1: Import SQL file**
1. Click tab **SQL**
2. Mở file `database.sql` trong thư mục `backend`
3. Copy toàn bộ nội dung và paste vào ô SQL
4. Click **Go**

**Cách 2: Import file**
1. Click tab **Import**
2. Chọn file `backend/database.sql`
3. Click **Go**

## Bước 3: Tạo file .env

Trong thư mục `backend`, tạo file `.env` với nội dung sau:

```env
DB_HOST=localhost
DB_PORT=3306
DB_NAME=kidtime_db
DB_USER=root
DB_PASSWORD=

JWT_SECRET=your_super_secret_jwt_key_change_this
JWT_EXPIRES_IN=7d

PORT=3000
NODE_ENV=development
```

**Lưu ý:** 
- `DB_PASSWORD` để trống nếu XAMPP MySQL chưa đặt password
- Nếu đã đặt password, nhập password vào `DB_PASSWORD`

## Bước 4: Cài đặt và chạy

```bash
cd backend
npm install
npm run seed    # Tùy chọn: thêm dữ liệu mẫu
npm run dev     # Chạy server
```

## Kiểm tra kết nối

Nếu thấy dòng này là thành công:
```
✅ Database connection established successfully.
Server is running on port 3000
```

## Tài khoản demo (sau khi seed)
- Email: `parent1@example.com`
- Password: `password123`

---

**Xem hướng dẫn chi tiết:** [XAMPP_SETUP.md](./XAMPP_SETUP.md)

