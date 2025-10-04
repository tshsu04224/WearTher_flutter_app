import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';
import 'tryOn_screen.dart';

class FittingScreen extends StatefulWidget {
  final int userId;
  const FittingScreen({super.key, required this.userId});

  @override
  _FittingScreenState createState() => _FittingScreenState();
}

class _FittingScreenState extends State<FittingScreen> {
  final List<String> categories = ['All', 'Top', 'Bottom', 'Outerwear', 'Hat', 'Socks', 'Shoes', 'Accessories'];
  String selectedCategory = 'All';
  String searchKeyword = '';
  List<Map<String, dynamic>> clothes = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchClothes();
  }

  Future<void> _fetchClothes() async {
    setState(() => isLoading = true);
    try {
      final baseUrl = 'https://wearther-1073915238949.asia-east1.run.app/api/clothes/${widget.userId}';
      final uri = selectedCategory == 'All'
          ? Uri.parse(baseUrl)
          : Uri.parse('$baseUrl?category=$selectedCategory');

      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> clothesData = data['clothes'];
        setState(() {
          clothes = clothesData.cast<Map<String, dynamic>>();
        });
      } else {
        setState(() => clothes = []);
      }
    } catch (e) {
      print('Error: $e');
      setState(() => clothes = []);
    } finally {
      setState(() => isLoading = false);
    }
  }

  String safeString(dynamic value) => value?.toString() ?? '';

  Widget _getCategoryIcon(String category) {
    switch (category) {
      case 'Top':
        return FaIcon(FontAwesomeIcons.shirt, size: 22, color: Colors.black87);
      case 'Bottom':
        return Image.asset('assets/icons/pants.png', width: 30, height: 30);
      case 'Outerwear':
        return Image.asset('assets/icons/coat.png', width: 28, height: 28);
      case 'Hat':
        return FaIcon(FontAwesomeIcons.hatCowboy, size: 24, color: Colors.black87);
      case 'Socks':
        return FaIcon(FontAwesomeIcons.socks, size: 24, color: Colors.black87);
      case 'Shoes':
        return FaIcon(FontAwesomeIcons.shoePrints, size: 24, color: Colors.black87);
      case 'Accessories':
        return Icon(Icons.watch, size: 24, color: Colors.black87);
      case 'All':
      default:
        return Icon(Icons.category, size: 24, color: Colors.black87);
      }
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> filteredClothes = clothes.where((item) {
      final name = safeString(item['name']).toLowerCase();
      return name.contains(searchKeyword.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: Color(0xFFEAF1F5),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 搜尋框
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search for products',
                    border: InputBorder.none,
                    icon: Icon(Icons.search),
                  ),
                  onChanged: (value) {
                    setState(() {
                      searchKeyword = value;
                    });
                  },
                ),
              ),
            ),
            // 分類標題
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text("Categories", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            SizedBox(height: 8),
            // 分類篩選
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 16),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final isSelected = cat == selectedCategory;
                  return GestureDetector(
                    onTap: () {
                      setState(() => selectedCategory = cat);
                      _fetchClothes();
                    },
                    child: Container(
                      width: 70,
                      margin: EdgeInsets.only(right: 12),
                      child: Column(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected ? Colors.deepPurpleAccent.withOpacity(0.2) : Colors.white,
                              border: Border.all(
                                color: isSelected ? Colors.deepPurple : Colors.grey.shade300,
                                width: 2,
                              ),
                            ),
                            child: Center(child: _getCategoryIcon(cat)),
                          ),
                          SizedBox(height: 4),
                          Text(cat, style: TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 12),
            // 服飾列表
            Expanded(
              child: isLoading
                  ? Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filteredClothes.length,
                      itemBuilder: (context, index) {
                        final item = filteredClothes[index];
                        return Container(
                          margin: EdgeInsets.only(bottom: 24),
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                          ),
                          child: Column(
                            children: [
                              Container(
                                height: 220,
                                decoration: BoxDecoration(
                                  color: Color(0xFFDDE6EA),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Image.network(
                                    safeString(item['preview_pic_url']),
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stack) => Icon(Icons.broken_image),
                                  ),
                                ),
                              ),
                              SizedBox(height: 8),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      '${safeString(item['name'])}\n${safeString(item['category'])}',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        safeString(item['brand']),
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        '\$ ${safeString(item['price'])}',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () async {
                                        final url = Uri.parse(safeString(item['link_url']));
                                        try {
                                          await launchUrl(url, mode: LaunchMode.externalApplication);
                                        } catch (e) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Unable to open link')),
                                          );
                                        }
                                      },
                                      child: Text("Link"),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.lightBlue,
                                        foregroundColor: Colors.black,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (context) => TryOnPreviewScreen(userId: widget.userId, previewPicUrl: item['product_pic_url'])),
                                        );
                                      },
                                      child: Text("Try on"),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.lightBlue,
                                        foregroundColor: Colors.black,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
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
