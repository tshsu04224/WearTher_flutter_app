import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'community_screen.dart'; // My Community
import '../main.dart'; // 導回 MainScreen
import 'favorites_screen.dart'; // FavoritesScreen

class PersonalScreen extends StatefulWidget {
  final int userId;

  const PersonalScreen({super.key, required this.userId});

  @override
  State<PersonalScreen> createState() => _PersonalScreenState();
}

class _PersonalScreenState extends State<PersonalScreen> {
  String username = 'Loading...';

  @override
  void initState() {
    super.initState();
    fetchUsername();
  }

  Future<void> fetchUsername() async {
    final url = Uri.parse('https://wearther-1073915238949.asia-east1.run.app/api/posts/${widget.userId}');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['posts'] != null && data['posts'].isNotEmpty) {
          // 從第一篇貼文推導名稱（可替換為 content 或標題中的暱稱格式）
          setState(() => username = 'User #${widget.userId}');
        } else {
          setState(() => username = 'User #${widget.userId}');
        }
      } else {
        setState(() => username = 'User #${widget.userId}');
      }
    } catch (e) {
      setState(() => username = 'User #${widget.userId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> menuItems = [
      {'title': 'My Account', 'route': '/account'},
      {'title': 'My Community', 'type': 'self-community'},
      {'title': 'Outfit Room', 'index': 2},
      {'title': 'My Favorites', 'type': '/favorites'},
      {'title': 'Subscribe', 'route': '/subscribe'},
      {'title': 'Feedback', 'route': '/feedback'},
      {'title': 'Sign out', 'route': '/auth'},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFE7EFF0),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 50,
                    backgroundImage: AssetImage('assets/avatar_placeholder.png'),
                    backgroundColor: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    username, // 顯示使用者名稱
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(thickness: 1),
            const SizedBox(height: 12),

            // Menu
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                itemCount: menuItems.length,
                itemBuilder: (context, index) {
                  final item = menuItems[index];
                  return InkWell(
                    onTap: () {
                      if (item['type'] == 'self-community') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CommunityScreen(userId: widget.userId),
                          ),
                        );
                      } else if (item.containsKey('index')) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MainScreen(
                              userId: widget.userId,
                              initialIndex: item['index'],
                            ),
                          ),
                        );
                      } else if(item['type'] == 'My Favorites') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FavoritesScreen(userId: widget.userId),
                          ),
                        );
                      }else {
                        Navigator.pushNamed(context, item['route']);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Colors.grey, width: 0.8),
                        ),
                      ),
                      child: Text(
                        item['title'],
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
