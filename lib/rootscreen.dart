import 'package:flutter/material.dart';
import 'package:hack4delhi/features/dashboard/views/dashboard_view.dart';
import 'package:hack4delhi/features/map/views/pollution_map_view.dart';
import 'package:hack4delhi/features/recommendations/views/recommendations_view.dart';

class Rootscreen extends StatefulWidget {
  const Rootscreen({super.key});

  @override
  State<Rootscreen> createState() => _RootscreenState();
}

class _RootscreenState extends State<Rootscreen> {
  int _selectedPage = 0;

  final List<Widget> _pages = const [
    DashboardView(),
    PollutionMapView(),
    RecommendationsView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedPage],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedPage,
        onTap: (value) {
          setState(() {
            _selectedPage = value;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Map',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.recommend),
            label: 'AI Recommendations',
          ),
        ],
      ),
    );
  }
}