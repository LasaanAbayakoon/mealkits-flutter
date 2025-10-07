import 'package:flutter/material.dart';
import '../services/firebase_http_service.dart';
import '../services/firebase_user_http_service.dart';


class FirebaseTestWidget extends StatefulWidget {
  const FirebaseTestWidget({super.key});

  @override
  State<FirebaseTestWidget> createState() => _FirebaseTestWidgetState();
}

class _FirebaseTestWidgetState extends State<FirebaseTestWidget> {
  bool _isConnected = false;
  bool _isTesting = false;
  String _testResult = '';
  final FirebaseUserHttpService _userService = FirebaseUserHttpService();

  @override
  void initState() {
    super.initState();
    _testConnection();
  }

  Future<void> _testConnection() async {
    if (mounted) {
      setState(() {
        _isTesting = true;
        _testResult = 'Testing connection...';
      });
    }

    try {
      final connected = await FirebaseRealtimeService.testConnection();
      
      if (mounted) {
        setState(() {
          _isConnected = connected;
          _isTesting = false;
          _testResult = connected 
            ? '✅ Connected to mealkits-4a262 Firebase Realtime Database!'
            : '❌ Failed to connect to Firebase';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isConnected = false;
          _isTesting = false;
          _testResult = '❌ Connection error: $e';
        });
      }
    }
  }

  Future<void> _testUserOperations() async {
    if (mounted) {
      setState(() {
        _isTesting = true;
        _testResult = 'Testing user operations...';
      });
    }

    try {
      // Test user creation
      final testEmail = 'test_${DateTime.now().millisecondsSinceEpoch}@example.com';
      final user = await _userService.register(
        testEmail,
        'testpassword123',
        'Test User',
      );

      if (user != null) {
        // Test user retrieval
        final retrievedUser = await _userService.getUserById(user.id);
        
        if (retrievedUser != null) {
          // Test user login
          await _userService.logout();
          final loginUser = await _userService.login(testEmail, 'testpassword123');
          
          if (loginUser != null) {
            if (mounted) {
              setState(() {
                _isTesting = false;
                _testResult = '✅ Firebase user operations working!\n'
                    'Created user: ${user.name}\n'
                    'Email: ${user.email}\n'
                    'Admin: ${user.isAdmin}\n'
                    'Login successful!';
              });
            }
          } else {
            throw Exception('Login failed');
          }
        } else {
          throw Exception('User retrieval failed');
        }
      } else {
        throw Exception('User creation failed');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isTesting = false;
          _testResult = '❌ User operations error: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _isConnected ? Icons.check_circle : Icons.warning,
                  color: _isConnected ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 8),
                Text(
                  _isConnected 
                    ? '🔥 Firebase Connected!' 
                    : '🔄 Firebase Connection Test',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Database: https://mealkits-4a262-default-rtdb.firebaseio.com/',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(height: 12),
            if (_isTesting)
              const CircularProgressIndicator()
            else
              Text(_testResult),
            const SizedBox(height: 16),
            Row(
              children: [
                ElevatedButton(
                  onPressed: _isTesting ? null : _testConnection,
                  child: const Text('Test Connection'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isTesting ? null : _testUserOperations,
                  child: const Text('Test User Operations'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}