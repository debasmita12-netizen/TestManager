import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:healthcare_saas/config/theme.dart';
import 'package:healthcare_saas/providers/auth_provider.dart';
import 'package:healthcare_saas/providers/patient_provider.dart';
import 'package:healthcare_saas/widgets/custom_text_field.dart';
import 'package:healthcare_saas/widgets/custom_button.dart';

class AddPatientScreen extends StatefulWidget {
  const AddPatientScreen({super.key});

  @override
  State<AddPatientScreen> createState() => _AddPatientScreenState();
}

class _AddPatientScreenState extends State<AddPatientScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dobController = TextEditingController();
  DateTime? _selectedDob;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedDob = picked;
        _dobController.text = DateFormat('MMM d, yyyy').format(picked);
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final clinicId = context.read<AuthProvider>().clinicId;
    if (clinicId == null) return;

    setState(() => _isSubmitting = true);

    final patientProvider = context.read<PatientProvider>();
    final patient = await patientProvider.addPatient(
      clinicId: clinicId,
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      dob: _selectedDob,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (patient != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Patient added successfully'),
          backgroundColor: AppTheme.success,
        ),
      );
      Navigator.pop(context);
    } else if (patientProvider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(patientProvider.error!),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Patient'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.person_add,
                size: 48,
                color: AppTheme.primaryBlue,
              ),
              const SizedBox(height: 8),
              const Text(
                'Register New Patient',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 32),

              CustomTextField(
                controller: _nameController,
                label: 'Full Name',
                hint: 'Enter patient name',
                prefixIcon: Icons.person,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter the patient name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _phoneController,
                label: 'Phone Number',
                hint: 'Enter phone number',
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _dobController,
                label: 'Date of Birth',
                hint: 'Select date of birth',
                prefixIcon: Icons.cake,
                readOnly: true,
                onTap: _selectDate,
              ),
              const SizedBox(height: 32),

              CustomButton(
                text: 'Add Patient',
                isLoading: _isSubmitting,
                onPressed: _handleSubmit,
                icon: Icons.save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
