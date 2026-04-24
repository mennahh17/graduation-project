import 'package:flutter/material.dart';
import 'sign_up_password_page.dart';
import '../widgets/signup_widgets.dart';

class SignUpEmailPage extends StatefulWidget {
  final String firstName;
  final String lastName;

  const SignUpEmailPage({
    super.key,
    required this.firstName,
    required this.lastName,
  });

  @override
  State<SignUpEmailPage> createState() => _SignUpEmailPageState();
}

class _SignUpEmailPageState extends State<SignUpEmailPage> {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SignUpPasswordPage(
            firstName: widget.firstName,
            lastName: widget.lastName,
            email: emailController.text.trim(),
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
            const SignupTitle(title: 'Add your email:'),
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: signupInputDecoration(
                hintText: 'Email',
                prefixIcon: const Icon(Icons.email_outlined, size: 18),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter your email';
                }
                if (!value.contains('@') || !value.contains('.')) {
                  return 'Enter valid email';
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