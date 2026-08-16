import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:grad_project/core/theme/app_theme.dart';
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
  final List<TextEditingController> _ctrls = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _nodes = List.generate(4, (_) => FocusNode());
  bool _isLoading = false;

  @override
  void dispose() {
    for (final c in _ctrls) c.dispose();
    for (final n in _nodes) n.dispose();
    super.dispose();
  }

  Future<void> _verifyCode() async {
    final code = _ctrls.map((c) => c.text).join();
    if (code.length != 4) {
      _snack('Please enter the 4-digit code');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: widget.email, password: widget.password,
      );
      final uid = credential.user!.uid;
      final fullName = '${widget.firstName} ${widget.lastName}'.trim();

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'full_name': fullName,
        'email': widget.email,
        'address': widget.address,
        'phone': widget.phone,
        'followers': [],
        'following': [],
        'created_at': FieldValue.serverTimestamp(),
      });

      final prefs = await SharedPreferences.getInstance();
      // Save with UID prefix so each account has separate data
      await prefs.setString('${uid}_profile_full_name', fullName);

      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SignUpSuccessPage()));
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String msg = 'Registration failed. Please try again.';
      if (e.code == 'email-already-in-use') msg = 'This email is already registered.';
      else if (e.code == 'weak-password') msg = 'Password too weak. Use 6+ characters.';
      else if (e.code == 'invalid-email') msg = 'Invalid email address.';
      _snack(msg);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: kDarkGreen));
  }

  @override
  Widget build(BuildContext context) {
    return SignupScaffold(
      child: Column(
        children: [
          Row(children: [const TopBackButton(), Spacer()]),
          const SignupHeader(),
          SignupCard(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: const BoxDecoration(color: kLightGreen, shape: BoxShape.circle),
                  child: Icon(Icons.verified_user_rounded, color: kDarkGreen, size: 36),
                ),
                SizedBox(height: 16),
                Text('Verification Code', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: context.appTextDark)),
                SizedBox(height: 8),
                Text(
                  'Enter the 4-digit code sent to\n${widget.phone}',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.appTextGrey, fontSize: 13, height: 1.4),
                ),
                SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(4, (i) => _OtpBox(
                    controller: _ctrls[i],
                    focusNode: _nodes[i],
                    onChanged: (v) {
                      if (v.length == 1 && i < 3) _nodes[i + 1].requestFocus();
                      if (v.isEmpty && i > 0) _nodes[i - 1].requestFocus();
                    },
                  )),
                ),
                SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _verifyCode,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kDarkGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: _isLoading
                        ? SizedBox(width: 22, height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text('Create Account', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Didn't receive code? ", style: TextStyle(color: context.appTextGrey, fontSize: 13)),
                    GestureDetector(
                      onTap: () => _snack('Verification code resent'),
                      child: Text('Resend', style: TextStyle(color: kDarkGreen, fontSize: 13, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  const _OtpBox({required this.controller, required this.focusNode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 60,
      height: 64,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        onChanged: onChanged,
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: context.appTextDark),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: kLightGreen,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: kMedGreen, width: 1.2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: kDarkGreen, width: 2),
          ),
        ),
      ),
    );
  }
}
