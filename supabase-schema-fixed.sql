-- ============================================================
-- توكتوك أبو حمّاد - FIXED Database Schema
-- Essa Development © 2024
-- 
-- CRITICAL FIXES APPLIED:
-- 1. Fixed RLS policies to allow proper profile access
-- 2. Added fallback for profile creation
-- 3. Fixed trigger timing issues
-- 4. Added better error handling
-- ============================================================

-- ============================================================
-- STEP 1: Enable required extensions
-- ============================================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================
-- STEP 2: Drop existing objects (clean slate)
-- ============================================================
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP TRIGGER IF EXISTS on_profile_created ON public.profiles;
DROP TRIGGER IF EXISTS update_profiles_updated_at ON public.profiles;
DROP TRIGGER IF EXISTS update_tuktuks_updated_at ON public.tuktuks;
DROP TRIGGER IF EXISTS update_rides_updated_at ON public.rides;

DROP FUNCTION IF EXISTS public.handle_new_user();
DROP FUNCTION IF EXISTS public.handle_new_driver();
DROP FUNCTION IF EXISTS public.update_updated_at();
DROP FUNCTION IF EXISTS public.get_user_role(UUID);
DROP FUNCTION IF EXISTS public.is_admin(UUID);

-- Drop tables (only if you want to start fresh - COMMENT OUT IN PRODUCTION)
-- DROP TABLE IF EXISTS public.rides CASCADE;
-- DROP TABLE IF EXISTS public.tuktuks CASCADE;
-- DROP TABLE IF EXISTS public.profiles CASCADE;

-- ============================================================
-- STEP 3: Create Profiles Table
-- ============================================================
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT NOT NULL DEFAULT 'مستخدم جديد',
  phone_number TEXT DEFAULT '',
  role TEXT NOT NULL DEFAULT 'client' CHECK (role IN ('client', 'driver', 'admin')),
  avatar_url TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE public.profiles IS 'User profiles linked to Supabase Auth';

-- ============================================================
-- STEP 4: Enable RLS on Profiles with FIXED Policies
-- ============================================================
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- POLICY FIX 1: Allow users to read their own profile
CREATE POLICY "Users can read own profile"
  ON public.profiles FOR SELECT
  USING (auth.uid() = id);

-- POLICY FIX 2: Allow users to update their own profile
CREATE POLICY "Users can update own profile"
  ON public.profiles FOR UPDATE
  USING (auth.uid() = id);

-- POLICY FIX 3: Allow authenticated users to insert (for trigger fallback)
CREATE POLICY "Authenticated users can insert profiles"
  ON public.profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

-- POLICY FIX 4: Allow service role and authenticated access during signup
CREATE POLICY "Enable read access for all authenticated users"
  ON public.profiles FOR SELECT
  TO authenticated
  USING (true);

-- POLICY FIX 5: Admin can do everything
CREATE POLICY "Admin full access"
  ON public.profiles FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- ============================================================
-- STEP 5: Create TukTuks Table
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

-- FIXED Policies for tuktuks
CREATE POLICY "Drivers can manage own tuktuk"
  ON public.tuktuks FOR ALL
  USING (auth.uid() = driver_id);

CREATE POLICY "Anyone can view active tuktuks"
  ON public.tuktuks FOR SELECT
  USING (status = 'active');

CREATE POLICY "Authenticated can read tuktuks"
  ON public.tuktuks FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Admin can manage all tuktuks"
  ON public.tuktuks FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- ============================================================
-- STEP 6: Create Rides Table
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

-- Enable RLS on rides
ALTER TABLE public.rides ENABLE ROW LEVEL SECURITY;

-- FIXED Policies for rides
CREATE POLICY "Clients can read own rides"
  ON public.rides FOR SELECT
  USING (auth.uid() = client_id);

CREATE POLICY "Drivers can read assigned rides"
  ON public.rides FOR SELECT
  USING (auth.uid() = driver_id);

CREATE POLICY "Clients can create rides"
  ON public.rides FOR INSERT
  WITH CHECK (auth.uid() = client_id);

CREATE POLICY "Drivers can update assigned rides"
  ON public.rides FOR UPDATE
  USING (auth.uid() = driver_id);

CREATE POLICY "Clients can update own rides"
  ON public.rides FOR UPDATE
  USING (auth.uid() = client_id);

CREATE POLICY "Drivers can read searching rides"
  ON public.rides FOR SELECT
  USING (status = 'searching');

CREATE POLICY "Authenticated can read rides"
  ON public.rides FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Admin can manage all rides"
  ON public.rides FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- ============================================================
-- STEP 7: FIXED Trigger Function - Auto-create Profile on Signup
-- ============================================================
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
DECLARE
  v_full_name TEXT;
  v_phone_number TEXT;
  v_role TEXT;
