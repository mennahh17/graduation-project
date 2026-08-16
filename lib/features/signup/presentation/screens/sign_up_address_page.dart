import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'sign_up_phone_page.dart';
import '../widgets/signup_widgets.dart';

class SignUpAddressPage extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  const SignUpAddressPage({super.key, required this.firstName, required this.lastName, required this.email, required this.password});
  @override
  State<SignUpAddressPage> createState() => _SignUpAddressPageState();
}

class _SignUpAddressPageState extends State<SignUpAddressPage> {
  final _formKey = GlobalKey<FormState>();
  final _addrCtrl = TextEditingController();
  @override
  void dispose() { _addrCtrl.dispose(); super.dispose(); }

  void _goNext() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => SignUpPhonePage(
          firstName: widget.firstName, lastName: widget.lastName,
          email: widget.email, password: widget.password, address: _addrCtrl.text.trim()),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SignupScaffold(
      child: Column(children: [
        Row(children: [
          const TopBackButton(), Spacer(),
          const SignupStepIndicator(currentStep: 4, totalSteps: 5),
          Spacer(), SizedBox(width: 40),
        ]),
        const SignupHeader(),
        SignupCard(child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SignupTitle(title: 'Where are you located? 📍'),
            Text('This helps us give better plant care tips', style: TextStyle(color: context.appTextGrey, fontSize: 13)),
            SizedBox(height: 22),
            Text('Address', style: kLabel),
            SizedBox(height: 8),
            TextFormField(
              controller: _addrCtrl,
              decoration: kInputDecoration('Enter your address', icon: Icons.location_on_outlined),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter your address' : null,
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
