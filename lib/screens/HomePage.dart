import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}


class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0; // Track the selected tab

  // List of pages for the tabs
  final List<Widget> _pages = [
    Center(child: Text("Feed")),
    Center(child: Text("Groups")),
    Center(child: Text("Make a Post")),
    Center(child: Text("Profile")),
   // Center(child: Text("AI")),
  ];

  // Update the selected tab index
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
//* bottom navigation bar
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex], // Display the selected page
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped, // Handle tab taps
        backgroundColor: Colors.black, // Set background color
      selectedItemColor: Colors.blue,  // Set color for selected item
      unselectedItemColor: Colors.white, // Set color for unselected items
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.group),
            label: 'Groups',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.post_add),
            label: 'Post',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        /*  BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: 'AI Plan', 
          ),*/
        ],
      ),
    );
  }
}