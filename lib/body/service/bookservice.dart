import 'package:flutter/material.dart';

class Bookservice extends StatefulWidget {
  const Bookservice({super.key});

  @override
  State<Bookservice> createState() => _BookserviceState();
}

class _BookserviceState extends State<Bookservice> {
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
              // BACK ARROW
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
                  // const Spacer(),
                  // Image.asset('assets/images/logov.png', width: 36, height: 36),
                ],
              ),
              // const SizedBox(height: 16),
              Text(
                '1 of 2 · Booking',
                style: TextStyle(
                  fontSize: 11,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.bold,
                  height: 1.4,
                  color: Color(0xff0860F5),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Book Service',
                style: TextStyle(
                  fontSize: 28,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.bold,
                  height: 1.4,
                  color: Color(0xff10266B),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Confirm your booking details',
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w400,
                  height: 1.4,
                  color: Color(0xff667085),
                  fontStyle: FontStyle.normal,
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Text(
                    'Number of People',
                    style: TextStyle(
                      color: Color(0xff10266B),
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      height: 1.40,
                    ),
                  ),
                  Spacer(),
                  Container(),
                ],
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/paybooking');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xff0860F5),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Continue to Payment',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                          height: 1.40,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              Center(
                child: Text(
                  'You’ll review and pay securely on the next step.',
                  style: TextStyle(
                    color: Color(0xff667085),
                    fontSize: 10,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                    fontStyle: FontStyle.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
