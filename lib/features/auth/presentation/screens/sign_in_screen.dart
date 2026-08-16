import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/core/widgets/animated_button.dart';
import 'package:grad_project/features/auth/presentation/screens/forget_password_screen.dart';
import 'package:grad_project/features/home/presentation/screens/main_navigation_screen.dart';
import 'package:grad_project/features/signup/presentation/screens/sign_up_name_page.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen>
    with SingleTickerProviderStateMixin {
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _rememberMe   = false;
  bool _isLoading    = false;
  bool _obscure      = true;

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim  = CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
        CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final email    = _emailCtrl.text.trim();
    final password = _passwordCtrl.text.trim();
    if (email.isEmpty || password.isEmpty) {
      _snack('Please enter email and password'); return;
    }
    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
      await _goHome();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String msg = 'Sign in failed. Please try again.';
      if (e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential')
        msg = 'Incorrect email or password.';
      else if (e.code == 'user-disabled') msg = 'This account has been disabled.';
      else if (e.code == 'too-many-requests') msg = 'Too many attempts. Try again later.';
      _snack(msg);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) { setState(() => _isLoading = false); return; }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
      await _goHome();
    } catch (e) {
      if (mounted) _snack('Google sign in failed. Try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _goHome() async {
    final user  = FirebaseAuth.instance.currentUser;
    final prefs = await SharedPreferences.getInstance();
    String name = '';
    if (user != null) {
      name = (prefs.getString('profile_full_name') ?? '').trim();
      if (name.isEmpty) name = user.email?.split('@').first ?? '';
    }
    if (!mounted) return;
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => MainNavigationScreen(userName: name)));
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: kDarkGreen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // ── Green header curve ─────────────────────────────────────────
          Positioned(
            top: 0, left: 0, right: 0,
            child: Container(
              height: 260,
              decoration: const BoxDecoration(
                gradient: kMainGradient,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
              ),
            ),
          ),

          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      SizedBox(height: 40),

                      // ── Logo ─────────────────────────────────────────────
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.2),
                        ),
                        child: Center(
                          child: Text('🌿', style: TextStyle(fontSize: 42)),
                        ),
                      ),
                      SizedBox(height: 12),
                      Text('PlantX', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                      Text('Welcome back 👋', style: TextStyle(fontSize: 14, color: Colors.white70)),

                      SizedBox(height: 40),

                      // ── Card ─────────────────────────────────────────────
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 8))],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Sign In', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: context.appTextDark)),
                            SizedBox(height: 4),
                            Text('Enter your credentials to continue', style: TextStyle(fontSize: 13, color: context.appTextGrey)),
                            SizedBox(height: 22),

                            // Email
                            Text('Email', style: kLabel),
                            SizedBox(height: 8),
                            TextField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: kInputDecoration('Enter your email', icon: Icons.email_outlined),
                            ),
                            SizedBox(height: 16),

                            // Password
                            Text('Password', style: kLabel),
                            SizedBox(height: 8),
                            TextField(
                              controller: _passwordCtrl,
                              obscureText: _obscure,
                              decoration: kInputDecoration('Enter your password', icon: Icons.lock_outline).copyWith(
                                suffixIcon: IconButton(
                                  icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: context.appTextGrey, size: 20),
                                  onPressed: () => setState(() => _obscure = !_obscure),
                                ),
                              ),
                            ),
                            SizedBox(height: 12),

                            // Remember me + Forgot
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 24, height: 24,
                                      child: Checkbox(
                                        value: _rememberMe,
                                        onChanged: (v) => setState(() => _rememberMe = v ?? false),
                                        activeColor: kDarkGreen,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text('Remember me', style: TextStyle(fontSize: 13, color: context.appTextGrey)),
                                  ],
                                ),
                                GestureDetector(
                                  onTap: () => Navigator.push(context,
                                      MaterialPageRoute(builder: (_) => const ForgetPasswordScreen())),
                                  child: Text('Forgot password?',
                                      style: TextStyle(fontSize: 13, color: kDarkGreen, fontWeight: FontWeight.w600)),
                                ),
                              ],
                            ),
                            SizedBox(height: 22),

                            // Sign In button
                            AppPrimaryButton(
                              label: 'Sign In',
                              onPressed: _isLoading ? null : _signIn,
                              isLoading: _isLoading,
                            ),

                            SizedBox(height: 20),

                            // Divider
                            Row(children: [
                              Expanded(child: Divider(color: kLightGreen)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Text('or', style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
                              ),
                              Expanded(child: Divider(color: kLightGreen)),
                            ]),

                            SizedBox(height: 20),

                            // Social buttons
                            _SocialBtn(icon: Icons.g_mobiledata, label: 'Continue with Google', color: const Color(0xFFDB4437), onTap: _signInWithGoogle),

                            SizedBox(height: 20),

                            // Sign up link
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text("Don't have an account? ", style: TextStyle(color: context.appTextGrey, fontSize: 14)),
                                GestureDetector(
                                  onTap: () => Navigator.push(context,
                                      MaterialPageRoute(builder: (_) => const SignUpNamePage())),
                                  child: Text('Sign Up', style: TextStyle(color: kDarkGreen, fontSize: 14, fontWeight: FontWeight.w700)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;
  const _SocialBtn({required this.icon, required this.label, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    return AnimatedPressButton(
      onPressed: onTap ?? () {},
      child: Container(
        width: double.infinity,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: kLightGreen, width: 1.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            SizedBox(width: 10),
            Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: context.appTextDark)),
          ],
        ),
      ),
    );
  }
}

class AuthTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final bool obscureText;
  const AuthTextField({super.key, required this.controller, required this.hintText, required this.icon, this.obscureText = false});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: kInputDecoration(hintText, icon: icon),
    );
  }
}

class SocialButton extends StatelessWidget {
  final String text;
  final IconData iconData;
  const SocialButton({super.key, required this.text, required this.iconData});

  @override
  Widget build(BuildContext context) {
    return _SocialBtn(
      icon: iconData,
      label: text,
      color: iconData == Icons.facebook ? const Color(0xFF1877F2) : iconData == Icons.apple ? Colors.black : const Color(0xFFDB4437),
    );
  }
}

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});
  @override
  Widget build(BuildContext context) => const SignUpNamePage();
}
