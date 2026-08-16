import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/core/widgets/animated_button.dart';

// Keep for backward compatibility
const Color kBgColor = kBg;
const Color kGreen   = kDarkGreen;

// ── Scaffold ──────────────────────────────────────────────────────────────────
class SignupScaffold extends StatelessWidget {
  final Widget child;
  const SignupScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Green header
          Positioned(
            top: 0, left: 0, right: 0,
            child: Container(
              height: 200,
              decoration: const BoxDecoration(
                gradient: kMainGradient,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Back button ───────────────────────────────────────────────────────────────
class TopBackButton extends StatelessWidget {
  const TopBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────
class SignupHeader extends StatelessWidget {
  const SignupHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 16),
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.2),
          ),
          child: Center(child: Text('🌿', style: TextStyle(fontSize: 42))),
        ),
        SizedBox(height: 10),
        Text('PlantX', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        SizedBox(height: 20),
      ],
    );
  }
}

// ── Card wrapper ──────────────────────────────────────────────────────────────
class SignupCard extends StatelessWidget {
  final Widget child;
  const SignupCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: child,
    );
  }
}

// ── Step indicator ────────────────────────────────────────────────────────────
class SignupStepIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  const SignupStepIndicator({super.key, required this.currentStep, required this.totalSteps});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalSteps, (i) => AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(horizontal: 3),
        width: i == currentStep - 1 ? 28 : 8,
        height: 8,
        decoration: BoxDecoration(
          color: i < currentStep ? kDarkGreen : kLightGreen,
          borderRadius: BorderRadius.circular(4),
        ),
      )),
    );
  }
}

// ── Title ─────────────────────────────────────────────────────────────────────
class SignupTitle extends StatelessWidget {
  final String title;
  const SignupTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Text(
        title,
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: context.appTextDark, height: 1.3),
      ),
    );
  }
}

// ── Input field ───────────────────────────────────────────────────────────────
class SignupTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboardType;

  const SignupTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      decoration: kInputDecoration(hint, icon: icon),
    );
  }
}

// ── Next button ───────────────────────────────────────────────────────────────
class SignupNextButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  const SignupNextButton({super.key, required this.onPressed, this.text = 'Continue'});

  @override
  Widget build(BuildContext context) {
    return AppPrimaryButton(
      label: text,
      onPressed: onPressed,
      icon: Icons.arrow_forward_rounded,
    );
  }
}

// ── Already have account ──────────────────────────────────────────────────────
class AlreadyHaveAccountText extends StatelessWidget {
  const AlreadyHaveAccountText({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Already have an account? ', style: TextStyle(color: context.appTextGrey, fontSize: 14)),
          GestureDetector(
            onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
            child: Text('Sign in', style: TextStyle(color: kDarkGreen, fontSize: 14, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

// ── Legacy input decoration helper ───────────────────────────────────────────
InputDecoration signupInputDecoration({required String hintText, Widget? prefixIcon}) =>
    kInputDecoration(hintText).copyWith(prefixIcon: prefixIcon);
