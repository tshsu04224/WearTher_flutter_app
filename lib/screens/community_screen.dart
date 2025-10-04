import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'post_screen.dart';

// Post 模型類別
class Post {
  final String imageUrl;
  final IconData weatherIcon;
  final List<String> tags;
  final String title;
  final String date;
  final int outfitsId;
  final int postId;

  Post({
    required this.imageUrl,
    required this.weatherIcon,
    required this.tags,
    required this.title,
    required this.date,
    required this.outfitsId,
    required this.postId,
  });

  static Future<Post> create(Map<String, dynamic> json) async {
    String condition = '';
    bool isRainy = false;
    try {
      final res = await http.get(Uri.parse('https://wearther-1073915238949.asia-east1.run.app/api/outfits/${json['outfits_id']}'));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        condition = decoded['outfits']['weather_condition'] ?? '';
        isRainy = decoded['outfits']['isRain'] ?? false;
      }
    } catch (_) {}

    IconData icon = Icons.cloud;
    if (isRainy) {
      icon = Icons.water_drop;
    } else {
      switch (condition) {
        case '寒冷':
          icon = Icons.ac_unit;
          break;
        case '涼爽':
          icon = Icons.air;
          break;
        case '舒適':
          icon = Icons.wb_cloudy;
          break;
        case '溫暖':
          icon = Icons.wb_sunny;
          break;
        case '炎熱':
          icon = Icons.whatshot;
          break;
      }
    }
    return Post(
      imageUrl: json['media_url'] ?? '',
      weatherIcon: icon,
      tags: [
        if (json['style_tag'] != null) json['style_tag'],
        if (json['occasion_tag'] != null) json['occasion_tag'],
      ],
      title: json['content'] ?? '',
      date: json['created_at']?.substring(0, 10) ?? '',
      outfitsId: json['outfits_id'] ?? 0,
      postId: json['id'] ?? 0,
    );
  }
}

// 主畫面元件
class CommunityScreen extends StatefulWidget {
  final int userId;

  const CommunityScreen({super.key, required this.userId});

  @override
  _CommunityScreenState createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  String searchText = '';
  String selectedSort = 'Recommended'; // 預設推薦排序
  List<String> sortOptions = ['Recommended', 'Latest'];

  List<Post> posts = [];

  @override
  void initState() {
    super.initState();
    fetchPosts(); // 預設抓推薦排序
  }

  Future<void> fetchPosts() async {
    // final sortKey = selectedSort.toLowerCase(); // 'recommended' 或 'latest'
    final url = Uri.parse('https://wearther-1073915238949.asia-east1.run.app/api/posts/${widget.userId}');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<Post> loaded = await Future.wait(
          (data['items'] as List).map((json) => Post.create(json)),
        );

        if (selectedSort == 'Latest') {
          loaded.sort((a, b) => b.date.compareTo(a.date)); // 字串格式yyyy-MM-dd可直接比較
        }

        setState(() => posts = loaded);
      } else {
        print('Failed to load posts: ${response.statusCode}');
      }
    } catch (e) {
      print('Error loading posts: $e');
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE7EFF0),
      body: SafeArea(
        child: Column(
          children: [
            // 搜尋列
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (value) => setState(() => searchText = value),
                      decoration: InputDecoration(
                        hintText: 'Search...',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {}, // optional 搜尋功能
                    child: const Text('search'),
                  ),
                ],
              ),
            ),
            // 排序器 Dropdown
            Padding(
              padding: const EdgeInsets.only(left: 16.0, bottom: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: DropdownButton<String>(
                  value: selectedSort,
                  onChanged: (newValue) {
                    setState(() {
                      selectedSort = newValue!;
                    });
                    fetchPosts(); // 根據排序重新取得資料
                  },
                  items: sortOptions
                      .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(e),
                          ))
                      .toList(),
                ),
              ),
            ),
            // 貼文列表（兩欄）
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  itemCount: posts.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.6,
                  ),
                  itemBuilder: (context, index) {
                    return PostCard(
                      post: posts[index],
                      userId: widget.userId,);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/create-post-step1', arguments: widget.userId);
        },
        backgroundColor: Colors.black87,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

// Post 顯示卡片元件
class PostCard extends StatelessWidget {
  final Post post;
  final int userId;

  const PostCard({super.key, required this.post, required this.userId});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PostDetailScreen(
              userId: userId,
              mediaUrl: post.imageUrl,
              content: post.title,
              outfitsId: post.outfitsId,
              postId: post.postId,
            ),
          ),
        );
      },
      child: Container(
        height: 280,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12, left: 12, right: 12),
              child: Container(
                height: 180,
                width: double.infinity,
                // color: const Color(0xFFE7EFF0),
                child: Center(
                  child: post.imageUrl.isNotEmpty
                      ? Image.network(post.imageUrl, fit: BoxFit.contain)
                      : const Icon(Icons.image, size: 48, color: Colors.grey),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(post.weatherIcon, size: 24, color: Colors.black87),
                            Wrap(
                              spacing: 4,
                              children: post.tags.map((tag) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.lightBlue.shade100,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(tag, style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic)),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(post.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14)),
                      ],
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Text(
                        post.date,
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

