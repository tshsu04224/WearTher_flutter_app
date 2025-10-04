import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:weather_outfit_app/main.dart';
import 'home_screen.dart';

class StyleSelectionScreen extends StatefulWidget {
  final int usersId;

  const StyleSelectionScreen({super.key, required this.usersId});

  @override
  State<StyleSelectionScreen> createState() => _StyleSelectionScreenState();
}

class _StyleSelectionScreenState extends State<StyleSelectionScreen> {
  List<dynamic> outfits = [];
  Set<int> selectedOutfitIds = {};

  @override
  void initState() {
    super.initState();
    fetchOutfits();
  }

  Future<void> fetchOutfits() async {
    final List<int> outfitIds = [7, 8, 10, 1, 11, 9, 2, 4, 12, 13, 5];
    List<dynamic> loaded = [];

    for (final id in outfitIds) {
      final res = await http.get(Uri.parse('https://wearther-1073915238949.asia-east1.run.app/api/outfits/$id'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        loaded.add(data['outfits']);
      }
    }

    setState(() {
      outfits = loaded;
    });
  }

  Future<void> submitFavorites() async {
    for (final id in selectedOutfitIds) {
      await http.post(
        Uri.parse('https://wearther-1073915238949.asia-east1.run.app/api/favorites/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'users_id': widget.usersId,
          'outfits_id': id
        }),
      );
    }
  }

  void _handleNext() async {
    await submitFavorites();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => MainScreen(userId: widget.usersId)),
    );
  }

  void _handleBack() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = (screenWidth - 60) / 2;

    final List<Widget> styleTiles = outfits.map((outfit) {
      final outfitId = outfit['id'];
      final style = outfit['style_tag'] ?? 'Unknown';
      final occasion = outfit['occasion_tag'] ?? '';
      final imageUrl = outfit['image_url'];
      final isSelected = selectedOutfitIds.contains(outfitId);

      return GestureDetector(
        onTap: () {
          setState(() {
            isSelected
                ? selectedOutfitIds.remove(outfitId)
                : selectedOutfitIds.add(outfitId);
          });
        },
        child: Container(
          width: cardWidth,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? Colors.blue : Colors.grey.shade400,
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: isSelected,
                    onChanged: (value) {
                      setState(() {
                        value == true
                            ? selectedOutfitIds.add(outfitId)
                            : selectedOutfitIds.remove(outfitId);
                      });
                    },
                  ),
                  Text(style, style: const TextStyle(fontSize: 16)),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  // color: const Color(0xFFDCE5E8),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.black12),
                ),
                child: imageUrl != null
                    ? Image.network(imageUrl, height: 160, fit: BoxFit.contain)
                    : const Center(child: Text('No image')),
              ),
              const SizedBox(height: 6),
              if (occasion.isNotEmpty)
                
                Center(
                  child: Text("$occasion",
                      style: const TextStyle(fontSize: 18, color: Colors.black54, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
        ),
      );
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFE7EFF0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select the Styles you Like',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    alignment: WrapAlignment.start,
                    children: styleTiles,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    onPressed: _handleBack,
                    child: const Text('back'),
                  ),
                  ElevatedButton(
                    onPressed: _handleNext,
                    child: const Text('Next'),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
