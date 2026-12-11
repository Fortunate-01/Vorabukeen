import 'package:flutter/material.dart';

import 'package:flutter/gestures.dart';
import 'package:vorabukeen/Details/createaccount.dart';
import 'package:vorabukeen/Details/forgetpassword.dart';
import 'package:vorabukeen/Work/mainshell.dart';

class Loginscreen extends StatefulWidget {
  const Loginscreen({super.key});

  @override
  State<Loginscreen> createState() => _LoginscreenState();
}

class _LoginscreenState extends State<Loginscreen> {
  static const Color navy = Color(0xFF10266B);
  static const Color blue = Color(0xFF0B5FFF);
  static const Color grey = Color(0xFF667085);
  // static const Color white = Color(0xFFFFFFFF);
  // static const Color fieldBg = Color(0xFFF0F5FA);
  static const Color borderColor = Color(0xffE6EAF0);
  static const double borderWidth = 1.5;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  late final TapGestureRecognizer _signUpTap = TapGestureRecognizer()
    ..onTap = _goToSignUp;

  @override
  void dispose() {
    _signUpTap.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ---------- NAVIGATION ----------

  void _goToSignUp() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const Createaccount()),
    );
  }

  void _goToForgotPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ForgotPassword()),
    );
  }

  void _login() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Please enter your email and password');
      return;
    }
    if (!email.contains('@') || !email.contains('.')) {
      _showMessage('Please enter a valid email address');
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
      (route) => false,
    );
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // ---------- REUSABLE WIDGETS ----------

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: navy,
        fontSize: 12,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
        height: 1.40,
      ),
    );
  }

  Widget _inputBox({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    bool obscure = false,
    Widget? suffix,
  }) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscure,
        autocorrect: false,
        textAlignVertical: TextAlignVertical.center,
        style: const TextStyle(color: navy, fontFamily: 'Inter', fontSize: 15),
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          hintText: hint,
          hintStyle: const TextStyle(
            color: grey,
            fontFamily: 'Inter',
            fontSize: 15,
            fontWeight: FontWeight.w400,
          ),
          suffixIcon: suffix,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  Widget _socialButton({required Widget icon, required String label}) {
    return Expanded(
      child: SizedBox(
        height: 52,
        child: OutlinedButton(
          onPressed: () {
            // TODO: social sign in
          },
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            side: const BorderSide(color: borderColor),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  color: navy,
                  fontSize: 15,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- BUILD ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // BACK ARROW + LOGO
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: SizedBox(
                      width: 45,
                      height: 45,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Icon(
                          Theme.of(context).platform == TargetPlatform.iOS
                              ? Icons.arrow_back_ios_new
                              : Icons.arrow_back,
                          color: Colors.black,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Image.asset('assets/images/logov.png', width: 36, height: 36),
                ],
              ),

              const SizedBox(height: 4),
              const Text(
                'Welcome back.',
                style: TextStyle(
                  color: Color(0xff10266B),
                  fontSize: 28,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w900,
                  height: 1.40,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Log in to find local experts and keep your\neveryday plans moving.',
                style: TextStyle(
                  color: Color(0xff667085),
                  fontSize: 14,
                  fontFamily: 'Inter',
                  fontStyle: FontStyle.normal,
                  fontWeight: FontWeight.w400,
                  height: 1.40,
                ),
              ),

              const SizedBox(height: 25),
              _label('Email address'),
              const SizedBox(height: 6),
              _inputBox(
                controller: _emailController,
                hint: 'you@example.com',
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 20),
              _label('Password'),
              const SizedBox(height: 6),
              _inputBox(
                controller: _passwordController,
                hint: 'Enter your password',
                obscure: !_isPasswordVisible,
                suffix: IconButton(
                  onPressed: () {
                    setState(() => _isPasswordVisible = !_isPasswordVisible);
                  },
                  icon: Icon(
                    _isPasswordVisible
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: grey,
                    size: 22,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // FORGOT PASSWORD
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: _goToForgotPassword,
                  child: const Text(
                    'Forgot password?',
                    style: TextStyle(
                      color: blue,
                      fontSize: 14,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // LOG IN BUTTON
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Log in',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // OR CONTINUE WITH
              const Row(
                children: [
                  Expanded(child: Divider(color: borderColor, thickness: 2)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'or continue with',
                      style: TextStyle(
                        color: Color(0xff667085),
                        fontSize: 15,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: borderColor, thickness: 2)),
                ],
              ),

              const SizedBox(height: 24),

              // APPLE AND GOOGLE
              Row(
                children: [
                  _socialButton(
                    icon: const Icon(Icons.apple, color: navy, size: 30),
                    label: 'Apple',
                  ),
                  const SizedBox(width: 12),
                  _socialButton(
                    icon: const Text(
                      'G',
                      style: TextStyle(
                        color: blue,
                        fontSize: 25,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    label: 'Google',
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // SIGN UP LINK
              Center(
                child: Text.rich(
                  TextSpan(
                    text: 'New to Vorabukeen? ',
                    style: const TextStyle(
                      color: Color(0xff667085),
                      fontSize: 15,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w400,
                    ),
                    children: [
                      TextSpan(
                        text: 'Sign up',
                        recognizer: _signUpTap,
                        style: const TextStyle(
                          color: blue,
                          fontSize: 15,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // BOTTOM NOTE
              const Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      color: Color(0xFF276C3A),
                      size: 25,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Your next great service is a tap away.',
                      style: TextStyle(
                        color: Color(0xff667085),
                        fontSize: 15,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
