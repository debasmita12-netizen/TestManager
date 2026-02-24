# Healthcare SaaS Mobile App - Implementation Plan

## Overview
A multi-clinic Healthcare SaaS mobile application built with Flutter and Supabase, supporting role-based access for Super Admins, Clinic Admins, Receptionists, and Doctors.

---

## Architecture Diagram

```mermaid
graph TD
    A[Flutter Mobile App] --> B[Supabase Client SDK]
    B --> C[Supabase Auth]
    B --> D[Supabase Database - PostgreSQL]
    B --> E[Supabase Storage]
    C --> F[JWT Tokens]
    D --> G[Row Level Security Policies]
    G --> H[clinics table]
    G --> I[profiles table]
    G --> J[patients table]
    G --> K[appointments table]
```

## Role-Based Access Flow

```mermaid
graph LR
    Login[Email/Password Login] --> Auth[Supabase Auth]
    Auth --> Profile[Fetch Profile + Role]
    Profile --> SuperAdmin[Super Admin Dashboard]
    Profile --> ClinicAdmin[Clinic Admin Dashboard]
    Profile --> Receptionist[Receptionist Dashboard]
    Profile --> Doctor[Doctor Dashboard]
```

## Screen Navigation Flow

```mermaid
graph TD
    Splash[Splash Screen] --> AuthCheck{Authenticated?}
    AuthCheck -->|No| LoginScreen[Login Screen]
    AuthCheck -->|Yes| RoleCheck{Check Role}
    LoginScreen --> RoleCheck
    RoleCheck -->|super_admin| SADash[Super Admin Dashboard]
    RoleCheck -->|clinic_admin| CADash[Clinic Admin Dashboard]
    RoleCheck -->|receptionist| RDash[Receptionist Dashboard]
    RoleCheck -->|doctor| DDash[Doctor Dashboard]
    RDash --> AddPatient[Add Patient Screen]
    RDash --> BookAppt[Book Appointment Screen]
    RDash --> ApptList[Appointment List Screen]
    DDash --> DoctorAppts[My Appointments Screen]
    DDash --> PatientDetail[Patient Detail Screen]
```

---

## Database Schema

```mermaid
erDiagram
    clinics {
        uuid id PK
        text name
        text subscription_status
        timestamptz created_at
    }
    profiles {
        uuid id PK
        text role
        uuid clinic_id FK
        text full_name
        text email
    }
    patients {
        uuid id PK
        uuid clinic_id FK
        text name
        text phone
        date dob
        timestamptz created_at
    }
    appointments {
        uuid id PK
        uuid clinic_id FK
        uuid patient_id FK
        uuid doctor_id FK
        timestamptz appointment_time
        text status
        text notes
        timestamptz created_at
    }
    clinics ||--o{ profiles : has
    clinics ||--o{ patients : has
    clinics ||--o{ appointments : has
    patients ||--o{ appointments : has
    profiles ||--o{ appointments : doctor
```

---

## Folder Structure

```
lib/
  main.dart                          # App entry point
  config/
    app_config.dart                  # Environment config, Supabase init
    theme.dart                       # App theme - blue/white medical theme
    routes.dart                      # Named route definitions
    constants.dart                   # App-wide constants
  models/
    clinic.dart                      # Clinic model
    profile.dart                     # Profile/User model with role enum
    patient.dart                     # Patient model
    appointment.dart                 # Appointment model with status enum
  services/
    auth_service.dart                # Supabase auth - login, logout, session
    clinic_service.dart              # CRUD for clinics
    patient_service.dart             # CRUD for patients
    appointment_service.dart         # CRUD for appointments
    profile_service.dart             # Profile fetch and update
  providers/
    auth_provider.dart               # Auth state management
    clinic_provider.dart             # Clinic state
    patient_provider.dart            # Patient list state
    appointment_provider.dart        # Appointment list state
  screens/
    splash_screen.dart               # Loading + auth check
    login_screen.dart                # Email/password login
    receptionist/
      receptionist_dashboard.dart    # Main receptionist view
      add_patient_screen.dart        # Add new patient form
      book_appointment_screen.dart   # Book appointment form
      appointment_list_screen.dart   # View all appointments
    doctor/
      doctor_dashboard.dart          # Main doctor view
      doctor_appointments_screen.dart # View assigned appointments
      patient_detail_screen.dart     # View patient info
    admin/
      admin_dashboard.dart           # Clinic admin dashboard
    super_admin/
      super_admin_dashboard.dart     # Super admin overview
  widgets/
    app_drawer.dart                  # Navigation drawer
    loading_indicator.dart           # Reusable loading widget
    error_widget.dart                # Reusable error display
    appointment_card.dart            # Appointment list item
    patient_card.dart                # Patient list item
    custom_text_field.dart           # Styled text input
    custom_button.dart               # Styled button
    role_badge.dart                  # Role indicator chip

supabase/
  migrations/
    001_create_tables.sql            # All table creation DDL
    002_enable_rls.sql               # RLS policies
    003_seed_data.sql                # Optional seed data
```

---

## Implementation Steps

