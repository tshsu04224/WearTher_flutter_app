import 'package:flutter/material.dart';
import 'create_post2.dart';

class CreatePostStep1 extends StatefulWidget {
  final int userId;
  const CreatePostStep1({super.key, required this.userId});

  @override
  _CreatePostStep1State createState() => _CreatePostStep1State();
}

class _CreatePostStep1State extends State<CreatePostStep1> {
  final TextEditingController _imageUrlController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  void _goToNextStep() {
    final imageUrl = _imageUrlController.text.trim();

    if (imageUrl.isEmpty || !imageUrl.startsWith('http')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('請輸入有效的圖片網址')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreatePostStep2(
          userId: widget.userId,
          imageUrl: imageUrl,
          content: _contentController.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final previewUrl = _imageUrlController.text.trim();

    return Scaffold(
      backgroundColor: const Color(0xFFE7EFF0),
      appBar: AppBar(
        title: const Text('Post', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 圖片網址輸入欄位
            TextField(
              controller: _imageUrlController,
              decoration: const InputDecoration(
                labelText: '圖片網址',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),

            // 圖片預覽
            Container(
              height: 300,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(12),
              ),
              child: previewUrl.isNotEmpty
                  ? Image.network(
                      previewUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Text('無法載入圖片'),
                      ),
                    )
                  : const Center(
                      child: Text('請輸入圖片網址'),
                    ),
            ),
            const SizedBox(height: 20),

            // 貼文內容欄位
            TextField(
              controller: _contentController,
              maxLines: 8,
              decoration: const InputDecoration(
                hintText: 'Content……',
                border: OutlineInputBorder(),
              ),
            ),

            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 0, 30, 50),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: _goToNextStep,
                    child: const Text('Next'),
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
