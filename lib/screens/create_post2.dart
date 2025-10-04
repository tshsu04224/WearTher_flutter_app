import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:weather_outfit_app/main.dart';

class CreatePostStep2 extends StatefulWidget {
  final int userId;
  final String content;
  final String imageUrl;

  const CreatePostStep2({
    super.key,
    required this.userId,
    required this.content,
    required this.imageUrl,
  });

  @override
  _CreatePostStep2State createState() => _CreatePostStep2State();
}

class _CreatePostStep2State extends State<CreatePostStep2> {
  final Map<String, TextEditingController> _fields = {
    'Hat': TextEditingController(),
    'Jacket': TextEditingController(),
    'Top': TextEditingController(),
    'Bottoms': TextEditingController(),
    'Socks': TextEditingController(),
    'Shoes': TextEditingController(),
    'Accessories': TextEditingController(),
  };

  String? _generatedImageUrl;
  bool _isLoading = false;

  Future<void> _generateImage() async {
    setState(() => _isLoading = true);
    try {
      final prompt = _fields.values.map((c) => c.text).where((s) => s.isNotEmpty).join(', ');
      if (prompt.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('請至少輸入一項服裝資訊')),
        );
        setState(() => _isLoading = false);
        return;
      }

      final imageResponse = await http.post(
        Uri.parse('https://wearther-1073915238949.asia-east1.run.app/api/generate/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"prompt": prompt}),
      );

      if (imageResponse.statusCode != 200) throw Exception('Image generation failed');
      final imageUrl = jsonDecode(imageResponse.body)['image_url'];
      setState(() => _generatedImageUrl = imageUrl);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('產圖失敗: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _postToBackend() async {
    if (_generatedImageUrl == null) return;

    setState(() => _isLoading = true);
    try {
      print('create outfit request:');
      print(jsonEncode({
        "clothes": _fields.values.map((c) => c.text).where((s) => s.isNotEmpty).toList(),
        "image_url": _generatedImageUrl,
      }));

      // 1. 建立 outfit
      final outfitRes = await http.post(
        Uri.parse('https://wearther-1073915238949.asia-east1.run.app/api/outfits/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "clothes": _fields.values.map((c) => c.text).where((s) => s.isNotEmpty).toList(),
          "image_url": _generatedImageUrl,
        }),
      );
      if (outfitRes.statusCode != 201) throw Exception('建立穿搭失敗');
      final outfitsId = jsonDecode(outfitRes.body)['outfits_id'];

      // 2. 建立每個 clothing item
      for (final entry in _fields.entries) {
        if (entry.value.text.isEmpty) continue;
        await http.post(
          Uri.parse('https://wearther-1073915238949.asia-east1.run.app/api/outfits/outfit_items/'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            "outfits_id": outfitsId,
            "category": entry.key,
            "name": entry.value.text,
          }),
        );
      }

      // 3. 建立貼文，media_url 用使用者輸入的圖片網址
      await http.post(
        Uri.parse('https://wearther-1073915238949.asia-east1.run.app/api/posts/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "users_id": widget.userId,
          "outfits_id": outfitsId,
          "content": widget.content,
          "media_url": widget.imageUrl,
        }),
      );

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => MainScreen(userId: widget.userId, initialIndex: 1)),
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('發布貼文失敗: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  List<Widget> buildFieldWidgets() {
    return _fields.entries.map((entry) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 100,
              child: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            Expanded(
              child: TextField(
                controller: entry.value,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE7EFF0),
      appBar: AppBar(
        title: const Text('Post', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              height: 300,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: _generatedImageUrl == null
                  ? const Center(child: Text('Generated image will appear here', style: TextStyle(color: Colors.grey)))
                  : Image.network(_generatedImageUrl!, fit: BoxFit.contain),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _generateImage,
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Generate image'),
            ),
            const SizedBox(height: 16),
            ...buildFieldWidgets(),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 0, 30, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Back'),
                  ),
                  ElevatedButton(
                    onPressed: _generatedImageUrl != null && !_isLoading ? _postToBackend : null,
                    child: const Text('Post'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
