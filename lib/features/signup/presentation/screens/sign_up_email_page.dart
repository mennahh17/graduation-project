import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'sign_up_password_page.dart';
import '../widgets/signup_widgets.dart';

class SignUpEmailPage extends StatefulWidget {
  final String firstName;
  final String lastName;
  const SignUpEmailPage({super.key, required this.firstName, required this.lastName});
  @override
  State<SignUpEmailPage> createState() => _SignUpEmailPageState();
}

class _SignUpEmailPageState extends State<SignUpEmailPage> {
  final _formKey  = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  @override
  void dispose() { _emailCtrl.dispose(); super.dispose(); }

  void _goNext() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => SignUpPasswordPage(
          firstName: widget.firstName, lastName: widget.lastName, email: _emailCtrl.text.trim()),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SignupScaffold(
      child: Column(children: [
        Row(children: [
          const TopBackButton(), Spacer(),
          const SignupStepIndicator(currentStep: 2, totalSteps: 5),
          Spacer(), SizedBox(width: 40),
        ]),
        const SignupHeader(),
        SignupCard(child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SignupTitle(title: 'Your email address 📧'),
            Text("We'll send you account updates here", style: TextStyle(color: context.appTextGrey, fontSize: 13)),
            SizedBox(height: 22),
            Text('Email', style: kLabel),
            SizedBox(height: 8),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: kInputDecoration('Enter your email', icon: Icons.email_outlined),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Enter your email';
                if (!v.contains('@') || !v.contains('.')) return 'Enter a valid email';
                return null;
              },
            ),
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
