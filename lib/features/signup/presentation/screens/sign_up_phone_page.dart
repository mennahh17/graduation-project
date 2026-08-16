import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'sign_up_code_page.dart';
import '../widgets/signup_widgets.dart';

class SignUpPhonePage extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String address;
  const SignUpPhonePage({super.key, required this.firstName, required this.lastName, required this.email, required this.password, required this.address});
  @override
  State<SignUpPhonePage> createState() => _SignUpPhonePageState();
}

class _SignUpPhonePageState extends State<SignUpPhonePage> {
  final _formKey  = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  @override
  void dispose() { _phoneCtrl.dispose(); super.dispose(); }

  void _goNext() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => SignUpCodePage(
          firstName: widget.firstName, lastName: widget.lastName,
          email: widget.email, password: widget.password,
          address: widget.address, phone: _phoneCtrl.text.trim()),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SignupScaffold(
      child: Column(children: [
        Row(children: [
          const TopBackButton(), Spacer(),
          const SignupStepIndicator(currentStep: 5, totalSteps: 5),
          Spacer(), SizedBox(width: 40),
        ]),
        const SignupHeader(),
        SignupCard(child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SignupTitle(title: 'Phone number 📱'),
            Text("We'll send you a verification code", style: TextStyle(color: context.appTextGrey, fontSize: 13)),
            SizedBox(height: 22),
            Text('Phone', style: kLabel),
            SizedBox(height: 8),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: kInputDecoration('+20 xxx xxx xxxx', icon: Icons.phone_outlined),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Enter phone number';
                if (v.trim().length < 8) return 'Enter a valid phone number';
                return null;
              },
            ),
            SizedBox(height: 24),
            SignupNextButton(onPressed: _goNext, text: 'Send Code'),
            const AlreadyHaveAccountText(),
          ]),
        )),
        SizedBox(height: 20),
      ]),
    );
  }
}
