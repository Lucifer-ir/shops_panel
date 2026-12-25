# پنل مدیریت فروشگاه

اپلیکیشن چندسکویی مدیریت فروشگاه برای Android، Windows و Web با Flutter.

## اجرا

```bash
flutter pub get
flutter run -d chrome       # Web
flutter run -d windows      # Windows
flutter run                 # Android device/emulator
```

## Build

```bash
flutter build apk --release
flutter build appbundle --release
flutter build web --release
flutter build windows --release
```

## وضعیت اتصال

این نسخه شامل پوسته و ماژول‌های عملیاتی سمت کاربر با داده‌های نمونه و لایه repository است. برای اتصال قطعی به فروشگاه واقعی، آدرس API و قرارداد endpointهای بک‌اند باید در `lib/core/config/app_config.dart` تنظیم شوند. عملیات دمو به‌عنوان داده واقعی سرور نمایش داده نمی‌شوند.
