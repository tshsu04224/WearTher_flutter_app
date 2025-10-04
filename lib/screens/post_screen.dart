import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class Post {
  final int outfitsId;
  final String mediaUrl;
  final String content;

  Post({
    required this.outfitsId,
    required this.mediaUrl,
    required this.content,
  });
}

class PostDetailScreen extends StatefulWidget {
  final int userId;
  final int postId;
  final String mediaUrl;
  final String content;
  final int outfitsId;

  const PostDetailScreen({
    super.key,
    required this.userId,
    required this.postId,
    required this.mediaUrl,
    required this.content,
    required this.outfitsId,
  });

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  Map<String, dynamic>? outfitData;
  bool isFavorite = false;
  bool isLiked = false;
  int? likeId;

  @override
  void initState() {
    super.initState();
    fetchOutfitData();
  }

  Future<void> fetchOutfitData() async {
    final res = await http.get(
      Uri.parse('https://wearther-1073915238949.asia-east1.run.app/api/outfits/${widget.outfitsId}'),
    );
    if (res.statusCode == 200) {
      final jsonBody = json.decode(res.body);
      setState(() {
        outfitData = jsonBody['outfits'];
      });
    }
  }

  Future<void> toggleLike() async {
    const url = 'https://wearther-1073915238949.asia-east1.run.app/api/likes/';
    final headers = {'Content-Type': 'application/json'};
    final body = jsonEncode({
      "users_id": widget.userId,
      "posts_id": widget.postId,
    });
    print(body);
    try {
      final response = await http.post(Uri.parse(url), headers: headers, body: body);
      if (response.statusCode == 201) {
        setState(() {
          isLiked = true;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('按讚失敗：${response.statusCode}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('請求錯誤: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE7EFF0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Post', style: TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 拍立得框 + 按讚
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
              ),
              padding: const EdgeInsets.all(12),
              child: Stack(
                children: [
                  Column(
                    children: [
                      Image.network(widget.mediaUrl, fit: BoxFit.contain),
                      const SizedBox(height: 12),
                      Text(
                        widget.content,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Positioned(
                    bottom: 30,
                    left: 8,
                    child: IconButton(
                      iconSize: 32,
                      icon: Icon(
                        isLiked ? Icons.thumb_up : Icons.thumb_up_alt_outlined,
                        color: isLiked ? Colors.blueAccent : const Color.fromARGB(255, 105, 105, 105),
                      ),
                      onPressed: isLiked ? null : toggleLike,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            if (outfitData != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          outfitData!['image_url'],
                          width: 180,
                          height: 250,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        bottom: 4,
                        right: 4,
                        child: IconButton(
                          icon: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: Colors.redAccent,
                            size: 28,
                          ),
                          onPressed: () async {
                            final url = Uri.parse('https://wearther-1073915238949.asia-east1.run.app/api/favorites/');
                            final headers = {'Content-Type': 'application/json'};
                            final body = jsonEncode({
                              "users_id": widget.userId,
                              "outfits_id": widget.outfitsId,
                            });

                            try {
                              final response = isFavorite
                                  ? await http.delete(url, headers: headers, body: body)
                                  : await http.post(url, headers: headers, body: body);

                              if (response.statusCode == 200 || response.statusCode == 201) {
                                setState(() => isFavorite = !isFavorite);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('操作失敗：${response.statusCode}')),
                                );
                              }
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('請求錯誤: $e')),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 30),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 60, left: 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'style: ${outfitData!['style_tag'] ?? '-'}',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'weather: ${outfitData!['weather_condition'] ?? '-'}',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'occasion: ${outfitData!['occasion_tag'] ?? '-'}',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
