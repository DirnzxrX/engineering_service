import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../screens/requests_screen.dart';
import '../screens/schedule_screen.dart';
import '../screens/hotline_screen.dart';
import '../screens/profile_screen.dart';

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _currentIndex = 0;

  // List halaman yang akan ditampilkan saat tab bawah diklik
  // Pastikan HANYA ADA 5 ITEM di sini, sesuai urutan tombolnya.
  final List<Widget> _pages = [
    const HomeScreen(),       // Index 0: Home
    const RequestsScreen(),   // Index 1: Requests
    const ScheduleScreen(),   // Index 2: Schedule
    const HotlineScreen(),    // Index 3: Hotline
    const ProfileScreen(),    // Index 4: Profile
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        // Type fixed agar background color dan label tetap terlihat
        type: BottomNavigationBarType.fixed, 
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_outlined),
            activeIcon: Icon(Icons.assignment),
            label: 'Requests',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon: Icon(Icons.calendar_today),
            label: 'Schedule',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.headset_mic_outlined),
            activeIcon: Icon(Icons.headset_mic),
            label: 'Hotline',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}