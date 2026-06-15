# TayAI Flutter — README

## مشروع Flutter لتطبيق TayAI

نسخة Flutter من مشروع TayAI الذي كان مبنياً بـ React + TypeScript.

### هيكل المشروع

```
lib/
├── main.dart              ← Entry point
├── app.dart               ← Root widget + routing
├── core/
│   ├── theme/             ← Colors + ThemeData
│   ├── i18n/              ← Translations + AppState Provider
│   └── services/          ← Chat API service
├── widgets/
│   ├── layout/            ← AppLayout + Sidebar
│   └── modals/            ← Login + Rewards modals
└── screens/
    ├── splash/            ← Splash onboarding
    ├── dashboard/         ← Main dashboard
    ├── chat/              ← Chat screen
    ├── settings/          ← Settings
    ├── studio/            ← Image studio
    └── pro/               ← Pro/Pricing
```

### تشغيل المشروع

#### متطلبات
- Flutter SDK 3.x
- Android Studio / VS Code
- Android Emulator أو جهاز حقيقي

#### الخطوات

```bash
# 1. تثبيت الـ dependencies
flutter pub get

# 2. تحميل الخطوط
# ضع ملفات Outfit و Tajawal في assets/fonts/

# 3. تشغيل
flutter run

# 4. فحص الأخطاء
flutter analyze
```

### ⚠️ ملاحظة مهمة — API Server

في ملف `lib/core/services/chat_service.dart`، غيّر الـ `_baseUrl`:

```dart
// للـ Android Emulator:
static const String _baseUrl = 'http://10.0.2.2:3000';

// لجهاز حقيقي (ضع IP جهازك):
static const String _baseUrl = 'http://192.168.x.x:3000';
```

### الخطوط المطلوبة

ضع ملفات الخطوط في `assets/fonts/`:
- `Outfit-Light.ttf`, `Outfit-Regular.ttf`, `Outfit-Medium.ttf`, `Outfit-SemiBold.ttf`, `Outfit-Bold.ttf`
- `Tajawal-Light.ttf`, `Tajawal-Regular.ttf`, `Tajawal-Medium.ttf`, `Tajawal-Bold.ttf`

يمكن تحميلها من Google Fonts:
- https://fonts.google.com/specimen/Outfit
- https://fonts.google.com/specimen/Tajawal
