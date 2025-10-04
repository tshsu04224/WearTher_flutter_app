import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/community_screen.dart'; // 社群頁面
import 'screens/fitting_screen.dart';   // 試穿頁面
import 'screens/personal_screen.dart';
import 'screens/signIn_screen.dart';
import 'screens/create_post1.dart'; // 創建貼文第一步

void main() {
  runApp(const WeatherOutfitApp());
}

class WeatherOutfitApp extends StatelessWidget {
  const WeatherOutfitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/auth',
      onGenerateRoute: (settings) {
        if (settings.name == '/create-post-step1') {
          final userId = settings.arguments as int;
          return MaterialPageRoute(
            builder: (context) => CreatePostStep1(userId: userId),
          );
        }
        return null;
      },
      routes: {
        '/auth': (context) => SignInScreen(),
      },
    );
  }
}

class MainScreen extends StatefulWidget {
  final int userId;
  final int initialIndex;

  const MainScreen({super.key, required this.userId, this.initialIndex = 0});

  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int _currentIndex;

  List<Widget> get _pages => [
    HomeScreen(userId: widget.userId),
    CommunityScreen(userId: widget.userId),
    FittingScreen(userId: widget.userId),
    PersonalScreen(userId: widget.userId),
    // MainScreen(userId: widget.userId),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex; // 使用初始 index
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF7ABEFF),
        unselectedItemColor: Colors.grey,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.checkroom), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
        ],
      ),
    );
  }
}
