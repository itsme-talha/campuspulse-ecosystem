import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/tactile_widgets.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    final ok = await context.read<AppAuthProvider>().registerStudent(
      fullName: _nameCtrl.text,
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
    );
    if (ok && mounted) {
      Navigator.pop(
        context,
      ); // Root router takes student straight to Onboarding
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Student Registration')),
      body: TactileBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: TactileCard(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Create Student Account',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkSlate,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Coordinators are provisioned by Super Admin.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.deepSlate,
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (auth.error != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: AppColors.danger.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            auth.error!,
                            style: const TextStyle(
                              color: AppColors.danger,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      TactileTextField(
                        controller: _nameCtrl,
                        label: 'Full Name',
                        hint: 'e.g., Muhammad Talha',
                        icon: Icons.person_outline_rounded,
                        validator: (val) {
                          final v = (val ?? '').trim();
                          if (v.length < 3) {
                            return 'Enter at least 3 characters.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TactileTextField(
                        controller: _emailCtrl,
                        label: 'Email Address',
                        hint: 'talha@campuspulse.com',
                        icon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        validator: (val) {
                          final v = (val ?? '').trim();
                          if (v.isEmpty) return 'Email is required.';
                          if (!RegExp(
                            r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                          ).hasMatch(v)) {
                            return 'Enter a valid email address.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TactileTextField(
                        controller: _passwordCtrl,
                        label: 'Password',
                        hint: 'Min 8 chars (letters + number)',
                        icon: Icons.lock_outline_rounded,
                        obscureText: true,
                        validator: (val) {
                          final v = val ?? '';
                          if (v.length < 8) {
                            return 'Password must be at least 8 characters.';
                          }
                          if (!RegExp(r'(?=.*[A-Za-z])(?=.*\d)').hasMatch(v)) {
                            return 'Include at least 1 letter and 1 number.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TactileTextField(
                        controller: _confirmCtrl,
                        label: 'Confirm Password',
                        hint: 'Re-enter password',
                        icon: Icons.verified_user_outlined,
                        obscureText: true,
                        validator: (val) {
                          if (val != _passwordCtrl.text) {
                            return 'Passwords do not match.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 22),
                      TactileButton(
                        label: 'Register & Continue',
                        icon: Icons.person_add_alt_1_rounded,
                        loading: auth.busy,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
