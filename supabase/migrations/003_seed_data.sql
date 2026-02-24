-- ============================================
-- Healthcare SaaS - Sample Seed Data
-- Run this manually after setting up auth users
-- ============================================

-- Step 1: Create a sample clinic
INSERT INTO public.clinics (id, name, subscription_status)
VALUES (
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
    'City Health Clinic',
    'active'
);

-- Step 2: After creating users through Supabase Auth, update their profiles:
-- UPDATE public.profiles SET clinic_id = 'a1b2c3d4-e5f6-7890-abcd-ef1234567890', role = 'clinic_admin' WHERE email = 'admin@cityhealthclinic.com';
-- UPDATE public.profiles SET clinic_id = 'a1b2c3d4-e5f6-7890-abcd-ef1234567890', role = 'receptionist' WHERE email = 'reception@cityhealthclinic.com';
-- UPDATE public.profiles SET clinic_id = 'a1b2c3d4-e5f6-7890-abcd-ef1234567890', role = 'doctor' WHERE email = 'doctor@cityhealthclinic.com';

-- Step 3: Sample patients (requires clinic to exist first)
-- INSERT INTO public.patients (clinic_id, name, phone, dob) VALUES
--     ('a1b2c3d4-e5f6-7890-abcd-ef1234567890', 'John Smith', '+1234567890', '1985-03-15'),
--     ('a1b2c3d4-e5f6-7890-abcd-ef1234567890', 'Jane Doe', '+0987654321', '1992-07-22'),
--     ('a1b2c3d4-e5f6-7890-abcd-ef1234567890', 'Robert Wilson', '+1122334455', '1978-11-08');
