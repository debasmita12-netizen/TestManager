-- ============================================
-- Healthcare SaaS - Row Level Security Policies
-- ============================================

-- Enable RLS on all tables
ALTER TABLE public.clinics ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.patients ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.appointments ENABLE ROW LEVEL SECURITY;

-- ============================================
-- CLINICS policies
-- ============================================

-- Super admins can see all clinics
CREATE POLICY "super_admin_read_all_clinics" ON public.clinics
    FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM public.profiles
            WHERE profiles.id = auth.uid()
            AND profiles.role = 'super_admin'
        )
    );

-- Users can see their own clinic
CREATE POLICY "users_read_own_clinic" ON public.clinics
    FOR SELECT
    USING (
        id IN (
            SELECT clinic_id FROM public.profiles
            WHERE profiles.id = auth.uid()
        )
    );

-- Super admins can manage clinics
CREATE POLICY "super_admin_manage_clinics" ON public.clinics
    FOR ALL
    USING (
        EXISTS (
            SELECT 1 FROM public.profiles
            WHERE profiles.id = auth.uid()
            AND profiles.role = 'super_admin'
        )
    );

-- ============================================
-- PROFILES policies
-- ============================================

-- Users can read their own profile
CREATE POLICY "users_read_own_profile" ON public.profiles
    FOR SELECT
    USING (id = auth.uid());

-- Users can read profiles in their clinic (for doctor lists etc.)
CREATE POLICY "users_read_clinic_profiles" ON public.profiles
    FOR SELECT
    USING (
        clinic_id IN (
            SELECT clinic_id FROM public.profiles
            WHERE profiles.id = auth.uid()
        )
    );

-- Super admins can read all profiles
CREATE POLICY "super_admin_read_all_profiles" ON public.profiles
    FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM public.profiles
            WHERE profiles.id = auth.uid()
            AND profiles.role = 'super_admin'
        )
    );

-- Users can update their own profile
CREATE POLICY "users_update_own_profile" ON public.profiles
    FOR UPDATE
    USING (id = auth.uid());

-- Clinic admins can update profiles in their clinic
CREATE POLICY "clinic_admin_update_profiles" ON public.profiles
    FOR UPDATE
    USING (
        EXISTS (
            SELECT 1 FROM public.profiles AS admin_profile
            WHERE admin_profile.id = auth.uid()
            AND admin_profile.role = 'clinic_admin'
            AND admin_profile.clinic_id = profiles.clinic_id
        )
    );

-- ============================================
-- PATIENTS policies
-- ============================================

-- Users can read patients in their clinic
CREATE POLICY "users_read_clinic_patients" ON public.patients
    FOR SELECT
    USING (
        clinic_id IN (
            SELECT clinic_id FROM public.profiles
            WHERE profiles.id = auth.uid()
        )
    );

-- Receptionists and clinic admins can insert patients
CREATE POLICY "staff_insert_patients" ON public.patients
    FOR INSERT
    WITH CHECK (
        clinic_id IN (
            SELECT clinic_id FROM public.profiles
            WHERE profiles.id = auth.uid()
            AND profiles.role IN ('receptionist', 'clinic_admin')
        )
    );

-- Receptionists and clinic admins can update patients
CREATE POLICY "staff_update_patients" ON public.patients
    FOR UPDATE
    USING (
        clinic_id IN (
            SELECT clinic_id FROM public.profiles
            WHERE profiles.id = auth.uid()
            AND profiles.role IN ('receptionist', 'clinic_admin')
        )
    );

-- Super admins can do everything with patients
CREATE POLICY "super_admin_manage_patients" ON public.patients
    FOR ALL
    USING (
        EXISTS (
            SELECT 1 FROM public.profiles
            WHERE profiles.id = auth.uid()
            AND profiles.role = 'super_admin'
        )
    );

-- ============================================
-- APPOINTMENTS policies
-- ============================================

-- Receptionists and admins can read all clinic appointments
CREATE POLICY "staff_read_clinic_appointments" ON public.appointments
    FOR SELECT
    USING (
        clinic_id IN (
            SELECT clinic_id FROM public.profiles
            WHERE profiles.id = auth.uid()
            AND profiles.role IN ('receptionist', 'clinic_admin')
        )
    );

-- Doctors can read their own appointments
CREATE POLICY "doctors_read_own_appointments" ON public.appointments
    FOR SELECT
    USING (doctor_id = auth.uid());

-- Receptionists and admins can create appointments
CREATE POLICY "staff_insert_appointments" ON public.appointments
    FOR INSERT
    WITH CHECK (
        clinic_id IN (
            SELECT clinic_id FROM public.profiles
            WHERE profiles.id = auth.uid()
            AND profiles.role IN ('receptionist', 'clinic_admin')
        )
    );

-- Receptionists and admins can update appointments
CREATE POLICY "staff_update_appointments" ON public.appointments
    FOR UPDATE
    USING (
        clinic_id IN (
            SELECT clinic_id FROM public.profiles
            WHERE profiles.id = auth.uid()
            AND profiles.role IN ('receptionist', 'clinic_admin')
        )
    );

-- Doctors can update their own appointments (status changes)
CREATE POLICY "doctors_update_own_appointments" ON public.appointments
    FOR UPDATE
    USING (doctor_id = auth.uid());

-- Super admins can do everything with appointments
CREATE POLICY "super_admin_manage_appointments" ON public.appointments
    FOR ALL
    USING (
        EXISTS (
            SELECT 1 FROM public.profiles
            WHERE profiles.id = auth.uid()
            AND profiles.role = 'super_admin'
        )
    );
