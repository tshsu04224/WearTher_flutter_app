import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:geolocator/geolocator.dart';

class HomeScreen extends StatefulWidget {
  final int userId;
  const HomeScreen({Key? key, required this.userId}) : super(key: key);
  
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> outfits = [];
  int currentPage = 0;
  String district = 'Loading...';
  double currentTemp = 0.0;
  double maxTemp = 0.0;
  double minTemp = 0.0;
  double humidity = 0.0;
  double rainChance = 0.0;
  String weather_condition = '';

  @override
  void initState() {
    super.initState();
    fetchLocationAndWeather();
  }

  Future<void> fetchLocationAndWeather() async {
    try {
      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      double latitude = position.latitude;
      double longitude = position.longitude;

      final uri = Uri.parse('https://wearther-1073915238949.asia-east1.run.app/api/weather/current')
          .replace(queryParameters: {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
      });

      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          currentTemp = double.parse(data['current_temp'].toString());
          maxTemp = double.parse(data['max_temp'].toString());
          minTemp = double.parse(data['min_temp'].toString());
          humidity = double.parse(data['humidity'].toString());
          rainChance = double.parse(data['probability'].toString());
          weather_condition = '${data['weather_condition']}';
          district = '${data['townName']}｜${data['ctyName']}';
        });

        fetchRecommendedOutfits();
      } else {
        print('Failed to load weather: ${response.statusCode}');
      }
    } catch (e) {
      print('Location or weather error: $e');
      setState(() {
        district = 'Error fetching location';
      });
    }
  }

  Future<void> fetchRecommendedOutfits() async {
    try {
      final uri = Uri.parse('https://wearther-1073915238949.asia-east1.run.app/api/outfits/rcm/');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'users_id': widget.userId,
          'isRain': rainChance >= 30,
          'temper': currentTemp.round(),
          // 'users_id': 17,
          // 'isRain': false,
          // 'temper': 20,
        }),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          outfits = data;
        });
      } else {
        print('Failed to load outfit recommendations: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print('Error fetching outfits: $e');
    }
  }

  Future<void> toggleFavorite(bool current, int outfitsId) async {
    final uri = Uri.parse('https://wearther-1073915238949.asia-east1.run.app/api/favorites/');
    final body = json.encode({'users_id': widget.userId, 'outfits_id': outfitsId});
    final headers = {'Content-Type': 'application/json'};

    try {
      final response = current
          ? await http.delete(uri, headers: headers, body: body)
          : await http.post(uri, headers: headers, body: body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          outfits[currentPage]['isFavorited'] = !current;
        });
      } else {
        print('Failed to toggle favorite: ${response.statusCode}');
      }
    } catch (e) {
      print('Error toggling favorite: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();

    return Scaffold(
      backgroundColor: Color(0xDDE6EFF4),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 40),
            Text(
              district,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                fontFamily: 'Times New Roman',
              ),
            ),
            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                decoration: BoxDecoration(
                  color: Color(0xFFE7EFF0),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6)],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _weatherBlock(Icons.thermostat, '${currentTemp.toStringAsFixed(1)}°C', ''),
                    _weatherBlock(_getWeatherIcon(weather_condition), '${currentTemp.toStringAsFixed(1)}°C',
                      'H:${maxTemp.toStringAsFixed(1)}°C  L:${minTemp.toStringAsFixed(1)}°C'),
                    _weatherBlock(Icons.water_drop, '${rainChance.toStringAsFixed(1)}%', 'Humidity:${humidity.toStringAsFixed(0)}%'),
                  ],
                ),
              ),
            ),
            SizedBox(height: 40),
            Expanded(
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        width: 330,
                        height: 20,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(198, 31, 30, 30),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 55,
                    right: 55,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6)],
                          ),
                          padding: const EdgeInsets.only(top: 40, left: 24, right: 24, bottom: 25),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                height: 300,
                                child: PageView.builder(
                                  itemCount: 1000000,
                                  controller: PageController(initialPage: 0),
                                  onPageChanged: (index) {
                                    setState(() {
                                      currentPage = index % outfits.length;
                                    });
                                  },
                                  itemBuilder: (context, index) {
                                    if (outfits.isEmpty) return SizedBox();
                                    final actualIndex = index % outfits.length;
                                    final outfit = outfits[actualIndex];
                                    return Container(
                                      width: double.infinity,
                                      // color: const Color(0xFFE6ECEC),
                                      child: Stack(
                                        children: [
                                          Center(
                                            child: Image.network(
                                              outfit['image_url'],
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                          Positioned(
                                            bottom: 8,
                                            right: 8,
                                            child: IconButton(
                                              icon: Icon(
                                                Icons.favorite,
                                                color: outfit['isFavorited'] == true ? Colors.red : Colors.grey[400],
                                                size: 28,
                                              ),
                                              onPressed: () => toggleFavorite(outfit['isFavorited'] == true, outfit['id']),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                DateFormat('yyyy MM dd').format(today),
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontFamily: 'DS-Digital',
                                  letterSpacing: 8,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(outfits.length, (i) {
                            return Container(
                              margin: EdgeInsets.symmetric(horizontal: 4),
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i == currentPage ? Colors.black : Colors.grey[600],
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  IconData _getWeatherIcon(String condition) {
    switch (condition.toLowerCase()) {
      case '晴':
        return Icons.wb_sunny;
      case '陰':
        return Icons.wb_cloudy;
      case '雨':
        return Icons.umbrella; // 或 Icons.grain
      default:
        return Icons.wb_cloudy; // 預設顯示雲
    }
  }

  Widget _weatherBlock(IconData icon, String mainText, String subText) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, size: 30),
            const SizedBox(width: 6),
            Text(
              mainText,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        if (subText.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            subText,
            style: const TextStyle(fontSize: 13, color: Color.fromARGB(255, 100, 100, 100)),
            textAlign: TextAlign.center,
          ),
        ]
      ],
    );
  }
}
