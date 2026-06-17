# 📱 فاتورتي - دليل البناء والتثبيت

## متطلبات النظام
- Flutter SDK 3.x (أحدث إصدار مستقر)
- Android Studio أو VS Code
- JDK 17
- Android SDK (API 21 أو أعلى)

---

## 🚀 الخطوات الكاملة

### الخطوة 1: تثبيت Flutter
```bash
# تحميل Flutter من الموقع الرسمي
# https://flutter.dev/docs/get-started/install

# التحقق من التثبيت
flutter doctor
```

### الخطوة 2: نسخ مجلد المشروع
انقل مجلد `fatorati` إلى موقع مناسب على جهازك، مثلاً:
```
C:\Projects\fatorati     (Windows)
~/Projects/fatorati      (Mac/Linux)
```

### الخطوة 3: تحميل الخطوط العربية
المشروع يحتاج خط **Cairo** العربي. حمّله من Google Fonts:
```bash
# داخل مجلد المشروع
cd fatorati

# إنشاء مجلد الخطوط
mkdir -p assets/fonts

# حمّل خط Cairo من:
# https://fonts.google.com/specimen/Cairo
# وضع الملفات في assets/fonts/:
#   - Cairo-Regular.ttf
#   - Cairo-Bold.ttf  
#   - Cairo-SemiBold.ttf
```

### الخطوة 4: تثبيت الحزم
```bash
cd fatorati
flutter pub get
```

### الخطوة 5: بناء ملف APK

#### APK عادي (للتثبيت اليدوي):
```bash
flutter build apk --release
```
سيكون الملف في: `build/app/outputs/flutter-apk/app-release.apk`

#### APK لجميع المعماريات (أصغر حجماً):
```bash
flutter build apk --split-per-abi --release
```
ستجد 3 ملفات APK في: `build/app/outputs/flutter-apk/`
- `app-arm64-v8a-release.apk` (للهواتف الحديثة - الأفضل)
- `app-armeabi-v7a-release.apk` (للهواتف القديمة)
- `app-x86_64-release.apk`

---

## 📲 طريقة التثبيت على الهاتف

### الطريقة 1: نقل الملف يدوياً
1. انسخ ملف `app-release.apk` إلى هاتفك
2. افتح الملف من مدير الملفات
3. وافق على تثبيت التطبيقات من مصادر غير معروفة عند الطلب

### الطريقة 2: عبر USB مباشرة
```bash
# تفعيل وضع المطور على الهاتف أولاً
# ثم شغّل:
flutter install
```

---

## ⚙️ إعدادات مهمة قبل البناء

### تغيير اسم الحزمة (Package Name)
في ملف `android/app/build.gradle`:
```gradle
android {
    defaultConfig {
        applicationId "com.yourname.fatorati"  // غيّر هذا
        ...
    }
}
```

### إضافة keystore للتوقيع (للنشر على Play Store):
```bash
keytool -genkey -v -keystore fatorati.jks -keyalg RSA -keysize 2048 -validity 10000 -alias fatorati
```

---

## 🛠️ استكشاف الأخطاء

### مشكلة: `flutter pub get` يفشل
```bash
flutter clean
flutter pub cache repair
flutter pub get
```

### مشكلة: خطأ في Gradle
```bash
cd android
./gradlew clean
cd ..
flutter build apk --release
```

### مشكلة: خطأ في الخطوط
تأكد من وجود ملفات الخطوط في `assets/fonts/`

---

## 📁 هيكل المشروع
```
fatorati/
├── lib/
│   ├── main.dart                    # نقطة البداية
│   ├── theme/
│   │   └── app_theme.dart           # الألوان والتصميم
│   ├── models/
│   │   ├── project.dart             # نموذج المشروع
│   │   └── invoice.dart             # نموذج الفاتورة والأصناف
│   ├── providers/
│   │   ├── project_provider.dart    # إدارة حالة المشاريع
│   │   └── invoice_provider.dart   # إدارة حالة الفواتير
│   ├── services/
│   │   ├── database_service.dart   # قاعدة البيانات SQLite
│   │   └── pdf_service.dart        # توليد PDF
│   ├── utils/
│   │   └── arabic_number_words.dart # تحويل الأرقام لكلمات (تقطيط)
│   └── screens/
│       ├── splash_screen.dart
│       ├── home_screen.dart
│       ├── add_project_screen.dart
│       ├── project_dashboard_screen.dart
│       ├── invoice_editor_screen.dart
│       ├── invoice_preview_screen.dart
│       └── invoices_list_screen.dart
├── assets/
│   └── fonts/                      # خطوط Cairo العربية
├── android/                        # إعدادات Android
└── pubspec.yaml                    # تبعيات المشروع
```

---

## ✨ مميزات التطبيق
- ✅ إدارة متعددة المشاريع (المحلات)
- ✅ فاتورة بيع مع أصناف وكميات وأسعار
- ✅ سند قبض وسند صرف
- ✅ تحويل الأرقام لكلمات عربية (تقطيط) تلقائياً
- ✅ قالب ملوّن قابل للتخصيص (5 ألوان)
- ✅ تصدير PDF وطباعة مباشرة
- ✅ مشاركة عبر واتساب وأي تطبيق آخر
- ✅ قاعدة بيانات محلية (Offline-first)
- ✅ دعم كامل للغة العربية وRTL
