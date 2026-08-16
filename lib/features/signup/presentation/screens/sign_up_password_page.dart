import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'sign_up_address_page.dart';
import '../widgets/signup_widgets.dart';

class SignUpPasswordPage extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String email;
  const SignUpPasswordPage({super.key, required this.firstName, required this.lastName, required this.email});
  @override
  State<SignUpPasswordPage> createState() => _SignUpPasswordPageState();
}

class _SignUpPasswordPageState extends State<SignUpPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() { _passCtrl.dispose(); super.dispose(); }

  void _goNext() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => SignUpAddressPage(
          firstName: widget.firstName, lastName: widget.lastName,
          email: widget.email, password: _passCtrl.text.trim()),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SignupScaffold(
      child: Column(children: [
        Row(children: [
          const TopBackButton(), Spacer(),
          const SignupStepIndicator(currentStep: 3, totalSteps: 5),
          Spacer(), SizedBox(width: 40),
        ]),
        const SignupHeader(),
        SignupCard(child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SignupTitle(title: 'Create a password 🔒'),
            Text('Use at least 6 characters', style: TextStyle(color: context.appTextGrey, fontSize: 13)),
            SizedBox(height: 22),
            Text('Password', style: kLabel),
            SizedBox(height: 8),
            TextFormField(
              controller: _passCtrl,
              obscureText: _obscure,
              decoration: kInputDecoration('Enter password', icon: Icons.lock_outline).copyWith(
                suffixIcon: IconButton(
                  icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: context.appTextGrey, size: 20),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Enter a password';
                if (v.length < 6) return 'At least 6 characters';
                return null;
              },
            ),
            SizedBox(height: 12),
            // Password strength indicator
            _PasswordStrength(password: _passCtrl.text),
            SizedBox(height: 24),
            SignupNextButton(onPressed: _goNext),
            const AlreadyHaveAccountText(),
          ]),
        )),
        SizedBox(height: 20),
      ]),
    );
  }
}

class _PasswordStrength extends StatelessWidget {
  final String password;
  const _PasswordStrength({required this.password});

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();
    final strength = password.length >= 10 ? 3 : password.length >= 6 ? 2 : 1;
    final colors = [Colors.red, kWarning, kMedGreen];
    final labels = ['Weak', 'Fair', 'Strong'];
    return Row(
      children: [
        ...List.generate(3, (i) => Expanded(
          child: Container(
            height: 4,
            margin: const EdgeInsets.only(right: 4),
            decoration: BoxDecoration(
              color: i < strength ? colors[strength - 1] : kLightGreen,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        )),
        SizedBox(width: 8),
        Text(labels[strength - 1], style: TextStyle(fontSize: 12, color: colors[strength - 1], fontWeight: FontWeight.w600)),
      ],
    );
  }
}
