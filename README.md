# 🛺 توكتوك أبو حمّاد | TukTuk Abu Hammad

A production-ready ride-hailing application for Tuk-Tuk transportation in Abu Hammad, Egypt.

**Developed by Essa Development**

---

## 🚀 Quick Setup Guide

### 1. Supabase Database Setup

Go to your Supabase project's **SQL Editor** and run the entire `supabase-schema.sql` file. This creates:
- `profiles` table with RLS policies
- `tuktuks` table for driver vehicles
- `rides` table with full status workflow
- Auto-creation triggers for profiles and tuktuks
- Realtime subscriptions

### 2. ⚠️ CRITICAL: Configure Supabase Auth Redirect URLs

To fix the "localhost:3000" redirect issue on mobile, you **MUST** configure these settings in your Supabase Dashboard:

#### Step A: Set Site URL
1. Go to **Authentication** → **URL Configuration**
2. Set **Site URL** to your production URL:
   ```
   https://tuktuk-abuhammad.netlify.app
   ```
   (Replace with your actual deployed URL)

#### Step B: Add Redirect URLs
In the same page, add these to **Redirect URLs**:
```
https://tuktuk-abuhammad.netlify.app
https://tuktuk-abuhammad.netlify.app/
https://tuktuk-abuhammad.vercel.app
https://tuktuk-abuhammad.vercel.app/
https://your-custom-domain.com
https://your-custom-domain.com/
```

> 💡 **Tip:** Add all possible URLs where your app might be hosted. Supabase needs these whitelisted to allow redirects.

#### Step C: Email Templates (Optional but Recommended)
1. Go to **Authentication** → **Email Templates**
2. For the **Confirm signup** template, you can customize the email body
3. The `{{ .ConfirmationURL }}` variable will automatically use your Site URL

### 3. Environment Variables

Create a `.env` file (already included) with:

```env
VITE_SUPABASE_URL=https://zqhpyiatkvwdwyrhakgh.supabase.co
VITE_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...

# 🔧 IMPORTANT: Set your production URL here
VITE_APP_URL=https://tuktuk-abuhammad.netlify.app
```

> ⚠️ **Replace `VITE_APP_URL`** with your actual deployed URL!

### 4. Deploy

Deploy to Netlify, Vercel, or any static hosting:

```bash
npm run build
# Upload the `dist` folder
```

---

## 📱 How Email Confirmation Works

1. User signs up with email/password
2. Supabase sends confirmation email with link pointing to `VITE_APP_URL`
3. User clicks link on mobile → Opens app in browser
4. App detects the `access_token` in URL hash
5. User is automatically logged in
6. URL is cleaned up

### Troubleshooting Mobile Redirects

| Issue | Solution |
|-------|----------|
| Redirects to localhost:3000 | Update **Site URL** in Supabase Dashboard |
| "Redirect URL not whitelisted" | Add your URL to **Redirect URLs** in Supabase |
| Confirmation link not working | Check email template uses `{{ .ConfirmationURL }}` |

---

## 🎨 Features

### Client Panel (راكب)
- 12 Abu Hammad locations
- Real-time ride tracking
- Fare calculator
- Rating system
- Ride history

### Driver Panel (سائق)
- Online/Offline toggle
- Incoming ride requests
- Trip progress management
- Daily earnings tracker

### Admin Dashboard (أدمن)
- User management
- Ride analytics
- Revenue tracking
- Tuktuk fleet overview

---

## 🔐 Security

- ✅ No hardcoded credentials
- ✅ Environment variables for all secrets
- ✅ Row Level Security (RLS) on all tables
- ✅ Role-based access control
- ✅ Secure auth flow with Supabase

---

## 📞 Support

For technical support, contact **Essa Development**.

---

*© 2024 Essa Development — أبو حمّاد، الشرقية، مصر 🇪🇬*
