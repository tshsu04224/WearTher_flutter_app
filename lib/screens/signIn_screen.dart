import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:weather_outfit_app/main.dart';
import 'basic_info_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _accountController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool isLogin = true;
  bool isLoading = false;

  final String baseUrl = 'https://wearther-1073915238949.asia-east1.run.app/api/users';

  void _handleNext() async {
    final account = _accountController.text.trim();
    final password = _passwordController.text.trim();

    if (account.isEmpty || password.isEmpty) {
      _showSnackBar('Please enter account and password');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      if (isLogin) {
        final response = await http.post(
          Uri.parse('$baseUrl/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': account,
            'password': password,
          }),
        );

        final contentType = response.headers['content-type'] ?? '';
        if (response.statusCode == 200 && contentType.contains('application/json')) {
          final data = jsonDecode(response.body);
          final userId = data['users_id'];
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => MainScreen(userId: userId),
            ),
          );
        } else if (response.statusCode == 401) {
          _showSnackBar('Login failed: Wrong email or password');
        } else {
          _showSnackBar('Login failed: ${response.statusCode}');
        }
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BasicInfoScreen(
              email: account,
              password: password,
            ),
          ),
        );
      }
    } catch (e) {
      _showSnackBar('Connection error: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _toggleMode() {
    setState(() {
      isLogin = !isLogin;
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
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
              Text(
                isLogin ? 'Sign In' : 'Sign Up',
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),
              const Text('Account'),
              TextField(controller: _accountController),
              const SizedBox(height: 20),
              const Text('Password'),
              TextField(
                controller: _passwordController,
                obscureText: true,
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Center(
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _handleNext,
                      child: isLoading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Next'),
                    ),
                  ),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: _toggleMode,
                    style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 20)),
                    child: Text(
                      isLogin ? 'Create account' : 'Have account?',
                      style: const TextStyle(fontSize: 15),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}