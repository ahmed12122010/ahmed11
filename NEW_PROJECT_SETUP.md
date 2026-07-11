# 🆕 إعداد المشروع الجديد على Supabase

## ✅ تم تحديث الربط

### البيانات الجديدة:
- **Project URL:** `https://jkbluyhlvghkqeozzttw.supabase.co`
- **Project ID:** `jkbluyhlvghkqeozzttw`
- **Status:** ✅ متصل

---

## ⚠️ خطوات مهمة لازم تعملها

### الخطوة 1: إعداد قاعدة البيانات

1. روح على: https://app.supabase.com/project/jkbluyhlvghkqeozzttw
2. افتح **SQL Editor** ← **New Query**
3. الصق ملف `new-project-setup.sql` (اللي انشأته دلوقتي)
4. اضغط **Run**

### الخطوة 2: إعداد Auth URLs

1. في Supabase، روح على: **Authentication** ← **URL Configuration**
2. حط في **Site URL:**
   ```
   https://tuktuk-abuhammad.netlify.app
   ```
3. حط في **Redirect URLs:**
   ```
   https://tuktuk-abuhammad.netlify.app
   https://tuktuk-abuhammad.netlify.app/auth/callback
   ```

### الخطوة 3: تفعيل Email Confirmation (اختياري)

لو مش عايز تأكيد إيميل:
1. **Authentication** ← **Providers** ← **Email**
2. شيل علامة **Confirm email**

### الخطوة 4: Deploy

```bash
npm run build
# deploy dist folder to Netlify
```

---

## 🔍 للتأكد من إن كل حاجة شغالة

افتح الـ Console في المتصفح (F12) وهتلاقي:
```
🔧 Supabase Config:
  Project: ✅ NEW PROJECT (jkbluyhlvghkqeozzttw)
  URL: ✅ Connected
  Anon Key: ✅ Set
✅ Supabase connected successfully to NEW PROJECT
```

---

## 📋 Checklist

- [ ] SQL Schema متشغل في المشروع الجديد
- [ ] Auth URLs مظبوطة في Supabase
- [ ] Email Confirmation مفعل/مقفول حسب رغبتك
- [ ] Build و Deploy تمام

**لما تخلص الخطوات دي، التطبيق هيكون جاهز للاستخدام على المشروع الجديد! 🎉**
