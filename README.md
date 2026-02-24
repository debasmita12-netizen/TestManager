# Healthcare SaaS - Multi-Clinic Management Platform

A production-ready multi-clinic Healthcare SaaS mobile application built with **Flutter** and **Supabase**.

## Features

- **Role-Based Access Control**: Super Admin, Clinic Admin, Receptionist, Doctor
- **Multi-Tenant Architecture**: Complete clinic data isolation via Row Level Security
- **Patient Management**: Add, search, and view patient records
- **Appointment Scheduling**: Book, view, and manage appointments
- **Doctor Dashboard**: View assigned appointments, update status, view patient details
- **Receptionist Dashboard**: Full clinic operations - patients, appointments, doctor assignment
- **Admin Dashboards**: Clinic and platform-level overview with stats

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Flutter (Dart) |
| Backend | Supabase (PostgreSQL) |
| Auth | Supabase Auth (Email/Password) |
| Security | Row Level Security (RLS) |
| State Management | Provider |
| Environment Config | flutter_dotenv |

## Project Structure

```
lib/
  main.dart                          # App entry point
  config/
    app_config.dart                  # Supabase initialization
    theme.dart                       # Blue/white medical theme
    routes.dart                      # Named route definitions
    constants.dart                   # Enums and constants
  models/
    clinic.dart                      # Clinic model
    profile.dart                     # Profile model with UserRole enum
    patient.dart                     # Patient model
    appointment.dart                 # Appointment model
  services/
    auth_service.dart                # Auth operations
    clinic_service.dart              # Clinic CRUD
    patient_service.dart             # Patient CRUD
    appointment_service.dart         # Appointment CRUD
    profile_service.dart             # Profile operations
  providers/
    auth_provider.dart               # Auth state
    clinic_provider.dart             # Clinic state
    patient_provider.dart            # Patient state
    appointment_provider.dart        # Appointment state
  screens/
    splash_screen.dart               # Loading + auth check
    login_screen.dart                # Email/password login
    receptionist/                    # Receptionist screens
    doctor/                          # Doctor screens
    admin/                           # Clinic admin screens
    super_admin/                     # Super admin screens
  widgets/                           # Reusable UI components

supabase/
  migrations/
    001_create_tables.sql            # Database schema
    002_enable_rls.sql               # Row Level Security policies
    003_seed_data.sql                # Sample seed data
```

## Getting Started

### Prerequisites

- Flutter SDK 3.2+
- A Supabase project (free tier works)

### 1. Clone the repository

```bash
git clone https://github.com/debasmita12-netizen/TestManager.git
cd TestManager
```

### 2. Set up Supabase

1. Create a new project at [supabase.com](https://supabase.com)
2. Go to the SQL Editor and run the migration files in order:
   - `supabase/migrations/001_create_tables.sql`
   - `supabase/migrations/002_enable_rls.sql`
   - `supabase/migrations/003_seed_data.sql` (optional)

### 3. Configure environment

```bash
cp .env.example .env
```

Edit `.env` with your Supabase credentials:

```
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key-here
```

You can find these in your Supabase project: Settings > API.

### 4. Install dependencies

```bash
flutter pub get
```

### 5. Run the app

```bash
flutter run
```

### 6. Create test users

In Supabase Dashboard > Authentication > Users, create users with these emails:
- `admin@clinic.com` (then update profile role to `clinic_admin`)
- `reception@clinic.com` (then update profile role to `receptionist`)
- `doctor@clinic.com` (then update profile role to `doctor`)

Then in the SQL Editor, assign them to a clinic:

```sql
UPDATE profiles SET clinic_id = 'your-clinic-id', role = 'clinic_admin' WHERE email = 'admin@clinic.com';
UPDATE profiles SET clinic_id = 'your-clinic-id', role = 'receptionist' WHERE email = 'reception@clinic.com';
UPDATE profiles SET clinic_id = 'your-clinic-id', role = 'doctor' WHERE email = 'doctor@clinic.com';
```

## Database Schema

| Table | Purpose |
|-------|---------|
| `clinics` | Clinic records with subscription status |
| `profiles` | User profiles linked to auth.users with role and clinic |
| `patients` | Patient records scoped to clinics |
| `appointments` | Appointments linking patients, doctors, and clinics |

## Row Level Security

All tables have RLS enabled. Key policies:

- **Clinic isolation**: Users can only access data from their own clinic
- **Doctor scope**: Doctors can only see their own appointments
- **Receptionist access**: Full CRUD on patients and appointments within their clinic
- **Super Admin**: Cross-clinic read access for platform management

## Security Notes

- No hardcoded secrets - all config via `.env` file
- `.env` is gitignored to prevent credential leaks
- Supabase RLS enforces data isolation at the database level
- JWT tokens managed automatically by Supabase Auth SDK

## License

MIT
