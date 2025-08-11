import 'package:flutter/material.dart';
import 'package:loginpage/MainPage/Profile/profile.dart';
import 'package:loginpage/MainPage/Cart/cart.dart';
import 'package:loginpage/MainPage/Message/message.dart';
import 'package:loginpage/MainPage/homepage.dart';

class Mainpage extends StatefulWidget {
  const Mainpage({super.key});

  @override
  State<Mainpage> createState() => _MainpageState();
}

class _MainpageState extends State<Mainpage> {
  int _currentIndex = 0;

  final List<Widget> pages = [
    const homepage(),
    const message(),
    const cart(),
    const profile(),
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.message), label: "Messages"),
          BottomNavigationBarItem(icon: Icon(Icons.card_travel_outlined), label: "Cart"),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: "Profile"),
        ],
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
