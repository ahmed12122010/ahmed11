# 📱 دليل بناء APK (تطبيق Android)

## ⚠️ متطلبات النظام

قبل ما تبدأ، لازم تكون مركب على جهازك:

### 1. Java Development Kit (JDK) 17
```bash
# تحقق إن Java مركبة
java -version
```

لو مش مركبة، حملها من: https://adoptium.net/

### 2. Android Studio
حمله من: https://developer.android.com/studio

### 3. Android SDK
هيتعمل تلقائياً مع Android Studio

---

## 🚀 خطوات بناء الـ APK

### الخطوة 1: Build المشروع

```bash
npm run build
```

### الخطوة 2: إضافة Android Platform (أول مرة بس)

```bash
npx cap add android
```

### الخطوة 3: Sync الملفات

```bash
npx cap sync android
```

### الخطوة 4: فتح Android Studio

```bash
npx cap open android
```

### الخطوة 5: بناء الـ APK

في Android Studio:
1. انتظر Gradle يخلص (شريط تحميل في الأسفل)
2. اذهب لـ **Build** → **Build Bundle(s) / APK(s)** → **Build APK(s)**
3. هتلاقي الـ APK في:
   ```
   android/app/build/outputs/apk/debug/app-debug.apk
   ```

---

## 📦 طريقة سريعة (Build Debug APK)

بعد ما تكون عملت الخطوات اللي فوق مرة واحدة:

```bash
# بناء APK مباشرة من Terminal
npm run build
npx cap sync android
cd android
./gradlew assembleDebug
```

هتلاقي الـ APK في:
```
android/app/build/outputs/apk/debug/app-debug.apk
```

---

## 🔧 تخصيص الـ APK

### تغيير اسم التطبيق
في `capacitor.config.ts`:
```typescript
appName: 'توكتوك أبو حمّاد',
```

### تغيير الـ Package Name
```typescript
appId: 'com.essadev.tuktukabuhammad',
```

### تغيير الأيقونة
1. حضّر صورة مقاس 1024x1024
2. روح على: https://icon.kitchen/
3. ارفع الصورة وحمل zip للأيقونات
4. فكّ الـ zip في `android/app/src/main/res/`

---

## 📝 ملاحظات مهمة

### 1. اتصال الإنترنت
التطبيق هيحتاج إنترنت عشان يشتغل (عشان الاتصال بـ Supabase)

### 2. التخزين المحلي (Local Storage)
Capacitor بيحتفظ بالـ Local Storage، فالـ Login هيفضل شغال بعد ما تسكر التطبيق

### 3. التحديثات
لو عدلت على الكود:
```bash
npm run build
npx cap sync android
```

---

## ❌ أخطاء شائعة

### 1. "Gradle sync failed"
**الحل:** افتح Android Studio وانتظر Gradle يخلص

### 2. "Could not find Java"
**الحل:** تأكد إن Java JDK 17 مركب ومتضاف في PATH

### 3. "SDK not found"
**الحل:** افتح Android Studio واعمل Setup للـ SDK

---

## 🎯 Release APK (للنشر على Play Store)

### 1. عمل Keystore (للتوقيع)
```bash
cd android
keytool -genkey -v -keystore my-release-key.keystore -alias my-key-alias -keyalg RSA -keysize 2048 -validity 10000
```

### 2. إعداد التوقيع
في `android/app/build.gradle`:
```gradle
android {
    signingConfigs {
        release {
            storeFile file("my-release-key.keystore")
            storePassword "password"
            keyAlias "my-key-alias"
            keyPassword "password"
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

### 3. بناء Release APK
```bash
./gradlew assembleRelease
```

هتلاقي الـ APK في:
```
android/app/build/outputs/apk/release/app-release.apk
```

---

## 📱 تثبيت الـ APK على الجوال

### طريقة 1: USB Debugging
1. فعّل USB Debugging في الجوال
2. وصّل الجوال بالكمبيوتر
3. في Android Studio اضغط Run

### طريقة 2: نقل الملف
1. انسخ الـ APK للجوال
2. ثبّته من File Manager
3. (لازم تفعل "Unknown Sources" في الإعدادات)

### طريقة 3: ADB
```bash
adb install android/app/build/outputs/apk/debug/app-debug.apk
```

---

## ✅ ملخص سريع

```bash
# كل مرة تعمل تعديل
npm run build
npx cap sync android

# بناء APK
cd android
./gradlew assembleDebug

# APK هنا 👇
android/app/build/outputs/apk/debug/app-debug.apk
```

---

## 🆘 مساعدة

لو فيه مشكلة في بناء الـ APK، ابعت:
1. رسالة الخطأ كاملة
2. نسخة من `npm run build`
3. صورة من Android Studio لو فيه error
