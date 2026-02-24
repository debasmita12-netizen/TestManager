import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:healthcare_saas/config/theme.dart';
import 'package:healthcare_saas/models/patient.dart';
import 'package:healthcare_saas/models/profile.dart';
import 'package:healthcare_saas/providers/auth_provider.dart';
import 'package:healthcare_saas/providers/appointment_provider.dart';
import 'package:healthcare_saas/providers/patient_provider.dart';
import 'package:healthcare_saas/services/profile_service.dart';
import 'package:healthcare_saas/widgets/custom_text_field.dart';
import 'package:healthcare_saas/widgets/custom_button.dart';
import 'package:healthcare_saas/widgets/loading_indicator.dart';

class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  final _notesController = TextEditingController();
  final ProfileService _profileService = ProfileService();

  Patient? _selectedPatient;
  Profile? _selectedDoctor;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  List<Profile> _doctors = [];
  bool _isLoadingDoctors = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadDoctors();
    _loadPatients();
  }

  @override
  void dispose() {
    _dateController.dispose();
    _timeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadDoctors() async {
    final clinicId = context.read<AuthProvider>().clinicId;
    if (clinicId == null) return;

    try {
      _doctors = await _profileService.getDoctorsByClinic(clinicId);
    } catch (_) {
      // Error handled in UI
    }

    if (mounted) {
      setState(() => _isLoadingDoctors = false);
    }
  }

  Future<void> _loadPatients() async {
    final clinicId = context.read<AuthProvider>().clinicId;
    if (clinicId == null) return;

    await context.read<PatientProvider>().loadPatients(clinicId);
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('MMM d, yyyy').format(picked);
      });
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
        _timeController.text = picked.format(context);
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPatient == null ||
        _selectedDoctor == null ||
        _selectedDate == null ||
        _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields'),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    final clinicId = context.read<AuthProvider>().clinicId;
    if (clinicId == null) return;

    setState(() => _isSubmitting = true);

    final appointmentTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    final appointmentProvider = context.read<AppointmentProvider>();
    final appointment = await appointmentProvider.createAppointment(
      clinicId: clinicId,
      patientId: _selectedPatient!.id,
      doctorId: _selectedDoctor!.id,
      appointmentTime: appointmentTime,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (appointment != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Appointment booked successfully'),
          backgroundColor: AppTheme.success,
        ),
      );
      Navigator.pop(context);
    } else if (appointmentProvider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(appointmentProvider.error!),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Appointment'),
      ),
      body: _isLoadingDoctors
          ? const LoadingIndicator(message: 'Loading doctors...')
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.calendar_month,
                      size: 48,
                      color: AppTheme.primaryBlue,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Schedule Appointment',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Patient selector
                    Consumer<PatientProvider>(
                      builder: (context, patientProvider, _) {
                        return DropdownButtonFormField<Patient>(
                          decoration: const InputDecoration(
                            labelText: 'Patient',
                            prefixIcon: Icon(Icons.person),
                          ),
                          value: _selectedPatient,
                          items: patientProvider.patients.map((patient) {
                            return DropdownMenuItem(
                              value: patient,
                              child: Text(patient.name),
                            );
                          }).toList(),
                          onChanged: (patient) {
                            setState(() => _selectedPatient = patient);
                          },
                          validator: (value) {
                            if (value == null) return 'Please select a patient';
                            return null;
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    // Doctor selector
                    DropdownButtonFormField<Profile>(
                      decoration: const InputDecoration(
                        labelText: 'Doctor',
                        prefixIcon: Icon(Icons.medical_services),
                      ),
                      value: _selectedDoctor,
                      items: _doctors.map((doctor) {
                        return DropdownMenuItem(
                          value: doctor,
                          child: Text(
                              'Dr. ${doctor.fullName ?? doctor.email ?? 'Unknown'}'),
                        );
                      }).toList(),
                      onChanged: (doctor) {
                        setState(() => _selectedDoctor = doctor);
                      },
                      validator: (value) {
                        if (value == null) return 'Please select a doctor';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Date
                    CustomTextField(
                      controller: _dateController,
                      label: 'Date',
                      hint: 'Select appointment date',
                      prefixIcon: Icons.calendar_today,
                      readOnly: true,
                      onTap: _selectDate,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a date';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Time
                    CustomTextField(
                      controller: _timeController,
                      label: 'Time',
                      hint: 'Select appointment time',
                      prefixIcon: Icons.access_time,
                      readOnly: true,
                      onTap: _selectTime,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a time';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Notes
                    CustomTextField(
                      controller: _notesController,
                      label: 'Notes (optional)',
                      hint: 'Add any notes',
                      prefixIcon: Icons.notes,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 32),

                    CustomButton(
                      text: 'Book Appointment',
                      isLoading: _isSubmitting,
                      onPressed: _handleSubmit,
                      icon: Icons.check,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
