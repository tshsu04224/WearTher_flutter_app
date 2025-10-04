import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'post_screen.dart';

class FavoritesScreen extends StatefulWidget {
  final int userId;

  const FavoritesScreen({super.key, required this.userId});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool showPosts = true;
  List<Map<String, dynamic>> items = [];

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    setState(() => items = []);
    if (showPosts) {
      await fetchLikedPosts();
    } else {
      await fetchFavoritedOutfits();
    }
  }

  Future<void> fetchLikedPosts() async {
    final url = 'https://wearther-1073915238949.asia-east1.run.app/api/likes/${widget.userId}';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final postIds = data['favorite'].map((e) => e['posts_id']).toList();

        final futures = postIds.map((postId) async {
          final postRes = await http.get(Uri.parse('https://wearther-1073915238949.asia-east1.run.app/api/posts/$postId'));
          if (postRes.statusCode == 200) {
            return json.decode(postRes.body)['post'];
          }
          return null;
        });

        final postDetails = await Future.wait(futures);
        setState(() {
          items = postDetails.whereType<Map<String, dynamic>>().toList();
        });
      }
    } catch (e) {
      print('Error fetching liked posts: $e');
    }
  }

  Future<void> fetchFavoritedOutfits() async {
    final url = 'https://wearther-1073915238949.asia-east1.run.app/api/favorites/${widget.userId}';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final outfitIds = data['favorite'].map((e) => e['outfits_id']).toList();

        final futures = outfitIds.map((id) async {
          final outfitRes = await http.get(Uri.parse('https://wearther-1073915238949.asia-east1.run.app/api/outfits/$id'));
          if (outfitRes.statusCode == 200) {
            return json.decode(outfitRes.body)['outfits'];
          }
          return null;
        });

        final outfitDetails = await Future.wait(futures);
        setState(() {
          items = outfitDetails.whereType<Map<String, dynamic>>().toList();
        });
      }
    } catch (e) {
      print('Error fetching favorite outfits: $e');
    }
  }

  Widget buildCard(Map<String, dynamic> item) {
    final imageUrl = (showPosts ? item['media_url'] : item['image_url']) ?? '';
    final outfitsId = item['outfits_id'];
    final postId = item['id'];
    final content = item['content'] ?? '';
    final weather = item['weather_condition'] ?? '';
    final occasion = item['occasion_tag'] ?? 'occasion';
    final style = item['style_tag'] ?? 'style';

    IconData icon = Icons.wb_cloudy;
    switch (weather) {
      case 'sunny':
      case '晴天':
        icon = Icons.wb_sunny;
        break;
      case 'rainy':
      case '雨天':
        icon = Icons.grain;
        break;
      case '寒冷':
        icon = Icons.ac_unit;
        break;
      case '溫暖':
        icon = Icons.wb_sunny;
        break;
    }

    return GestureDetector(
      onTap: () {
        if (showPosts) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PostDetailScreen(
                userId: widget.userId,
                mediaUrl: imageUrl,
                content: content,
                outfitsId: outfitsId,
                postId: postId,
              ),
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Container(
              height: 140,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFE7EFF0),
                borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
              ),
              child: imageUrl != null && imageUrl != ''
                  ? Image.network(imageUrl, fit: BoxFit.cover)
                  : const Icon(Icons.image, size: 48, color: Colors.grey),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 20, color: Colors.black54),
                  Wrap(
                    spacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.yellow.shade100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(occasion, style: const TextStyle(fontSize: 10)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(style, style: const TextStyle(fontSize: 10)),
                      ),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabStyle = (bool active) => TextStyle(
      fontWeight: active ? FontWeight.bold : FontWeight.normal,
      fontSize: 16,
      color: active ? Colors.black : Colors.grey,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFE7EFF0),
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.pop(context),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    setState(() {
                      showPosts = true;
                      fetchData();
                    });
                  },
                  child: Text('Posts', style: tabStyle(showPosts)),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      showPosts = false;
                      fetchData();
                    });
                  },
                  child: Text('Outfits', style: tabStyle(!showPosts)),
                ),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  itemCount: items.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.7,
                  ),
                  itemBuilder: (context, index) {
                    return buildCard(items[index]);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
