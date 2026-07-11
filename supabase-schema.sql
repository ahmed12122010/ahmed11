-- ============================================================
-- توكتوك أبو حمّاد - Complete Database Schema
-- Essa Development © 2024
-- 
-- HOW TO RUN THIS:
-- 1. Go to https://app.supabase.com
-- 2. Select your project
-- 3. Click "SQL Editor" in the left sidebar
-- 4. Click "New query"
-- 5. Paste this entire file
-- 6. Click "Run"
-- ============================================================

-- ============================================================
-- STEP 1: Enable required extensions
-- ============================================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================
-- STEP 2: Create Profiles Table
-- Linked to auth.users via foreign key
-- ============================================================
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT NOT NULL,
  phone_number TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'client' CHECK (role IN ('client', 'driver', 'admin')),
  avatar_url TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Add comment for documentation
COMMENT ON TABLE public.profiles IS 'User profiles linked to Supabase Auth';
COMMENT ON COLUMN public.profiles.role IS 'User role: client, driver, or admin';

-- ============================================================
-- STEP 3: Enable RLS on Profiles
-- ============================================================
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Policy: Users can view their own profile
CREATE POLICY "Users can view their own profile"
  ON public.profiles FOR SELECT
  USING (auth.uid() = id);

-- Policy: Users can update their own profile
CREATE POLICY "Users can update their own profile"
  ON public.profiles FOR UPDATE
  USING (auth.uid() = id);

-- Policy: Allow insert for authenticated users (needed for trigger)
CREATE POLICY "Allow insert for authenticated users"
  ON public.profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

-- Policy: Admin can view all profiles
CREATE POLICY "Admin can view all profiles"
  ON public.profiles FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- ============================================================
-- STEP 4: Create TukTuks Table
-- ============================================================
CREATE TABLE IF NOT EXISTS public.tuktuks (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  driver_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  tuktuk_plate_number TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'inactive' CHECK (status IN ('active', 'inactive')),
  current_lat DOUBLE PRECISION,
  current_lng DOUBLE PRECISION,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE public.tuktuks IS 'TukTuk vehicles registered by drivers';

-- Enable RLS on tuktuks
ALTER TABLE public.tuktuks ENABLE ROW LEVEL SECURITY;

-- Policy: Drivers can manage their own tuktuk
CREATE POLICY "Drivers can manage their own tuktuk"
  ON public.tuktuks FOR ALL
  USING (auth.uid() = driver_id);

-- Policy: Anyone can view active tuktuks
CREATE POLICY "Anyone can view active tuktuks"
  ON public.tuktuks FOR SELECT
  USING (status = 'active');

-- Policy: Admin can view all tuktuks
CREATE POLICY "Admin can view all tuktuks"
  ON public.tuktuks FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- ============================================================
-- STEP 5: Create Rides Table
-- ============================================================
CREATE TABLE IF NOT EXISTS public.rides (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  client_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  driver_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  pickup_location_name TEXT NOT NULL,
  dropoff_location_name TEXT NOT NULL,
  pickup_lat DOUBLE PRECISION,
  pickup_lng DOUBLE PRECISION,
  dropoff_lat DOUBLE PRECISION,
  dropoff_lng DOUBLE PRECISION,
  status TEXT NOT NULL DEFAULT 'searching' CHECK (
    status IN ('searching', 'accepted', 'arrived', 'ongoing', 'completed', 'cancelled')
  ),
  fare NUMERIC(10, 2),
  distance_km NUMERIC(5, 2),
  rating INTEGER CHECK (rating >= 1 AND rating <= 5),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE public.rides IS 'Ride requests and their status';
COMMENT ON COLUMN public.rides.status IS 'Ride status: searching, accepted, arrived, ongoing, completed, cancelled';

-- Enable RLS on rides
ALTER TABLE public.rides ENABLE ROW LEVEL SECURITY;

-- Policy: Clients can view their own rides
CREATE POLICY "Clients can view their own rides"
  ON public.rides FOR SELECT
  USING (auth.uid() = client_id);

-- Policy: Drivers can view assigned rides
CREATE POLICY "Drivers can view assigned rides"
  ON public.rides FOR SELECT
  USING (auth.uid() = driver_id);

-- Policy: Clients can create rides
CREATE POLICY "Clients can create rides"
  ON public.rides FOR INSERT
  WITH CHECK (auth.uid() = client_id);

-- Policy: Drivers can update assigned rides
CREATE POLICY "Drivers can update assigned rides"
  ON public.rides FOR UPDATE
  USING (auth.uid() = driver_id);

-- Policy: Clients can update own rides (for cancellations)
CREATE POLICY "Clients can update own rides"
  ON public.rides FOR UPDATE
  USING (auth.uid() = client_id);

-- Policy: Drivers can view searching rides (to accept them)
CREATE POLICY "Drivers can view searching rides"
  ON public.rides FOR SELECT
  USING (status = 'searching');

-- Policy: Admin can view all rides
CREATE POLICY "Admin can view all rides"
  ON public.rides FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- ============================================================
-- STEP 6: Create Trigger Function - Auto-create Profile on Signup
-- ============================================================
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name, phone_number, role)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'full_name', 'مستخدم جديد'),
    COALESCE(NEW.raw_user_meta_data->>'phone_number', ''),
    COALESCE(NEW.raw_user_meta_data->>'role', 'client')
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Drop trigger if exists to avoid errors on re-run
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