BEGIN
  -- Extract metadata with fallbacks
  v_full_name := COALESCE(NEW.raw_user_meta_data->>'full_name', 'مستخدم جديد');
  v_phone_number := COALESCE(NEW.raw_user_meta_data->>'phone_number', '');
  v_role := COALESCE(NEW.raw_user_meta_data->>'role', 'client');
  
  -- Log for debugging
  RAISE NOTICE 'Creating profile for user % with name: %, role: %', NEW.id, v_full_name, v_role;
  
  -- Insert profile
  INSERT INTO public.profiles (id, full_name, phone_number, role)
  VALUES (NEW.id, v_full_name, v_phone_number, v_role);
  
  RAISE NOTICE 'Profile created successfully for user %', NEW.id;
  
  RETURN NEW;
EXCEPTION
  WHEN OTHERS THEN
    RAISE NOTICE 'Error creating profile for user %: %', NEW.id, SQLERRM;
    -- Don't fail the auth signup if profile creation fails
    -- The app will handle this with fallback profile creation
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create trigger on auth.users
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ============================================================
-- STEP 8: Trigger Function - Auto-create TukTuk for Drivers
-- ============================================================
CREATE OR REPLACE FUNCTION public.handle_new_driver()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.role = 'driver' THEN
    INSERT INTO public.tuktuks (driver_id, tuktuk_plate_number, status)
    VALUES (NEW.id, 'TUK-' || SUBSTR(NEW.id::TEXT, 1, 6), 'inactive');
    
    RAISE NOTICE 'TukTuk created for driver %', NEW.id;
  END IF;
  RETURN NEW;
EXCEPTION
  WHEN OTHERS THEN
    RAISE NOTICE 'Error creating tuktuk for driver %: %', NEW.id, SQLERRM;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create trigger on profiles
CREATE TRIGGER on_profile_created
  AFTER INSERT ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_driver();

-- ============================================================
-- STEP 9: Trigger Function - Auto-update updated_at
-- ============================================================
CREATE OR REPLACE FUNCTION public.update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create triggers for updated_at
CREATE TRIGGER update_profiles_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();

CREATE TRIGGER update_tuktuks_updated_at
  BEFORE UPDATE ON public.tuktuks
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();

CREATE TRIGGER update_rides_updated_at
  BEFORE UPDATE ON public.rides
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();

-- ============================================================
-- STEP 10: Enable Realtime
-- ============================================================
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime'
  ) THEN
    CREATE PUBLICATION supabase_realtime;
  END IF;
END
$$;

-- Add tables to realtime
ALTER PUBLICATION supabase_realtime ADD TABLE public.rides;
ALTER PUBLICATION supabase_realtime ADD TABLE public.tuktuks;
ALTER PUBLICATION supabase_realtime ADD TABLE public.profiles;

-- ============================================================
-- STEP 11: Create Indexes
-- ============================================================
CREATE INDEX IF NOT EXISTS idx_rides_client_id ON public.rides(client_id);
CREATE INDEX IF NOT EXISTS idx_rides_driver_id ON public.rides(driver_id);
CREATE INDEX IF NOT EXISTS idx_rides_status ON public.rides(status);
CREATE INDEX IF NOT EXISTS idx_rides_created_at ON public.rides(created_at);
CREATE INDEX IF NOT EXISTS idx_tuktuks_driver_id ON public.tuktuks(driver_id);
CREATE INDEX IF NOT EXISTS idx_tuktuks_status ON public.tuktuks(status);
CREATE INDEX IF NOT EXISTS idx_profiles_role ON public.profiles(role);

-- ============================================================
-- STEP 12: Create Profile if Missing (Fallback Function)
-- ============================================================
CREATE OR REPLACE FUNCTION public.create_profile_if_missing(
  user_id UUID,
  user_full_name TEXT DEFAULT 'مستخدم جديد',
  user_phone TEXT DEFAULT '',
  user_role TEXT DEFAULT 'client'
)
RETURNS public.profiles AS $$
DECLARE
  new_profile public.profiles;
BEGIN
  -- Check if profile already exists
  SELECT * INTO new_profile FROM public.profiles WHERE id = user_id;
  
  IF FOUND THEN
    RETURN new_profile;
  END IF;
  
  -- Create profile if missing
  INSERT INTO public.profiles (id, full_name, phone_number, role)
  VALUES (user_id, user_full_name, user_phone, user_role)
  RETURNING * INTO new_profile;
  
  RAISE NOTICE 'Created missing profile for user %', user_id;
  
  RETURN new_profile;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================
-- DONE!
-- ============================================================
DO $$
BEGIN
  RAISE NOTICE '✅ FIXED Database schema created successfully!';
  RAISE NOTICE '📊 Tables: profiles, tuktuks, rides';
  RAISE NOTICE '🔒 FIXED RLS policies applied';
  RAISE NOTICE '⚡ Triggers with error handling';
  RAISE NOTICE '🔄 Realtime enabled';
END
$$;
