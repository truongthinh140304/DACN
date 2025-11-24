# Hướng dẫn cấu hình cho thiết bị thật (Physical Device)

## Vấn đề
Khi chạy app trên điện thoại thật, app không thể kết nối với backend server vì đang dùng `localhost` (chỉ hoạt động trên emulator/simulator).

## Giải pháp

### Bước 1: Tìm IP của máy tính

#### Windows:
```powershell
ipconfig
```
Tìm dòng **IPv4 Address** (thường là `192.168.x.x` hoặc `10.0.x.x`)

#### Mac/Linux:
```bash
ifconfig
# hoặc
ip addr
```
Tìm dòng **inet** (thường là `192.168.x.x`)

**Lưu ý:** Chọn IP của card mạng đang kết nối với cùng WiFi mà điện thoại đang dùng.

### Bước 2: Cấu hình IP trong code

Mở file `lib/core/constants/api_constants.dart` và tìm dòng:
```dart
static const String _defaultPhysicalDeviceIp = '192.168.1.22'; // CHANGE THIS TO YOUR IP!
```

Thay `192.168.1.22` bằng IP của máy tính bạn (ví dụ: `192.168.1.100`)

### Bước 3: Đảm bảo backend server đang chạy

```bash
cd backend
npm run dev
```

Server phải chạy trên port 3000 và có thể truy cập từ mạng local.

### Bước 4: Kiểm tra Firewall

Đảm bảo Windows Firewall cho phép kết nối đến port 3000:
- Mở Windows Defender Firewall
- Cho phép Node.js qua firewall
- Hoặc tạm thời tắt firewall để test

### Bước 5: Test kết nối

1. Đảm bảo điện thoại và máy tính cùng một mạng WiFi
2. Trên điện thoại, mở trình duyệt và truy cập: `http://YOUR_IP:3000/api/auth/login`
3. Nếu thấy response (có thể là lỗi 400/401), nghĩa là kết nối thành công!

## Các IP mặc định theo platform

- **Android Emulator**: `10.0.2.2` (tự động)
- **iOS Simulator**: `localhost` (tự động)  
- **Physical Device**: Cần cấu hình IP máy tính (theo hướng dẫn trên)

## Troubleshooting

### Lỗi: "Connection refused" hoặc "Network error"
- Kiểm tra backend server có đang chạy không
- Kiểm tra IP có đúng không
- Kiểm tra điện thoại và máy tính có cùng WiFi không
- Kiểm tra firewall

### Lỗi: "Timeout"
- Kiểm tra backend server có đang chạy không
- Thử tăng timeout trong `api_service.dart`

### Vẫn không kết nối được
1. Thử ping IP từ điện thoại (dùng app network tools)
2. Kiểm tra backend có bind đúng interface không (nên bind `0.0.0.0` thay vì `localhost`)
3. Kiểm tra router có block local network không

## Cấu hình backend để chấp nhận kết nối từ mạng local

Đảm bảo backend server bind trên `0.0.0.0` thay vì `127.0.0.1`:

Trong `backend/src/app.js`, kiểm tra:
```javascript
app.listen(PORT, '0.0.0.0', () => {
  console.log(`🚀 Server is running on http://0.0.0.0:${PORT}`);
});
```

Hoặc đơn giản:
```javascript
app.listen(PORT, () => {
  console.log(`🚀 Server is running on http://localhost:${PORT}`);
});
```

Node.js mặc định sẽ bind trên `0.0.0.0` nếu không chỉ định.

