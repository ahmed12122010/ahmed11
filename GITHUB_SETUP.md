# 🚀 GitHub Actions Setup for Android APK Build

## ✅ What's Been Added

### Files Created:
- `.github/workflows/build-apk.yml` - GitHub Actions workflow
- `.github/workflows/README.md` - Workflow documentation
- `capacitor.config.ts` - Capacitor configuration
- `.gitignore` - Updated to ignore android/ios build directories

---

## 🔐 Step 1: Add GitHub Secrets

You MUST add these secrets to your GitHub repository:

1. Go to your repository on GitHub
2. Click **Settings** tab
3. In the left sidebar, click **Secrets and variables** → **Actions**
4. Click **New repository secret**
5. Add these secrets:

### Required Secrets:

```
Name: VITE_SUPABASE_URL
Value: https://jkbluyhlvghkqeozzttw.supabase.co
```

```
Name: VITE_SUPABASE_ANON_KEY
Value: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImprYmx1eWhsdmdoa3Flb3p6dHR3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODM3MzA0MDIsImV4cCI6MjA5OTMwNjQwMn0.ZCqhoKImJTR0TXIDs4ScrTc_UwYNUfcmCt4MNhya2Z8
```

```
Name: VITE_APP_URL
Value: https://your-domain.com
```

---

## 📤 Step 2: Push to GitHub

```bash
git add .
git commit -m "Add GitHub Actions workflow for APK build"
git push origin main
```

---

## ⏳ Step 3: Wait for Build

1. Go to **Actions** tab in your GitHub repo
2. You'll see "Build Android APK" workflow running
3. Wait 5-10 minutes for it to complete

---

## 📥 Step 4: Download APK

1. Click on the completed workflow run
2. Scroll down to **Artifacts** section
3. Click on `app-debug` to download
4. Unzip the file to get `app-debug.apk`

---

## 📱 Install on Android

1. Transfer the APK to your Android device
2. Enable "Install from Unknown Sources" in Settings
3. Tap the APK file to install

---

## 🔧 Manual Build (Optional)

If you want to build locally:

```bash
# Install dependencies
npm install

# Add Android platform
npx cap add android

# Build and sync
npm run build
npx cap sync android

# Build APK
cd android
./gradlew assembleDebug
```

---

## 🐛 Troubleshooting

### Build Fails?
- Check that all secrets are added correctly
- Check the Actions logs for specific errors
- Make sure your Supabase project is active

### APK Not Installing?
- Make sure "Unknown Sources" is enabled
- Try `assembleRelease` instead of `assembleDebug`

---

## 🎉 Success!

Once set up, every push to `main` branch will automatically build a new APK!
