import 'package:flutter/material.dart';
import 'sign_up_email_page.dart';
import '../widgets/signup_widgets.dart';

class SignUpNamePage extends StatefulWidget {
  const SignUpNamePage({super.key});

  @override
  State<SignUpNamePage> createState() => _SignUpNamePageState();
}

class _SignUpNamePageState extends State<SignUpNamePage> {
  final _formKey = GlobalKey<FormState>();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SignUpEmailPage(
            firstName: firstNameController.text.trim(),
            lastName: lastNameController.text.trim(),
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
            const SignupTitle(title: 'Add your name:'),
            TextFormField(
              controller: firstNameController,
              decoration: signupInputDecoration(hintText: 'First Name'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter first name';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: lastNameController,
              decoration: signupInputDecoration(hintText: 'Last Name'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter last name';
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