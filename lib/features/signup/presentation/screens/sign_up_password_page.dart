import 'package:flutter/material.dart';
import 'sign_up_address_page.dart';
import '../widgets/signup_widgets.dart';

class SignUpPasswordPage extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String email;

  const SignUpPasswordPage({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.email,
  });

  @override
  State<SignUpPasswordPage> createState() => _SignUpPasswordPageState();
}

class _SignUpPasswordPageState extends State<SignUpPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final passwordController = TextEditingController();
  bool obscure = true;

  @override
  void dispose() {
    passwordController.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SignUpAddressPage(
            firstName: widget.firstName,
            lastName: widget.lastName,
            email: widget.email,
            password: passwordController.text.trim(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SignupScaffold(
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            const TopBackButton(),
            const SignupHeader(),
            const SignupTitle(title: 'Set your password:'),
            TextFormField(
              controller: passwordController,
              obscureText: obscure,
              decoration: signupInputDecoration(
                hintText: '************',
              ).copyWith(
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      obscure = !obscure;
                    });
                  },
                  icon: Icon(
                    obscure ? Icons.visibility_off : Icons.visibility,
                    size: 18,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Enter password';
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 28),
            SignupNextButton(onPressed: _goNext),
            const AlreadyHaveAccountText(),
          ],
        ),
      ),
    );
  }
}