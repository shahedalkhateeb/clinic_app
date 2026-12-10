import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import '../../widgets/app_background.dart';
import '../../widgets/labeled_text_field.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/screen_header.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _reset() async {
    if (!_formKey.currentState!.validate()) return;

    final error = await context.read<AuthProvider>().resetPassword(
          email: _emailController.text,
          phone: _phoneController.text,
          newPassword: _passwordController.text,
        );
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? tr('Password changed, you can log in now')),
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
            ScreenHeader(title: tr('Forgot password')),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('Enter the email and phone number of your account, then choose a new password.'),
                        style: AppStyles.subtitle,
                      ),
                      const SizedBox(height: 20),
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
                        label: tr('New password'),
                        controller: _passwordController,
                        obscureText: true,
                        validator: Validators.password,
                      ),
                      LabeledTextField(
                        label: tr('Confirm password'),
                        controller: _confirmController,
                        obscureText: true,
                        validator: (value) => value != _passwordController.text
                            ? tr('Passwords do not match')
                            : null,
                      ),
                      const SizedBox(height: 12),
                      LoadingButton(
                        text: tr('Change password'),
                        isLoading: isLoading,
                        onPressed: _reset,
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
}
