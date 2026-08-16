import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/core/widgets/animated_button.dart';
import 'password_changed_screen.dart';

class CreateNewPasswordScreen extends StatefulWidget {
  const CreateNewPasswordScreen({super.key});

  @override
  State<CreateNewPasswordScreen> createState() => _CreateNewPasswordScreenState();
}

class _CreateNewPasswordScreenState extends State<CreateNewPasswordScreen> {
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _reset() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const PasswordChangedScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [kDarkGreen, kMedGreen],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          Positioned(top: -30, right: -30,
              child: Icon(Icons.eco_rounded, size: 180, color: Colors.white.withValues(alpha: 0.07))),
          Positioned(bottom: 60, left: -40,
              child: Icon(Icons.local_florist_rounded, size: 160, color: Colors.white.withValues(alpha: 0.06))),

          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 0, 0),
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 30),

                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.lock_outlined, color: Colors.white, size: 48),
                  ),
                  SizedBox(height: 20),
                  Text('New Password',
                      style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text('Create a strong new password',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14)),

                  SizedBox(height: 36),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 24, offset: const Offset(0, 10)),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Password', style: TextStyle(fontWeight: FontWeight.w700, color: context.appTextDark, fontSize: 14)),
                            SizedBox(height: 10),
                            TextFormField(
                              controller: _passCtrl,
                              obscureText: _obscurePass,
                              style: TextStyle(fontSize: 14, color: context.appTextDark),
                              decoration: kInputDecoration('Enter new password', icon: Icons.lock_outline).copyWith(
                                suffixIcon: IconButton(
                                  icon: Icon(_obscurePass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                      color: context.appTextGrey, size: 20),
                                  onPressed: () => setState(() => _obscurePass = !_obscurePass),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Enter a password';
                                if (v.length < 8) return 'At least 8 characters';
                                return null;
                              },
                            ),
                            SizedBox(height: 18),
                            Text('Confirm Password', style: TextStyle(fontWeight: FontWeight.w700, color: context.appTextDark, fontSize: 14)),
                            SizedBox(height: 10),
                            TextFormField(
                              controller: _confirmCtrl,
                              obscureText: _obscureConfirm,
                              style: TextStyle(fontSize: 14, color: context.appTextDark),
                              decoration: kInputDecoration('Confirm new password', icon: Icons.lock_outline).copyWith(
                                suffixIcon: IconButton(
                                  icon: Icon(_obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                      color: context.appTextGrey, size: 20),
                                  onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Please confirm your password';
                                if (v != _passCtrl.text) return 'Passwords do not match';
                                return null;
                              },
                            ),
                            SizedBox(height: 28),
                            AppPrimaryButton(
                              label: 'Reset Password',
                              onPressed: _reset,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
