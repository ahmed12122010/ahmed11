# 🔧 دليل التحقق من المشاكل

## ✅ تم تحديث الكود

### التغييرات اللي اتعملت:
1. **AuthContext أبسط** - error handling أوضح
2. **Error Banner في الـ AuthScreen** - بيظهر الأخطاء بوضوح
3. **Console Logging** - كل خطوة بتتطبع في الـ Console

---

## 🔍 عشان تعرف المشكلة فين

### افتح Browser Console (F12)

لازم تشوف الرسائل دي:

```
🚀 App starting...
ℹ️ No existing session
```

لو فيه error، هيظهر بالشكل ده:
```
❌ Session error: [رسالة الخطأ]
```

---

## 🧪 اختبر الـ Signup

### الخطوة 1: افتح Console
اضغط **F12** → تبويبة **Console**

### الخطوة 2: اعمل Signup
ادخل بيانات وحاول تعمل حساب

### الخطوة 3: شوف الـ Logs
لازم تشوف:
```
📝 Creating account: [email]
✅ Account created: [user-id]
🔍 Loading profile for: [user-id]
✅ Profile loaded: [profile-data]
```

لو شفت ❌، اعمل copy للـ error وابعتهولي

---

## ❌ الأخطاء الشائعة

### 1. "Failed to fetch" أو "Network Error"
**المشكلة:** الـ URL غلط أو مشروع Supabase مقفول
**الحل:** تأكد من الـ URL في ملف `.env`

### 2. "User already registered"
**المشكلة:** الإيميل مستخدم قبل كده
**الحل:** استخدم إيميل مختلف أو اعمل login

### 3. "Password should be at least 6 characters"
**المشكلة:** الباسورد قصير
**الحل:** خليه 6 حروف أو أكتر

### 4. "relation 'profiles' does not exist"
**المشكلة:** جدول profiles مش موجود في قاعدة البيانات
**الحل:** شغل SQL schema في Supabase

---

## 📋 Checklist للتأكد

- [ ] الـ URL صحيح: `https://jkbluyhlvghkqeozzttw.supabase.co`
- [ ] الـ Anon Key صحيح وكامل
- [ ] SQL schema متشغل في المشروع الجديد
- [ ] RLS policies مفعلة
- [ ] Trigger موجود (handle_new_user)

---

## 🆘 لو لسه مش شغال

ابعتلي:
1. Screenshots من الـ Console (F12)
2. نسخة من ملف `.env` (خبي الـ Anon Key)
3. الـ URL اللي التطبيق شغال عليه
