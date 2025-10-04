import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'style_selection_screen.dart';

class BasicInfoScreen extends StatefulWidget {
  final String email;
  final String password;

  const BasicInfoScreen({super.key, required this.email, required this.password});

  @override
  State<BasicInfoScreen> createState() => _BasicInfoScreenState();
}

class _BasicInfoScreenState extends State<BasicInfoScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _birthdayController = TextEditingController();
  String _selectedGender = 'm'; // 預設為 male 的代碼
  bool isLoading = false;

  final String baseUrl = 'https://wearther-1073915238949.asia-east1.run.app/api/users';

  final Map<String, String> genderOptions = {
    'm': 'Male',
    'f': 'Female',
    'n': 'Prefer not to say',
  };

  void _handleNext() async {
    final username = _usernameController.text.trim();
    final birthday = _birthdayController.text.trim();
    final gender = _selectedGender;

    if (username.isEmpty || birthday.isEmpty) {
      _showSnackBar('Please complete all fields');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'email': widget.email,
          'password': widget.password,
          'gender': gender,
          'birthday': birthday,
        }),
      );

      if (response.statusCode == 201) {
        final loginRes = await http.post(
          Uri.parse('$baseUrl/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': widget.email,
            'password': widget.password,
          }),
        );

        final contentType = loginRes.headers['content-type'] ?? '';
        if (loginRes.statusCode == 200 && contentType.contains('application/json')) {
          final userData = jsonDecode(loginRes.body);
          final userId = userData['users_id'];

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => StyleSelectionScreen(usersId: userId)),
          );
        } else if (loginRes.statusCode == 401) {
          _showSnackBar('Login failed: Wrong email or password');
        } else {
          _showSnackBar('Login failed: ${loginRes.statusCode}');
        }
      } else {
        final msg = jsonDecode(response.body)['message'];
        _showSnackBar('Register failed: $msg');
      }
    } catch (e) {
      _showSnackBar('Unexpected error: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _handleBack() {
    Navigator.pop(context);
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE7EFF0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 50),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Basic Information', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 40),
              const Text('Username'),
              TextField(controller: _usernameController),
              const SizedBox(height: 20),
              const Text('Birthday'),
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime(2000),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    _birthdayController.text =
                        "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                  }
                },
                child: AbsorbPointer(
                  child: TextField(
                    controller: _birthdayController,
                    decoration: const InputDecoration(hintText: 'Select your birthday'),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Gender'),
              DropdownButton<String>(
                isExpanded: true,
                value: _selectedGender,
                items: genderOptions.entries
                    .map((entry) => DropdownMenuItem(value: entry.key, child: Text(entry.value)))
                    .toList(),
                onChanged: (value) => setState(() => _selectedGender = value!),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(onPressed: _handleBack, child: const Text('back')),
                  ElevatedButton(
                    onPressed: isLoading ? null : _handleNext,
                    child: isLoading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Next'),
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
