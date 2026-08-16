import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'sign_up_email_page.dart';
import '../widgets/signup_widgets.dart';

class SignUpNamePage extends StatefulWidget {
  const SignUpNamePage({super.key});
  @override
  State<SignUpNamePage> createState() => _SignUpNamePageState();
}

class _SignUpNamePageState extends State<SignUpNamePage> {
  final _formKey          = GlobalKey<FormState>();
  final _firstCtrl        = TextEditingController();
  final _lastCtrl         = TextEditingController();

  @override
  void dispose() { _firstCtrl.dispose(); _lastCtrl.dispose(); super.dispose(); }

  void _goNext() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => SignUpEmailPage(
          firstName: _firstCtrl.text.trim(),
          lastName: _lastCtrl.text.trim(),
        ),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SignupScaffold(
      child: Column(
        children: [
          Row(
            children: [
              const TopBackButton(),
              Spacer(),
              const SignupStepIndicator(currentStep: 1, totalSteps: 5),
              Spacer(),
              SizedBox(width: 40),
            ],
          ),
          const SignupHeader(),
          SignupCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SignupTitle(title: "What's your name? 👋"),
                  Text("We'll use this to personalise your experience",
                      style: TextStyle(color: context.appTextGrey, fontSize: 13)),
                  SizedBox(height: 22),
                  Text('First Name', style: kLabel),
                  SizedBox(height: 8),
                  TextFormField(
                    controller: _firstCtrl,
                    decoration: kInputDecoration('Enter first name', icon: Icons.person_outline),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter first name' : null,
                  ),
                  SizedBox(height: 16),
                  Text('Last Name', style: kLabel),
                  SizedBox(height: 8),
                  TextFormField(
                    controller: _lastCtrl,
                    decoration: kInputDecoration('Enter last name', icon: Icons.person_outline),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter last name' : null,
                  ),
                  SizedBox(height: 24),
                  SignupNextButton(onPressed: _goNext),
                  const AlreadyHaveAccountText(),
                ],
              ),
            ),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}
