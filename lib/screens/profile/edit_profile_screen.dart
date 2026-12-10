import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_image.dart';
import '../../widgets/labeled_text_field.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/screen_header.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  final _birthdayController = TextEditingController();
  String? _birthday;
  String? _gender;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    _nameController = TextEditingController(text: user?.fullName ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _birthday = auth.birthday;
    _gender = auth.gender;
    if (_birthday != null) {
      _birthdayController.text = DateFormatter.fullDate(_birthday!);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _birthdayController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthday() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthday != null
          ? DateTime.parse(_birthday!)
          : DateTime(now.year - 20),
      firstDate: DateTime(1920),
      lastDate: now,
    );
    if (picked == null) return;
    setState(() {
      _birthday = DateFormatter.toDbFormat(picked);
      _birthdayController.text = DateFormatter.fullDate(_birthday!);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final error = await context.read<AuthProvider>().updateProfile(
          fullName: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          birthday: _birthday,
          gender: _gender,
        );
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? tr('Changes saved successfully')),
        backgroundColor: error == null ? AppColors.success : AppColors.danger,
      ),
    );
    if (error == null) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ScreenHeader(title: tr('Edit Profile')),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(32, 0, 32, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: LetterAvatar(
                            name: _nameController.text, size: 80),
                      ),
                      const SizedBox(height: 20),
                      LabeledTextField(
                        label: tr('Full Name'),
                        controller: _nameController,
                        validator: (value) =>
                            Validators.required(value, 'full name'),
                      ),
                      LabeledTextField(
                        label: tr('Email'),
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: Validators.email,
                      ),
                      LabeledTextField(
                        label: tr('Phone Number'),
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        validator: Validators.phone,
                      ),
                      LabeledTextField(
                        label: tr('Birthday'),
                        controller: _birthdayController,
                        readOnly: true,
                        onTap: _pickBirthday,
                        suffix: Icon(Icons.calendar_today_outlined,
                            size: 18, color: AppColors.textGrey),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(child: _genderButton('Male')),
                          const SizedBox(width: 12),
                          Expanded(child: _genderButton('Female')),
                        ],
                      ),
                      const SizedBox(height: 24),
                      LoadingButton(
                        text: tr('Save changes'),
                        isLoading: isLoading,
                        onPressed: _save,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _genderButton(String gender) {
    final selected = _gender == gender;
    return GestureDetector(
      onTap: () => setState(() => _gender = gender),
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : AppColors.card,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
              color: selected ? AppColors.primary : AppColors.border),
        ),
        child: Text(
          tr(gender),
          style: TextStyle(fontSize: 13, color: AppColors.textDark),
        ),
      ),
    );
  }
}
