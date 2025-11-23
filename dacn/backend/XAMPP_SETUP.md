# Hướng dẫn kết nối MySQL với XAMPP

## Bước 1: Khởi động XAMPP

1. Mở **XAMPP Control Panel**
2. Khởi động **Apache** (nếu cần) và **MySQL**
3. Đảm bảo MySQL đang chạy (nút Start chuyển sang Stop)

## Bước 2: Tạo Database

### Cách 1: Sử dụng phpMyAdmin (Khuyến nghị)

1. Mở trình duyệt và truy cập: `http://localhost/phpmyadmin`
2. Click vào tab **SQL** ở trên cùng
3. Copy toàn bộ nội dung file `database.sql` và paste vào ô SQL
4. Click **Go** (Chạy) để thực thi
5. Kiểm tra database `kidtime_db` đã được tạo với các bảng:
   - parents
   - children
   - schedules
   - tasks
   - points_history
   - emotions

### Cách 2: Sử dụng Command Line

1. Mở **Command Prompt** hoặc **PowerShell**
2. Di chuyển đến thư mục XAMPP MySQL:
   ```bash
   cd C:\xampp\mysql\bin
   ```
3. Đăng nhập MySQL:
   ```bash
   mysql.exe -u root -p
   ```
   (Nhấn Enter nếu không có password)
4. Chạy file SQL:
   ```sql
   source D:\DACN\dacn\backend\database.sql
   ```
   Hoặc copy nội dung file và paste vào MySQL console

### Cách 3: Import trực tiếp trong phpMyAdmin

1. Mở `http://localhost/phpmyadmin`
2. Click **New** (Tạo database mới) ở sidebar bên trái
3. Tên database: `kidtime_db`
4. Chọn **Collation**: `utf8mb4_unicode_ci`
5. Click **Create**
6. Chọn database `kidtime_db` vừa tạo
7. Click tab **Import** ở trên cùng
8. Click **Choose File** và chọn file `database.sql`
9. Click **Go** để import

## Bước 3: Cấu hình file .env

1. Trong thư mục `backend`, tạo file `.env` từ `.env.example`:
   ```bash
   copy .env.example .env
   ```
   (Hoặc copy thủ công trong Windows Explorer)

2. Mở file `.env` và cấu hình:

```env
# Database Configuration (XAMPP MySQL)
DB_HOST=localhost
DB_PORT=3306
DB_NAME=kidtime_db
DB_USER=root
DB_PASSWORD=

# JWT Configuration
JWT_SECRET=your_super_secret_jwt_key_change_this_in_production
JWT_EXPIRES_IN=7d

# Server Configuration
PORT=3000
NODE_ENV=development
```

**Lưu ý:**
- `DB_PASSWORD`: Để trống nếu XAMPP MySQL không có password (mặc định)
- Nếu bạn đã đặt password cho MySQL, nhập password vào đây
- `JWT_SECRET`: Nên đổi thành một chuỗi bí mật ngẫu nhiên

## Bước 4: Kiểm tra kết nối

1. Cài đặt dependencies (nếu chưa):
   ```bash
   cd backend
   npm install
   ```

2. Chạy server:
   ```bash
   npm run dev
   ```

3. Nếu kết nối thành công, bạn sẽ thấy:
   ```
   ✅ Database connection established successfully.
   Server is running on port 3000
   ```

4. Nếu có lỗi, kiểm tra:
   - MySQL đã khởi động chưa?
   - Database `kidtime_db` đã được tạo chưa?
   - Thông tin trong file `.env` có đúng không?
   - Port 3306 có bị chiếm bởi ứng dụng khác không?

## Bước 5: Seed dữ liệu mẫu (Tùy chọn)

Chạy lệnh để thêm dữ liệu mẫu:
```bash
npm run seed
```

Sau khi seed, bạn có thể đăng nhập với:
- Email: `parent1@example.com`
- Password: `password123`

## Troubleshooting

### Lỗi: "Access denied for user 'root'@'localhost'"

**Giải pháp:**
1. Kiểm tra password trong file `.env`
2. Hoặc reset password MySQL trong XAMPP:
   - Mở XAMPP Control Panel
   - Click **Config** bên cạnh MySQL
   - Chọn **my.ini**
   - Tìm dòng `skip-grant-tables` và bỏ comment (xóa `#`)
   - Restart MySQL
   - Đăng nhập MySQL và reset password

### Lỗi: "Can't connect to MySQL server"

**Giải pháp:**
1. Kiểm tra MySQL đã khởi động trong XAMPP chưa
2. Kiểm tra port 3306 có bị chiếm không:
   ```bash
   netstat -ano | findstr :3306
   ```
3. Thử đổi port trong XAMPP MySQL config nếu cần

### Lỗi: "Unknown database 'kidtime_db'"

**Giải pháp:**
1. Đảm bảo đã tạo database `kidtime_db`
2. Kiểm tra tên database trong file `.env` có đúng không
3. Tạo lại database bằng cách chạy file `database.sql`

### Lỗi: "Table doesn't exist"

**Giải pháp:**
1. Chạy lại file `database.sql` để tạo các bảng
2. Hoặc import lại database trong phpMyAdmin

## Kiểm tra Database trong phpMyAdmin

1. Truy cập `http://localhost/phpmyadmin`
2. Chọn database `kidtime_db` ở sidebar
3. Bạn sẽ thấy 6 bảng:
   - parents
   - children
   - schedules
   - tasks
   - points_history
   - emotions

## Cấu hình nâng cao

### Đổi port MySQL (nếu cần)

1. Mở XAMPP Control Panel
2. Click **Config** bên cạnh MySQL
3. Chọn **my.ini**
4. Tìm dòng `port=3306` và đổi thành port khác
5. Cập nhật `DB_PORT` trong file `.env`
6. Restart MySQL

### Đặt password cho MySQL

1. Mở Command Prompt
2. Di chuyển đến `C:\xampp\mysql\bin`
3. Chạy:
   ```bash
   mysql.exe -u root
   ```
4. Trong MySQL console:
   ```sql
   ALTER USER 'root'@'localhost' IDENTIFIED BY 'your_password';
   FLUSH PRIVILEGES;
   ```
5. Cập nhật `DB_PASSWORD` trong file `.env`

---

**Chúc bạn setup thành công! 🎉**

