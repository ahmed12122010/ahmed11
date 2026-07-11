# 📊 Database Setup Guide for توكتوك أبو حمّاد

## 🎯 Where to Run the SQL

Follow these steps exactly:

### Step 1: Open Supabase Dashboard
1. Go to **https://app.supabase.com**
2. Sign in to your account
3. Click on your project: **TukTuk Abu Hammad**

### Step 2: Navigate to SQL Editor
1. Look at the **left sidebar**
2. Click on **"SQL Editor"** (icon looks like `>_`)
3. If you don't see it, the sidebar might be collapsed — click the hamburger menu (☰)

### Step 3: Create New Query
1. In the SQL Editor, click the **"New query"** button (top left)
2. Or click the **+** icon next to "SQL Editor" in the sidebar

### Step 4: Paste the SQL
1. **Copy the entire contents** of `supabase-schema.sql` file
2. **Paste** it into the SQL Editor text area
3. You should see all the SQL code with syntax highlighting

### Step 5: Run the SQL
1. Click the **"Run"** button (green button, top right)
2. Wait for it to complete (usually takes 2-5 seconds)
3. You should see a green success message at the bottom

### Step 6: Verify Tables Were Created
1. Go to **"Table Editor"** in the left sidebar
2. You should see 3 tables:
   - ✅ `profiles`
   - ✅ `rides`
   - ✅ `tuktuks`

### Step 7: Verify RLS is Enabled
1. Click on any table (e.g., `profiles`)
2. Click on **"Authentication"** or **"Policies"** tab
3. You should see RLS policies listed

---

## 🔧 Alternative: Using Supabase CLI (Advanced)

If you have the Supabase CLI installed:

```bash
# Link your project
supabase link --project-ref zqhpyiatkvwdwyrhakgh

# Run the migration
supabase db push
```

---

## ✅ What This SQL Creates

### Tables
| Table | Purpose |
|-------|---------|
| `profiles` | User profiles linked to auth.users |
| `tuktuks` | Driver vehicles with status |
| `rides` | Ride requests and tracking |

### Security (RLS)
- ✅ Row Level Security enabled on all tables
- ✅ Policies for clients, drivers, and admins
- ✅ Users can only access their own data

### Triggers (Auto-magic)
| Trigger | What it does |
|---------|--------------|
| `on_auth_user_created` | Auto-creates profile when user signs up |
| `on_profile_created` | Auto-creates TukTuk for new drivers |
| `update_*_updated_at` | Auto-updates timestamps on changes |

### Realtime
- ✅ Live updates for rides
- ✅ Live updates for tuktuk status
- ✅ Instant sync between client and driver

---

## 🚨 Troubleshooting

### "Relation already exists" Error
This means you already ran the SQL. It's safe to ignore — the script uses `IF NOT EXISTS`.

### Tables Not Showing
1. Refresh the page (F5)
2. Check if you're in the right project
3. Look under "public" schema

### RLS Not Working
1. Make sure you clicked "Enable RLS" toggle in Table Editor
2. Check that policies are listed under "Policies" tab

### Triggers Not Firing
1. Check if triggers exist: Go to Database → Triggers
2. Make sure the function `handle_new_user` exists

---

## 📝 Test the Setup

After running the SQL, test it:

1. **Create a test user** in Authentication → Users → Add user
2. **Check if profile was auto-created** in Table Editor → profiles
3. **Verify trigger worked** — you should see a new row in profiles table

---

## 🎥 Visual Steps

```
┌─────────────────────────────────────────────┐
│  Supabase Dashboard                         │
│                                             │
│  ☰  Project      🔍 Search                 │
│     ─────────────────────────               │
│     📊 Database                             │
│        ├── Tables      ← Check tables here │
│        └── Triggers   ← Verify triggers    │
│     🔐 Authentication                       │
│     📄 SQL Editor     ← CLICK HERE         │
│        ├── New query  ← Click this         │
│        └── History                        │
│                                             │
└─────────────────────────────────────────────┘
```

---

## 📞 Need Help?

If you get stuck:
1. Check Supabase status: https://status.supabase.com
2. Review the SQL error message carefully
3. Make sure you're using the correct project

**Developed by Essa Development**
