import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'fitting_screen.dart';

class TryOnPreviewScreen extends StatefulWidget {
  final String previewPicUrl;
  final int userId;

  const TryOnPreviewScreen({super.key, required this.userId, required this.previewPicUrl});

  @override
  _TryOnPreviewScreenState createState() => _TryOnPreviewScreenState();
}

class _TryOnPreviewScreenState extends State<TryOnPreviewScreen> {
  final baseUrl = 'https://wearther-1073915238949.asia-east1.run.app/api/vton/';

  File? _avatarImage;        // 使用者上傳的全身照
  String? _generatedImage;     // 後端回傳的生成圖片
  bool _isLoading = false;    // 處理加載狀態

  Future<void> _pickAvatarImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _avatarImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _submitTryOnRequest() async {
    if (_avatarImage == null) return;

    setState(() {
    _isLoading = true;
  });

    final uri = Uri.parse('https://wearther-1073915238949.asia-east1.run.app/api/vton/');
    var request = http.MultipartRequest('POST', uri)
      ..fields['clothes_url'] = widget.previewPicUrl
      ..fields['avatar_sex'] = 'female' // or your login state
      ..files.add(await http.MultipartFile.fromPath('avatar_image', _avatarImage!.path));

    final response = await request.send();

    if (response.statusCode == 200) {
      final responseBody = await response.stream.bytesToString(); // ⬅️ 把資料當字串解析
      final data = json.decode(responseBody); // ⬅️ 轉成 Map
      final imageUrl = data['image_url'];

      setState(() {
        _generatedImage = imageUrl; // 你要定義成 String? _generatedImageUrl
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Try-on failed.')),
      );
    }

    setState(() {
      _isLoading = false;
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF7FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(
          color: Colors.black,
          onPressed: () {
            Navigator.pop(context); // ✅ 返回上一頁並保留底部導覽列
          },
        ),
      ),
      body: Column(
        children: [
          // Top description
          Container(
            width: double.infinity,
            color: const Color(0xFFFFF6B3),
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: const Column(
              children: [
                Text("Virtual Try-On", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                SizedBox(height: 6),
                Text("Upload your full-body photo and try on selected outfits virtually."),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Upload image
          GestureDetector(
            onTap: _pickAvatarImage,
            child: Container(
              width: 230,
              height: 300,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _avatarImage != null
              ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(_avatarImage!, fit: BoxFit.cover),
              )
              : const Center(
                child: Icon(Icons.add_a_photo, size: 40, color: Colors.grey),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Generated image area
          Expanded(
            child: Center(
              child: _generatedImage != null
              ? Image.network(_generatedImage!, width: 230, height: 300, fit: BoxFit.cover)
              : const Text("Try-on result will appear here", style: TextStyle(color: Colors.grey)),
            ),
          ),

          // Try On button
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: ElevatedButton(
              onPressed: (_isLoading || _avatarImage == null) ? null : _submitTryOnRequest,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.lightBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                disabledBackgroundColor: Colors.grey.shade300,
              ),
            child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Padding(
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                child: Text("Try On", style: TextStyle(fontSize: 18)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
