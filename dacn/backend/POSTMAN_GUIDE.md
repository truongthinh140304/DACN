# Hướng dẫn Test API với Postman

## 1. Setup Postman Environment

Tạo Environment mới trong Postman với các variables:
- `base_url`: `http://localhost:3000/api`
- `token`: (sẽ được set sau khi login)

## 2. Test Flow

### Bước 1: Đăng ký tài khoản

**Request:**
```
POST {{base_url}}/auth/register
Content-Type: application/json

{
  "name": "Nguyễn Văn A",
  "email": "parent1@example.com",
  "password": "password123"
}
```

**Response:**
```json
{
  "success": true,
  "message": "Registration successful",
  "data": {
    "parent": {
      "id": 1,
      "name": "Nguyễn Văn A",
      "email": "parent1@example.com"
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

**Action:** Copy token và lưu vào environment variable `token`

### Bước 2: Đăng nhập (nếu đã có tài khoản)

**Request:**
```
POST {{base_url}}/auth/login
Content-Type: application/json

{
  "email": "parent1@example.com",
  "password": "password123"
}
```

**Response:** Tương tự như đăng ký

### Bước 3: Set Authorization Header

Trong Postman, vào tab "Authorization":
- Type: Bearer Token
- Token: `{{token}}`

Hoặc thêm header thủ công:
```
Authorization: Bearer {{token}}
```

### Bước 4: Tạo trẻ

**Request:**
```
POST {{base_url}}/children
Authorization: Bearer {{token}}
Content-Type: application/json

{
  "name": "Nguyễn Văn An",
  "age": 8
}
```

**Response:**
```json
{
  "success": true,
  "message": "Child created successfully",
  "data": {
    "id": 1,
    "parent_id": 1,
    "name": "Nguyễn Văn An",
    "age": 8,
    "createdAt": "2024-01-01T00:00:00.000Z",
    "updatedAt": "2024-01-01T00:00:00.000Z"
  }
}
```

### Bước 5: Lấy danh sách trẻ

**Request:**
```
GET {{base_url}}/children/1
Authorization: Bearer {{token}}
```

### Bước 6: Tạo lịch

**Request:**
```
POST {{base_url}}/schedules
Authorization: Bearer {{token}}
Content-Type: application/json

{
  "child_id": 1,
  "type": "study",
  "start_time": "08:00:00",
  "end_time": "09:30:00",
  "date": "2024-01-01"
}
```

**Type values:** `study`, `play`, `sleep`, `meal`, `other`

### Bước 7: Tạo nhiệm vụ

**Request:**
```
POST {{base_url}}/tasks
Authorization: Bearer {{token}}
Content-Type: application/json

{
  "child_id": 1,
  "title": "Làm bài tập Toán",
  "description": "Hoàn thành 10 bài tập",
  "reward": 50
}
```

### Bước 8: Hoàn thành nhiệm vụ

**Request:**
```
PUT {{base_url}}/tasks/1/complete
Authorization: Bearer {{token}}
```

### Bước 9: Thêm điểm

**Request:**
```
POST {{base_url}}/points
Authorization: Bearer {{token}}
Content-Type: application/json

{
  "child_id": 1,
  "points": 20,
  "note": "Bonus: Ngoan ngoãn"
}
```

### Bước 10: Ghi nhận cảm xúc

**Request:**
```
POST {{base_url}}/emotions
Authorization: Bearer {{token}}
Content-Type: application/json

{
  "child_id": 1,
  "mood": "happy",
  "note": "Rất vui vì được đi chơi",
  "date": "2024-01-01"
}
```

**Mood values:** `happy`, `sad`, `angry`, `excited`, `calm`, `tired`, `anxious`

## 3. Test Cases

### Test Authentication
- ✅ Đăng ký với email hợp lệ
- ✅ Đăng ký với email đã tồn tại (should fail)
- ✅ Đăng nhập với thông tin đúng
- ✅ Đăng nhập với thông tin sai (should fail)
- ✅ Access protected route without token (should fail)
- ✅ Access protected route with invalid token (should fail)

### Test Children
- ✅ Tạo trẻ mới
- ✅ Lấy danh sách trẻ
- ✅ Lấy chi tiết trẻ
- ✅ Tạo trẻ với tuổi không hợp lệ (should fail)

### Test Schedules
- ✅ Tạo lịch mới
- ✅ Lấy lịch của trẻ
- ✅ Tạo lịch với type không hợp lệ (should fail)

### Test Tasks
- ✅ Tạo nhiệm vụ mới
- ✅ Lấy danh sách nhiệm vụ
- ✅ Hoàn thành nhiệm vụ
- ✅ Hoàn thành nhiệm vụ đã hoàn thành (should fail)

### Test Points
- ✅ Thêm điểm
- ✅ Trừ điểm (points âm)
- ✅ Lấy lịch sử điểm
- ✅ Tính tổng điểm đúng

### Test Emotions
- ✅ Ghi nhận cảm xúc
- ✅ Lấy lịch sử cảm xúc
- ✅ Ghi nhận với mood không hợp lệ (should fail)

## 4. Postman Collection

Bạn có thể export collection từ Postman để chia sẻ với team.

## 5. Troubleshooting

**401 Unauthorized:**
- Kiểm tra token có đúng không
- Kiểm tra token có hết hạn không (đăng nhập lại)

**404 Not Found:**
- Kiểm tra URL endpoint
- Kiểm tra ID có tồn tại không

**400 Bad Request:**
- Kiểm tra body request
- Kiểm tra validation rules

**500 Internal Server Error:**
- Kiểm tra database connection
- Kiểm tra server logs

