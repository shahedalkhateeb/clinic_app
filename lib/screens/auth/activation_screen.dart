import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import '../../widgets/app_background.dart';
import '../../widgets/loading_button.dart';
import '../home/home_screen.dart';

class ActivationScreen extends StatefulWidget {
  const ActivationScreen({super.key});

  @override
  State<ActivationScreen> createState() => _ActivationScreenState();
}

class _ActivationScreenState extends State<ActivationScreen> {
  final _controllers = List.generate(4, (_) => TextEditingController());
  final _focusNodes = List.generate(4, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showCode());
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _showCode() {
    final code = context.read<AuthProvider>().activationCode;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('Your demo code is {code}', {'code': code ?? ''})),
        duration: const Duration(seconds: 6),
      ),
    );
  }

  String get _enteredCode => _controllers.map((c) => c.text).join();

  String _maskPhone(String? phone) {
    if (phone == null || phone.length < 6) return phone ?? '';
    return phone.substring(0, 4) +
        '*' * (phone.length - 6) +
        phone.substring(phone.length - 2);
  }

  Future<void> _confirm() async {
    if (_enteredCode.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('Please enter the 4-digit code')),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    final error =
        await context.read<AuthProvider>().confirmActivation(_enteredCode);
    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.danger),
      );
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  void _resend() {
    context.read<AuthProvider>().resendCode();
    for (final c in _controllers) {
      c.clear();
    }
    _focusNodes.first.requestFocus();
    _showCode();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: AppBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 130, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('Check your number'),
                  style: AppStyles.title.copyWith(fontSize: 17)),
              const SizedBox(height: 4),
              Text(
                '${tr('We sent you a code to the number')} ${_maskPhone(auth.pendingPhone)}',
                style: AppStyles.subtitle,
              ),
              const SizedBox(height: 60),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(4, _buildBox),
                ),
              ),
              const SizedBox(height: 32),
              LoadingButton(
                text: tr('Confirm'),
                isLoading: auth.isLoading,
                onPressed: _confirm,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    tr('You haven\'t received the code.'),
                    style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                  ),
                  TextButton(
                    onPressed: _resend,
                    child: Text(
                      tr('Rebroadcast'),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBox(int index) {
    return SizedBox(
      width: 56,
      height: 56,
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: TextStyle(fontSize: 20, color: AppColors.textDark),
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: AppStyles.inputDecoration(),
        onChanged: (value) {
          if (value.isNotEmpty && index < 3) {
            _focusNodes[index + 1].requestFocus();
          } else if (value.isEmpty && index > 0) {
            _focusNodes[index - 1].requestFocus();
          }
          if (_enteredCode.length == 4) _confirm();
        },
      ),
    );
  }
}
