import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:country_picker/country_picker.dart';
import 'package:country_state_city/country_state_city.dart' as csc;
import 'package:vorabukeen/Details/loginscreen.dart';
import 'package:vorabukeen/Work/mainshell.dart';
import 'package:vorabukeen/Work/user_session.dart';

class Createaccount extends StatefulWidget {
  const Createaccount({super.key});

  @override
  State<Createaccount> createState() => _CreateaccountState();
}

class _CreateaccountState extends State<Createaccount> {
  static const Color navy = Color(0xFF10266B);
  static const Color blue = Color(0xFF0B5FFF);
  static const Color grey = Color(0xFF667085);
  static const Color fieldBg = Color(0xFFF0F5FA);
  static const Color borderColor = Color(0xffE6EAF0);
  static const double borderWidth = 1.5;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _agreed = false;

  String _country = 'Nigeria';
  String _countryCode = 'NG';
  String? _state;
  List<csc.State> _states = [];
  bool _loadingStates = false;

  late final TapGestureRecognizer _loginTap = TapGestureRecognizer()
    ..onTap = () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Loginscreen()),
      );
    };

  @override
  void initState() {
    super.initState();
    _loadStates(_countryCode);
  }

  @override
  void dispose() {
    _loginTap.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _landmarkController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ---------- STATES ----------

  Future<void> _loadStates(String countryCode) async {
    setState(() {
      _loadingStates = true;
      _state = null;
      _states = [];
    });

    final result = await csc.getStatesOfCountry(countryCode);
    result.sort((a, b) => a.name.compareTo(b.name));

    if (!mounted) return;
    setState(() {
      _states = result;
      _loadingStates = false;
    });
  }

  void _showStatePicker() {
    if (_loadingStates) return;

    if (_states.isEmpty) {
      _showMessage('No states found for this country');
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: _states.length,
            itemBuilder: (_, index) {
              final item = _states[index];
              return ListTile(
                title: Text(
                  item.name,
                  style: const TextStyle(
                    color: navy,
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                onTap: () {
                  setState(() => _state = item.name);
                  Navigator.pop(context);
                },
              );
            },
          ),
        );
      },
    );
  }

  // ---------- ACTIONS ----------

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _createAccount() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmPasswordController.text;

    if (name.isEmpty ||
        email.isEmpty ||
        phone.isEmpty ||
        _addressController.text.trim().isEmpty) {
      _showMessage('Please fill in all required fields');
      return;
    }
    if (!email.contains('@') || !email.contains('.')) {
      _showMessage('Please enter a valid email address');
      return;
    }
    if (_state == null) {
      _showMessage('Please select your state');
      return;
    }
    if (password.length < 6) {
      _showMessage('Password must be at least 6 characters');
      return;
    }
    if (password != confirm) {
      _showMessage('Passwords do not match');
      return;
    }
    if (!_agreed) {
      _showMessage('Please agree to the Terms of Service and Privacy Policy');
      return;
    }
    await UserSession.save(
      name: name,
      landmark: _landmarkController.text.trim(),
      state: _state ?? '',
      country: _country,
      countryCode: _countryCode,
    );

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
      (route) => false,
    );

    // TODO: create the account here
  }

  // ---------- REUSABLE WIDGETS ----------

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xff10266B),
        fontSize: 12,
        fontFamily: 'Inter',
        fontStyle: FontStyle.normal,
        fontWeight: FontWeight.w500,
        height: 1.40,
      ),
    );
  }

  /// Same box style as the Country and State fields.
  Widget _inputBox({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization capitalization = TextCapitalization.none,
    bool obscure = false,
    Widget? suffix,
  }) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: fieldBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        textCapitalization: capitalization,
        obscureText: obscure,
        autocorrect: false,
        textAlignVertical: TextAlignVertical.center,
        style: TextStyle(
          color: Color.fromARGB(255, 2, 10, 33),
          fontSize: 13,
          fontFamily: 'Inter',
          fontStyle: FontStyle.normal,
          fontWeight: FontWeight.w500,
          height: 1.40,
        ),
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          hintText: hint,
          hintStyle: const TextStyle(
            color: grey,
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Icon(icon, color: grey, size: 20),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 40,
            minHeight: 40,
          ),
          suffixIcon: suffix,
          suffixIconConstraints: const BoxConstraints(
            minWidth: 40,
            minHeight: 40,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
        ),
      ),
    );
  }

  /// Tappable box used for Country and State.
  Widget _pickerBox({required String text, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: fieldBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor, width: borderWidth),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: grey,
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, color: grey),
          ],
        ),
      ),
    );
  }

  Widget _socialButton({required Widget icon, required String label}) {
    return Expanded(
      child: SizedBox(
        height: 40,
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
                  fontSize: 16,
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
              // const SizedBox(height: 25),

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
                'Let’s get you started.',
                style: TextStyle(
                  color: navy,
                  fontSize: 25,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w800,
                  height: 1.40,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'Create an account. Find your people.',
                style: TextStyle(
                  color: Color(0xff667085),
                  fontSize: 12,
                  fontFamily: 'Inter',
                  fontStyle: FontStyle.normal,
                  fontWeight: FontWeight.w500,
                  height: 1.40,
                ),
              ),

              const SizedBox(height: 30),
              _label('Full Name'),
              const SizedBox(height: 4),
              _inputBox(
                controller: _nameController,
                hint: 'Enter your full name',
                icon: Icons.person_outline,
                capitalization: TextCapitalization.words,
              ),

              const SizedBox(height: 20),
              _label('Email Address'),
              const SizedBox(height: 6),
              _inputBox(
                controller: _emailController,
                hint: 'your.email@example.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 20),
              _label('Phone Number'),
              const SizedBox(height: 6),
              _inputBox(
                controller: _phoneController,
                hint: '+234 123 456 7890',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: 20),
              _label('Landmark'),
              const SizedBox(height: 6),
              _inputBox(
                controller: _landmarkController,
                hint: 'Example: Federal Housing Estate',
                icon: Icons.place_outlined,
                capitalization: TextCapitalization.words,
              ),

              const SizedBox(height: 20),
              _label('Country'),
              const SizedBox(height: 6),
              _pickerBox(
                text: _country,
                onTap: () {
                  showCountryPicker(
                    context: context,
                    showPhoneCode: false,
                    favorite: ['NG'],
                    onSelect: (Country country) {
                      setState(() => _country = country.name);
                      _countryCode = country.countryCode;
                      _loadStates(country.countryCode);
                    },
                  );
                },
              ),

              const SizedBox(height: 20),
              _label('State / Region'),
              const SizedBox(height: 6),
              _pickerBox(
                text: _loadingStates
                    ? 'Loading states...'
                    : (_state ?? 'Select state'),
                onTap: _showStatePicker,
              ),

              const SizedBox(height: 20),
              _label('Map-Friendly Address'),
              const SizedBox(height: 6),
              _inputBox(
                controller: _addressController,
                hint: '15 Admiralty Way, Lekki Phase 1, Lagos',
                icon: Icons.map_outlined,
                capitalization: TextCapitalization.words,
              ),

              const SizedBox(height: 20),
              _label('Password'),
              const SizedBox(height: 6),
              _inputBox(
                controller: _passwordController,
                hint: 'Create a strong password',
                icon: Icons.lock_outline,
                obscure: !_isPasswordVisible,
                suffix: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    setState(() => _isPasswordVisible = !_isPasswordVisible);
                  },
                  icon: Icon(
                    _isPasswordVisible
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: grey,
                    size: 20,
                  ),
                ),
              ),

              const SizedBox(height: 20),
              _label('Confirm Password'),
              const SizedBox(height: 6),
              _inputBox(
                controller: _confirmPasswordController,
                hint: 'Repeat password',
                icon: Icons.lock_outline,
                obscure: !_isPasswordVisible,
              ),

              const SizedBox(height: 20),

              // TERMS CHECKBOX
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 26,
                    height: 26,
                    child: Checkbox(
                      value: _agreed,
                      onChanged: (v) => setState(() => _agreed = v ?? false),
                      shape: const CircleBorder(),
                      activeColor: blue,
                      side: const BorderSide(
                        color: Color(0xFFD0D5DD),
                        width: 1.5,
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'I agree to the Terms of Service and\nPrivacy Policy.',
                      style: TextStyle(
                        color: Color(0xff667085),
                        fontSize: 12,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w400,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // CREATE ACCOUNT BUTTON
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _createAccount,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Create account',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      height: 1.40,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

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
                        fontWeight: FontWeight.w400,
                        fontStyle: FontStyle.normal,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: borderColor, thickness: 2)),
                ],
              ),

              const SizedBox(height: 20),

              // APPLE AND GOOGLE
              Row(
                children: [
                  _socialButton(
                    icon: const Icon(Icons.apple, color: navy, size: 24),
                    label: 'Apple',
                  ),
                  const SizedBox(width: 12),
                  _socialButton(
                    icon: const Text(
                      'G',
                      style: TextStyle(
                        color: blue,
                        fontSize: 22,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    label: 'Google',
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // LOGIN LINK
              Center(
                child: Text.rich(
                  TextSpan(
                    text: 'Already have an account? ',
                    style: const TextStyle(
                      color: grey,
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      fontFamily: 'Inter',
                      height: 1.35,
                    ),
                    children: [
                      TextSpan(
                        text: 'Log in',
                        recognizer: _loginTap,
                        style: const TextStyle(
                          color: blue,
                          fontSize: 14,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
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
