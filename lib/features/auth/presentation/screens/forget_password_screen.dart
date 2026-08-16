import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/core/widgets/animated_button.dart';
import 'otp_verification_screen.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final TextEditingController emailController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  void _goToOtpScreen() {
    if (formKey.currentState!.validate()) {
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => OtpVerificationScreen(email: emailController.text.trim()),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Gradient background ────────────────────────────────────────
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [kDarkGreen, kMedGreen],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // ── Background decorations ─────────────────────────────────────
          Positioned(top: -30, right: -30,
              child: Icon(Icons.eco_rounded, size: 180,
                  color: Colors.white.withValues(alpha: 0.07))),
          Positioned(bottom: 60, left: -40,
              child: Icon(Icons.local_florist_rounded, size: 160,
                  color: Colors.white.withValues(alpha: 0.06))),
          Positioned(top: 200, left: -20,
              child: Icon(Icons.grass_rounded, size: 120,
                  color: Colors.white.withValues(alpha: 0.05))),

          SafeArea(
            child: Column(
              children: [
                // back button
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

                Spacer(),

                // ── Icon ──────────────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.lock_reset_rounded, color: Colors.white, size: 48),
                ),
                SizedBox(height: 20),
                Text('Forgot Password?',
                    style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('Enter your email to receive a reset code',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14)),

                SizedBox(height: 36),

                // ── Form card ──────────────────────────────────────────────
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
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Email Address', style: TextStyle(fontWeight: FontWeight.w700, color: context.appTextDark, fontSize: 14)),
                          SizedBox(height: 10),
                          TextFormField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: TextStyle(fontSize: 14, color: context.appTextDark),
                            decoration: kInputDecoration('Enter your email', icon: Icons.mail_outline_rounded),
                            validator: (v) {
                              final email = v?.trim() ?? '';
                              if (email.isEmpty) return 'Please enter your email';
                              final rx = RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,}$');
                              if (!rx.hasMatch(email)) return 'Please enter a valid email';
                              return null;
                            },
                          ),
                          SizedBox(height: 24),
                          AppPrimaryButton(
                            label: 'Send Reset Code',
                            onPressed: _goToOtpScreen,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Spacer(flex: 2),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
