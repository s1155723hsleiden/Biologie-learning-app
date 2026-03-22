import 'package:flutter/material.dart';
import 'package:uxade_med1/screens/home_screen.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(difficulty: '',),
    );
  }
}


class HomePage extends StatefulWidget {
  const HomePage({super.key, required String difficulty});

  @override
  State<HomePage> createState() => _HomePageState();
}


class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  final List<Widget> _pages = [
    HomeTabPage(),
    PostsTabPage(),
    ProfileTabPage(),
  ];

  void _onNavTapped(int index) {
    _pageController.animateToPage(
      index,
      duration: Duration(milliseconds: 300),
      curve: Curves.ease,
    );
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onNavTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: "Leaderboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profiel",
          ),
        ],
      ),
    );
  }
}

//
// 🔹 HOME PAGE MET TABS
//
class HomeTabPage extends StatelessWidget {
  const HomeTabPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Home"),
          bottom: TabBar(
            tabs: [
              Tab(text: "Games"),
              Tab(text: "Uitleg"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Center(child: Text("Games content")),
            Center(child: Text("Uitleg content")),
          ],
        ),
      ),
    );
  }
}

//
// 🔹 POSTS PAGE MET TABS
//
class PostsTabPage extends StatelessWidget {
  const PostsTabPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Leaderboard"),
          bottom: TabBar(
            tabs: [
              Tab(text: "Stand"),
              Tab(text: "Name"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Center(child: Text("Stand lijst")),
            Center(child: Text("Name lijst")),
          ],
        ),
      ),
    );
  }
}

//
// 🔹 PROFILE PAGE MET TABS
//
class ProfileTabPage extends StatelessWidget {
  const ProfileTabPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Profile"),
          bottom: TabBar(
            tabs: [
              Tab(text: "Info"),
              Tab(text: "Settings"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Center(child: Text("Profiel info")),
            Center(child: Text("Instellingen")),
          ],
        ),
      ),
    );
  }
}