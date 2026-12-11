import 'package:flutter/material.dart';

class Paybooking extends StatefulWidget {
  const Paybooking({super.key});

  @override
  State<Paybooking> createState() => _PaybookingState();
}

class _PaybookingState extends State<Paybooking> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Center(child: Text('Pay Booking Page')),
        ),
      ),
    );
  }
}
