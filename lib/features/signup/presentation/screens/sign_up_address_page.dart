import 'package:flutter/material.dart';
import 'sign_up_phone_page.dart';
import '../widgets/signup_widgets.dart';

class SignUpAddressPage extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String email;
  final String password;

  const SignUpAddressPage({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
  });

  @override
  State<SignUpAddressPage> createState() => _SignUpAddressPageState();
}

class _SignUpAddressPageState extends State<SignUpAddressPage> {
  final _formKey = GlobalKey<FormState>();
  final addressController = TextEditingController();

  @override
  void dispose() {
    addressController.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SignUpPhonePage(
            firstName: widget.firstName,
            lastName: widget.lastName,
            email: widget.email,
            password: widget.password,
            address: addressController.text.trim(),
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
            const SignupTitle(title: 'Personal information:'),
            TextFormField(
              controller: addressController,
              decoration: signupInputDecoration(hintText: 'Address'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter your address';
                }
                return null;
              },
            ),
            const SizedBox(height: 100),
            SignupNextButton(onPressed: _goNext),
            const AlreadyHaveAccountText(),
          ],
        ),
      ),
    );
  }
}