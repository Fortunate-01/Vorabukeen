import 'package:flutter/material.dart';
import 'package:vorabukeen/Work/booking.dart';
import 'package:vorabukeen/Work/message.dart';
import 'package:vorabukeen/Work/profile.dart';
import 'package:vorabukeen/work/home_page.dart';
import 'package:vorabukeen/Work/nearby_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final List<Widget> _pages = const [
    Homepage(),
    NearbyPage(),
    Booking(),
    Message(),
    Profile(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xffE6EAF0))),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(0, Icons.home_outlined, Icons.home, 'Home'),
                _navItem(
                  1,
                  Icons.location_on_outlined,
                  Icons.location_on,
                  'Nearby',
                ),
                _navItem(
                  2,
                  Icons.calendar_month_outlined,
                  Icons.calendar_month,
                  'Bookings',
                ),
                _navItem(
                  3,
                  Icons.chat_bubble_outline,
                  Icons.chat_bubble,
                  'Messages',
                ),
                _navItem(4, Icons.person_outline, Icons.person, 'Profile'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int i, IconData icon, IconData activeIcon, String label) {
    final bool active = _index == i;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _index = i),
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              active ? activeIcon : icon,
              color: active ? Color(0xff0860F5) : Color(0xff667085),
              size: 22,
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                color: active ? Color(0xff0860F5) : Color(0xff667085),
                fontSize: 12,
                fontFamily: 'Inter',
                fontWeight: active ? FontWeight.w900 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// /// Temporary screen for tabs you have not built yet.
// class PlaceholderPage extends StatelessWidget {
//   final String title;
//   const PlaceholderPage({super.key, required this.title});

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Center(
//         child: Text(
//           title,
//           style: const TextStyle(
//             color: Color(0xFF10266B),
//             fontSize: 40,
//             fontFamily: 'Inter',
//             fontWeight: FontWeight.w800,
//           ),
//         ),
//       ),
//     );
//   }
// }