### Phase 1: Project Setup
1. Initialize Flutter project with required dependencies
2. Configure `pubspec.yaml` with supabase_flutter, provider, intl, go_router
3. Set up environment variable loading with flutter_dotenv
4. Create `.env.example` with placeholder Supabase URL and anon key
5. Create `lib/config/app_config.dart` for Supabase initialization
6. Create `lib/config/theme.dart` with blue/white medical theme
7. Create `lib/config/constants.dart` for role constants and status enums

### Phase 2: Database and Security
8. Write SQL migration `001_create_tables.sql` - all four tables with proper types and constraints
9. Write SQL migration `002_enable_rls.sql` - RLS policies per role:
   - clinics: super_admin can read all, others read own clinic only
   - profiles: users read own profile, super_admin reads all
   - patients: scoped to clinic_id matching user profile clinic_id
   - appointments: scoped to clinic_id, doctors additionally filtered by doctor_id
10. Write optional seed data migration `003_seed_data.sql`

### Phase 3: Models
11. Create `Clinic` model with fromJson/toJson
12. Create `Profile` model with UserRole enum - super_admin, clinic_admin, receptionist, doctor
13. Create `Patient` model with fromJson/toJson
14. Create `Appointment` model with AppointmentStatus enum - scheduled, completed, cancelled

### Phase 4: Services
15. Create `AuthService` - login, logout, getCurrentUser, onAuthStateChange
16. Create `ProfileService` - getProfile, updateProfile, getDoctorsByClinic
17. Create `PatientService` - addPatient, getPatients, getPatientById, searchPatients
18. Create `AppointmentService` - createAppointment, getAppointments, getAppointmentsByDoctor, updateStatus
19. Create `ClinicService` - getClinic, getClinics for super_admin

### Phase 5: State Management with Provider
20. Create `AuthProvider` - manages auth state, current user profile, role
21. Create `PatientProvider` - manages patient list, add/search operations
22. Create `AppointmentProvider` - manages appointment list, filtering, status updates
23. Create `ClinicProvider` - manages clinic data for admin views

### Phase 6: Shared Widgets
24. Create `LoadingIndicator` widget
25. Create `ErrorDisplayWidget` with retry callback
26. Create `CustomTextField` with validation support
27. Create `CustomButton` with loading state
28. Create `AppointmentCard` widget
29. Create `PatientCard` widget
30. Create `AppDrawer` with role-based menu items

### Phase 7: Authentication Screens
31. Create `SplashScreen` - check session, redirect based on role
32. Create `LoginScreen` - email/password form with validation and error handling

### Phase 8: Receptionist Screens
33. Create `ReceptionistDashboard` - overview with quick actions
34. Create `AddPatientScreen` - form with name, phone, dob fields
35. Create `BookAppointmentScreen` - patient selector, doctor selector, date/time picker
36. Create `AppointmentListScreen` - filterable list of clinic appointments

### Phase 9: Doctor Screens
37. Create `DoctorDashboard` - today's appointments overview
38. Create `DoctorAppointmentsScreen` - list with status update actions
39. Create `PatientDetailScreen` - read-only patient info view

### Phase 10: Admin Screens
40. Create `AdminDashboard` - clinic overview with stats
41. Create `SuperAdminDashboard` - multi-clinic overview

### Phase 11: App Entry Point and Routing
42. Configure `main.dart` - Supabase init, Provider setup, MaterialApp
43. Create `routes.dart` - route definitions with role-based guards

### Phase 12: Final Polish
44. Add proper error handling throughout all async operations
45. Ensure loading states are shown during all network calls
46. Update `README.md` with setup instructions, environment config, and screenshots placeholder

---

## Key Design Decisions

### Why Provider over Riverpod?
Provider is simpler for this scope, widely documented, and sufficient for the state management needs here. The app has straightforward state that maps well to ChangeNotifier patterns.

### Why Row Level Security?
RLS ensures data isolation at the database level. Even if the Flutter app has a bug, one clinic's data can never leak to another clinic. This is critical for healthcare data.

### Why flutter_dotenv?
Keeps Supabase URL and anon key out of source code. The `.env` file is gitignored, and `.env.example` shows developers what variables are needed.

### Authentication Flow
Supabase Auth handles JWT tokens automatically. On login, we fetch the user profile to determine their role, then route them to the appropriate dashboard. The profile is stored in the AuthProvider for access throughout the app.

---

## RLS Policy Summary

| Table | Policy | Who | Access |
|-------|--------|-----|--------|
| clinics | read_own_clinic | All authenticated | SELECT where clinic_id matches profile |
| clinics | read_all_clinics | super_admin | SELECT all |
| profiles | read_own_profile | All authenticated | SELECT own profile |
| profiles | read_clinic_profiles | clinic_admin | SELECT where same clinic_id |
| patients | clinic_patients | receptionist, doctor | SELECT/INSERT/UPDATE where clinic_id matches |
| appointments | clinic_appointments | receptionist | Full CRUD where clinic_id matches |
| appointments | doctor_appointments | doctor | SELECT/UPDATE where doctor_id matches |

---

## Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  supabase_flutter: ^2.3.0
  provider: ^6.1.0
  flutter_dotenv: ^5.1.0
  intl: ^0.19.0
  go_router: ^14.0.0
  
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
```
