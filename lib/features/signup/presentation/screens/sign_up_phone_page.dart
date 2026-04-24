import 'package:flutter/material.dart';
import 'sign_up_code_page.dart';
import '../widgets/signup_widgets.dart';

class SignUpPhonePage extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String address;

  const SignUpPhonePage({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.address,
  });

  @override
  State<SignUpPhonePage> createState() => _SignUpPhonePageState();
}

class _SignUpPhonePageState extends State<SignUpPhonePage> {
  final _formKey = GlobalKey<FormState>();
  final phoneController = TextEditingController();

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SignUpCodePage(
            firstName: widget.firstName,
            lastName: widget.lastName,
            email: widget.email,
            password: widget.password,
            address: widget.address,
            phone: phoneController.text.trim(),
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
            const SignupTitle(title: 'Verify Your Phone Number:'),
            TextFormField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: signupInputDecoration(hintText: 'Phone number'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter phone number';
                }
                if (value.trim().length < 8) {
                  return 'Enter valid phone number';
                }
                return null;
              },
            ),
            const SizedBox(height: 22),
            SignupNextButton(onPressed: _goNext),
            const AlreadyHaveAccountText(),
          ],
        ),
      ),
    );
  }
}