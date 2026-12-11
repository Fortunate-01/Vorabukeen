import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:vorabukeen/Details/createaccount.dart';
import 'dart:ui' show lerpDouble;

import 'package:vorabukeen/Details/loginscreen.dart';

class OnboardingItem {
  final String image;
  final String tag;
  final String title;
  final String description;

  const OnboardingItem({
    required this.image,
    required this.tag,
    required this.title,
    required this.description,
  });
}

class Splash2 extends StatefulWidget {
  const Splash2({super.key});

  @override
  State<Splash2> createState() => _Splash2State();
}

class _Splash2State extends State<Splash2> {
  static const Color navy = Color(0xFF10266B);
  static const Color blue = Color(0xFF0B5FFF);
  // static const Color grey = Color(0xFF667085);

  static const double activeWidth = 33;
  static const double activeHeight = 10;
  static const double dotSize = 10;
  static const double dotGap = 3;

  final PageController _controller = PageController();
  int _currentPage = 0;

  // Change the images and text for pages 2 and 3 here
  final List<OnboardingItem> _items = const [
    OnboardingItem(
      image: 'assets/images/sen1.png',
      tag: 'DISCOVER LOCAL EXPERTS',
      title: 'Your next great find\nis right nearby.',
      description:
          'From a fresh look to a quick repair, find\nthe right hands for life\'s everyday needs.',
    ),
    OnboardingItem(
      image: 'assets/images/sen2.png',
      tag: 'BOOK WITH CONFIDENCE',
      title: 'Good skills. Great\nopportunities.',
      description:
          'Showcase your skills, collect real reviews and set\nthe hours that work for you.',
    ),
    OnboardingItem(
      image: 'assets/images/sen3.png',
      tag: 'MAKE ROOM FOR MORE',
      title: 'Less to-do.\nMore time for you.',
      description:
          'Book, pay and stay in touch in one place.\nWe’ll help you take care of the details.',
    ),
  ];

  bool get _isLastPage => _currentPage == _items.length - 1;

  void _next() {
    if (_isLastPage) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  void _skip() {
    _controller.animateToPage(
      _items.length - 1,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void _finish() {
    // TODO: navigate to your create account
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const Createaccount()),
    );
  }

  // Navigate to Loginscreen
  late final TapGestureRecognizer _loginTap = TapGestureRecognizer()
    ..onTap = _goToLogin;

  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const Loginscreen()),
    );
  }

  @override
  void dispose() {
    _loginTap.dispose();
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // SizedBox(height: 0),
              // HEADER
              Row(
                children: [
                  const Text(
                    'VORABUKEEN',
                    style: TextStyle(
                      color: navy,
                      fontSize: 12,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  if (!_isLastPage)
                    GestureDetector(
                      onTap: _skip,
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          color: Color.fromARGB(255, 4, 13, 32),
                          fontSize: 14,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 16),

              // PAGES (image + text)
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _items.length,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemBuilder: (context, index) {
                    return _buildPage(_items[index]);
                  },
                ),
              ),

              const SizedBox(height: 6),

              // PAGE INDICATORS
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final double page =
                      (_controller.hasClients && _controller.page != null)
                      ? _controller.page!
                      : _currentPage.toDouble();

                  return Row(
                    children: List.generate(_items.length, (index) {
                      // 1 when this dot is the current page, 0 when far away
                      final double t = (1 - (page - index).abs()).clamp(
                        0.0,
                        1.0,
                      );

                      return Container(
                        margin: const EdgeInsets.only(right: dotGap),
                        width: lerpDouble(dotSize, activeWidth, t),
                        height: lerpDouble(dotSize, activeHeight, t),
                        decoration: BoxDecoration(
                          color: Color.lerp(const Color(0xFFE4E7EC), blue, t),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      );
                    }),
                  );
                },
              ),

              const SizedBox(height: 30),

              // CONTINUE BUTTON
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    _isLastPage ? 'Get Started' : 'Continue',
                    style: const TextStyle(
                      fontSize: 20,
                      color: Color(0xffFFFFFF),
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      height: 1.40,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // LOGIN LINK
              Center(
                child: Text.rich(
                  TextSpan(
                    text: 'Already have an account? ',
                    style: TextStyle(
                      color: Color(0xff667085),
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      fontFamily: 'Inter',
                      height: 1.35,
                    ),
                    children: [
                      TextSpan(
                        text: 'Log in',
                        recognizer: _loginTap,
                        style: TextStyle(
                          color: blue,
                          fontSize: 14,
                          fontFamily: 'Inter',
                          fontStyle: FontStyle.normal,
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

  Widget _buildPage(OnboardingItem item) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: AspectRatio(
              aspectRatio: 257 / 240,
              child: Image.asset(
                item.image,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            item.tag,
            style: const TextStyle(
              color: Color(0xff0860F5),
              fontSize: 12,
              fontFamily: 'Inter',
              height: 1.35,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.title,
            style: const TextStyle(
              color: Color(0xff10266B),
              fontSize: 30,
              height: 1.35,
              fontStyle: FontStyle.normal,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.description,
            style: const TextStyle(
              color: Color(0xff667085),
              fontSize: 14,
              height: 1.35,
              fontStyle: FontStyle.normal,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _indicator(bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(right: 6),
      width: isActive ? 34 : 6,
      height: isActive ? 15 : 6,
      decoration: BoxDecoration(
        color: isActive ? blue : const Color(0xFFDCE3EF),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
