# Vibe-Tram-Music-Mobile

Ứng dụng Flutter độc lập của Vibe Trạm.

## Điều hướng đã khai báo

- Bottom navigation: Trang chủ, Thư viện, Khám phá, Cá nhân.
- Ngoài bottom navigation: Playlist, trình phát, nghệ sĩ, thiết lập tài khoản,
  thông tin cá nhân, đổi mật khẩu, liên kết mạng xã hội, gói đăng ký, hẹn giờ tắt,
  chất lượng âm thanh và đăng nhập.

Các màn hình hiện là placeholder có thể thay trực tiếp bằng code giao diện mà
không cần đổi lại sơ đồ route.

## Chạy project

```bash
flutter create . --project-name vibe_tram --platforms android,ios,web
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

`10.0.2.2` là localhost của máy host nhìn từ Android Emulator. Với thiết bị thật,
đổi thành IP LAN của máy chạy Laravel.