-- Create trigger that runs after user is created
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

COMMENT ON FUNCTION public.handle_new_user() IS 'Automatically creates a profile when a new user signs up';

-- ============================================================
-- STEP 7: Create Trigger Function - Auto-create TukTuk for Drivers
-- ============================================================
CREATE OR REPLACE FUNCTION public.handle_new_driver()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.role = 'driver' THEN
    INSERT INTO public.tuktuks (driver_id, tuktuk_plate_number, status)
    VALUES (NEW.id, 'TUK-' || SUBSTR(NEW.id::TEXT, 1, 6), 'inactive');
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Drop trigger if exists
DROP TRIGGER IF EXISTS on_profile_created ON public.profiles;

-- Create trigger that runs after profile is created
CREATE TRIGGER on_profile_created
  AFTER INSERT ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_driver();

COMMENT ON FUNCTION public.handle_new_driver() IS 'Automatically creates a TukTuk entry when a driver profile is created';

-- ============================================================
-- STEP 8: Create Trigger Function - Auto-update updated_at
-- ============================================================
CREATE OR REPLACE FUNCTION public.update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create triggers for updated_at on all tables
DROP TRIGGER IF EXISTS update_profiles_updated_at ON public.profiles;
CREATE TRIGGER update_profiles_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();

DROP TRIGGER IF EXISTS update_tuktuks_updated_at ON public.tuktuks;
CREATE TRIGGER update_tuktuks_updated_at
  BEFORE UPDATE ON public.tuktuks
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();

DROP TRIGGER IF EXISTS update_rides_updated_at ON public.rides;
CREATE TRIGGER update_rides_updated_at
  BEFORE UPDATE ON public.rides
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();

-- ============================================================
-- STEP 9: Enable Realtime for Live Updates
-- ============================================================
-- First, check if the publication exists and create if not
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime'
  ) THEN
    CREATE PUBLICATION supabase_realtime;
  END IF;
END
$$;

-- Add tables to realtime publication
ALTER PUBLICATION supabase_realtime ADD TABLE public.rides;
ALTER PUBLICATION supabase_realtime ADD TABLE public.tuktuks;
ALTER PUBLICATION supabase_realtime ADD TABLE public.profiles;

-- ============================================================
-- STEP 10: Create Helper Functions
-- ============================================================

-- Function to get current user role
CREATE OR REPLACE FUNCTION public.get_user_role(user_id UUID)
RETURNS TEXT AS $$
BEGIN
  RETURN (
    SELECT role FROM public.profiles WHERE id = user_id
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to check if user is admin
CREATE OR REPLACE FUNCTION public.is_admin(user_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM public.profiles WHERE id = user_id AND role = 'admin'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================
-- STEP 11: Create Indexes for Performance
-- ============================================================
CREATE INDEX IF NOT EXISTS idx_rides_client_id ON public.rides(client_id);
CREATE INDEX IF NOT EXISTS idx_rides_driver_id ON public.rides(driver_id);
CREATE INDEX IF NOT EXISTS idx_rides_status ON public.rides(status);
CREATE INDEX IF NOT EXISTS idx_rides_created_at ON public.rides(created_at);
CREATE INDEX IF NOT EXISTS idx_tuktuks_driver_id ON public.tuktuks(driver_id);
CREATE INDEX IF NOT EXISTS idx_tuktuks_status ON public.tuktuks(status);
CREATE INDEX IF NOT EXISTS idx_profiles_role ON public.profiles(role);

-- ============================================================
-- DONE! Verify everything was created
-- ============================================================
DO $$
BEGIN
  RAISE NOTICE '✅ Database schema created successfully!';
  RAISE NOTICE '📊 Tables created: profiles, tuktuks, rides';
  RAISE NOTICE '🔒 RLS enabled on all tables';
  RAISE NOTICE '⚡ Triggers created for auto-profile and auto-tuktuk';
  RAISE NOTICE '🔄 Realtime enabled for live updates';
END
$$;
