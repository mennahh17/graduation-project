import 'package:flutter/material.dart';
import 'sign_up_success_page.dart';
import '../widgets/signup_widgets.dart';

class SignUpCodePage extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String address;
  final String phone;

  const SignUpCodePage({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.address,
    required this.phone,
  });

  @override
  State<SignUpCodePage> createState() => _SignUpCodePageState();
}

class _SignUpCodePageState extends State<SignUpCodePage> {
  final code1 = TextEditingController();
  final code2 = TextEditingController();
  final code3 = TextEditingController();
  final code4 = TextEditingController();

  @override
  void dispose() {
    code1.dispose();
    code2.dispose();
    code3.dispose();
    code4.dispose();
    super.dispose();
  }

  void _verifyCode() {
    final code = code1.text + code2.text + code3.text + code4.text;

    if (code.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the 4-digit code'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          backgroundColor: kGreen,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          content: SizedBox(
            height: 170,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  color: Colors.white,
                  size: 34,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Phone number verified successfully.\nYou can now start helping your plants stay healthy 🌱',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: 90,
                  height: 34,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SignUpSuccessPage(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: kGreen,
                    ),
                    child: const Text('next'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget codeBox(TextEditingController controller) {
    return SizedBox(
      width: 50,
      height: 56,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: const Color(0xFFEAE8C9),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFFB8BE96)),
            borderRadius: BorderRadius.circular(4),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: kGreen, width: 1.5),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SignupScaffold(
      child: Column(
        children: [
          const TopBackButton(),
          const SignupHeader(),
          const SignupTitle(
            title:
                'Enter the 4-digit verification code\nsent to your phone number to\ncontinue:',
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              codeBox(code1),
              codeBox(code2),
              codeBox(code3),
              codeBox(code4),
            ],
          ),

          const SizedBox(height: 34),

          SignupNextButton(
            onPressed: _verifyCode,
            text: 'Verify Code',
          ),

          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Didn't receive the code? ",
                style: TextStyle(
                  color: Color(0xFFB8B08F),
                  fontSize: 12,
                ),
              ),
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Verification code resent successfully'),
                    ),
                  );
                },
                child: const Text(
                  'Resend',
                  style: TextStyle(
                    color: kGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}