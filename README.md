# Demo Shopping Cart (Demo Giỏ Hàng)

> **🎉 UPDATED (March 3, 2026)**: Migration to Isar database complete with comprehensive documentation!
>
> **Start here**: [DOCUMENTATION_INDEX.md](DOCUMENTATION_INDEX.md) for navigation guide

Một ứng dụng Flutter minh họa việc triển khai chức năng giỏ hàng sử dụng **Clean Architecture** và **Riverpod** để quản lý trạng thái.

## 📱 Tính năng

- **Danh sách sản phẩm**: Xem danh sách các sản phẩm có sẵn với hình ảnh và giá cả.
- **Giỏ hàng**:
  - Thêm sản phẩm vào giỏ hàng.
  - Điều chỉnh số lượng (tăng/giảm).
  - Xóa sản phẩm khỏi giỏ hàng.
  - Xem tổng tiền và tổng số lượng sản phẩm.
- **Lưu trữ (Persistence)**: Dữ liệu giỏ hàng được lưu cục bộ sử dụng `shared_preferences`, giúp giữ lại các mặt hàng trong giỏ sau khi khởi động lại ứng dụng.

## 🏗 Kiến trúc (Architecture)

Dự án tuân theo các nguyên tắc của **Clean Architecture** để đảm bảo sự phân tách rõ ràng giữa các thành phần và dễ dàng bảo trì:

- **Presentation Layer** (`lib/presentation`): Chứa các thành phần Giao diện (Màn hình, Widget) và Quản lý trạng thái (Providers).
- **Domain Layer** (`lib/domain`): Chứa các Thực thể (Entities) và Logic nghiệp vụ. Lớp này độc lập hoàn toàn với các nguồn dữ liệu bên ngoài.
- **Data Layer** (`lib/data`): Xử lý việc lấy và lưu trữ dữ liệu (Repositories, Models, Datasources).

### 📂 Cấu trúc thư mục

```
lib/
├── core/                   # Các tiện ích và mixin dùng chung
├── data/
│   ├── datasources/        # Nguồn dữ liệu (ví dụ: Local Storage, API)
│   ├── models/             # Đối tượng chuyển đổi dữ liệu (DTOs)
│   └── repositories/       # Triển khai các repository của domain
├── domain/
│   └── entities/           # Các đối tượng nghiệp vụ cốt lõi
├── presentation/
│   ├── providers/          # Quản lý trạng thái (Riverpod Notifiers)
│   ├── screens/            # Các màn hình chính của ứng dụng
│   └── widgets/            # Các thành phần UI tái sử dụng
└── main.dart               # Điểm khởi chạy ứng dụng
```

## 🛠 Công nghệ sử dụng

- **Framework**: [Flutter](https://flutter.dev/)
- **Ngôn ngữ**: [Dart](https://dart.dev/)
- **Quản lý trạng thái**: [Riverpod](https://riverpod.dev/) (`flutter_riverpod`)
- **Lưu trữ cục bộ**: [Shared Preferences](https://pub.dev/packages/shared_preferences)
- **Phông chữ**: [Google Fonts](https://pub.dev/packages/google_fonts)

## 🚀 Hướng dẫn cài đặt

1.  **Sao chép kho lưu trữ (Clone repository)**:

    ```bash
    git clone <repository-url>
    ```

2.  **Cài đặt các gói phụ thuộc**:

    ```bash
    flutter pub get
    ```

3.  **Chạy ứng dụng**:
    ```bash
    flutter run
    ```
