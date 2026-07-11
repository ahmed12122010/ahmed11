# 📱 جاهز لبناء APK!

## ✅ تم إضافة Capacitor

### الملفات الجديدة:
- `capacitor.config.ts` - إعدادات التطبيق
- `APK_BUILD_GUIDE.md` - دليل البناء

### السكربتات الجديدة في `package.json`:
```bash
npm run build:apk    # بناء APK مباشرة
npm run cap:sync     # sync الملفات
npm run cap:open-android  # فتح Android Studio
```

---

## 🚀 خطوات بناء APK

### المتطلبات (لازم تكون مركبها):
1. ✅ Java JDK 17 - https://adoptium.net/
2. ✅ Android Studio - https://developer.android.com/studio

---

### ⚡ بناء سريع (بعد أول مرة):

```bash
# 1. Build
npm run build

# 2. إضافة Android (أول مرة بس)
npx cap add android

# 3. Sync
npx cap sync android

# 4. بناء APK
cd android
./gradlew assembleDebug

# ✅ الـ APK هنا:
# android/app/build/outputs/apk/debug/app-debug.apk
```

---

### 🎯 أو استخدم Android Studio:

```bash
npm run build
npx cap sync android
npx cap open android
```

في Android Studio:
1. انتظر Gradle يخلص
2. **Build** → **Build Bundle(s) / APK(s)** → **Build APK(s)**

---

## 📱 معلومات التطبيق

| الإعداد | القيمة |
|---------|--------|
| **الاسم** | توكتوك أبو حمّاد |
| **Package** | com.essadev.tuktukabuhammad |
| **الإصدار** | 0.0.0 |

---

## 🔧 تخصيص الأيقونة

1. روح على: https://icon.kitchen/
2. ارفع صورة (1024x1024)
3. حمل الـ zip
4. فكّه في `android/app/src/main/res/`

---

## ⚠️ مهم جداً

التطبيق هيحتاج:
1. ✅ **إنترنت** (عشان الاتصال بـ Supabase)
2. ✅ **تشغيل الـ SQL** في Supabase الأول
3. ✅ **تعطيل Confirm Email** (لو مش عايز تأكيد إيميل)

---

## 🆘 لو فيه مشكلة

ابعتلي:
1. رسالة الخطأ
2. `java -version`
3. صورة من Android Studio

**جاهز للبناء! 🎉**
