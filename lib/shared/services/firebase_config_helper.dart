import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// Helper service to guide Firebase configuration setup
/// Note: This works without Firebase packages for setup guidance
class FirebaseConfigHelper {
  
  /// Instructions for getting Firebase configuration values
  static void showConfigInstructions(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('🔥 Firebase Setup for mealkits-4a262'),
          content: const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '✅ Your Firebase Realtime Database structure is ready!',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                ),
                SizedBox(height: 16),
                Text(
                  '📋 To connect to your Firebase project:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text('1. Go to Firebase Console (Project Settings):'),
                SelectableText('https://console.firebase.google.com/u/0/project/mealkits-4a262/settings/general/'),
                SizedBox(height: 12),
                Text('2. Add Web App:'),
                Text('   • Click "Add app" → Web'),
                Text('   • Nickname: "MealKits Web"'),
                Text('   • Copy the config values (apiKey, appId, messagingSenderId)'),
                SizedBox(height: 12),
                Text('3. Update lib/firebase_options.dart:'),
                Text('   • Replace demo apiKey with your real apiKey'),
                Text('   • Replace demo appId with your real appId'),
                Text('   • Replace demo messagingSenderId with your real value'),
                SizedBox(height: 12),
                Text('4. Uncomment Firebase packages in pubspec.yaml'),
                SizedBox(height: 12),
                Text('5. Run: flutter pub get'),
                SizedBox(height: 16),
                Text(
                  '📊 Your Database URL (already configured):',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SelectableText('https://mealkits-4a262-default-rtdb.firebaseio.com/'),
                SizedBox(height: 12),
                Text(
                  '📖 See FIREBASE_SETUP.md for detailed instructions',
                  style: TextStyle(fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Got it!'),
            ),
          ],
        );
      },
    );
  }

  /// Check if Firebase configuration appears to be using demo values
  static bool hasValidConfiguration() {
    // This is a simple check - in production you'd validate actual config
    return false; // Currently using demo values
  }

  /// Get the expected Firebase database structure
  static Map<String, dynamic> getExpectedDatabaseStructure() {
    return {
      'users': {
        'user_id_1': {
          'id': 'user_id_1',
          'name': 'John Doe',
          'email': 'john@example.com',
          'phone': '+1234567890',
          'address': '123 Main St, City, State 12345',
          'createdAt': '2024-01-01T00:00:00Z'
        }
      },
      'meals': {
        'meal_id_1': {
          'id': 'meal_id_1',
          'name': 'Garlic Chicken',
          'description': 'Delicious garlic-infused chicken with herbs',
          'price': 15.99,
          'category': 'Main Course',
          'imageUrl': 'images/garlicchiken.jpg',
          'quantityAvailable': 50,
          'isVegetarian': false
        }
      },
      'carts': {
        'cart_id_1': {
          'id': 'cart_id_1',
          'userId': 'user_id_1',
          'mealId': 'meal_id_1',
          'quantity': 2,
          'addedAt': '2024-01-01T00:00:00Z'
        }
      }
    };
  }

  /// Test Firebase connection
  static Future<bool> testFirebaseConnection() async {
    try {
      // Test connection to mealkits-4a262 Realtime Database using HTTP
      final response = await http.get(
        Uri.parse('https://mealkits-4a262-default-rtdb.firebaseio.com/.json'),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Firebase connection test failed: $e');
      return false;
    }
  }
}

/// Widget to display Firebase configuration status
class FirebaseStatusWidget extends StatefulWidget {
  const FirebaseStatusWidget({super.key});

  @override
  State<FirebaseStatusWidget> createState() => _FirebaseStatusWidgetState();
}

class _FirebaseStatusWidgetState extends State<FirebaseStatusWidget> {
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    _checkConnection();
  }

  Future<void> _checkConnection() async {
    final connected = await FirebaseConfigHelper.testFirebaseConnection();
    if (mounted) {
      setState(() {
        _isConnected = connected;
      });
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
                  _isConnected ? 'Firebase Connected' : 'Firebase Configuration Needed',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _isConnected 
                ? 'Your Firebase Realtime Database is connected and ready!'
                : 'Firebase configured for mealkits-4a262. Click below to complete setup.',
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => FirebaseConfigHelper.showConfigInstructions(context),
              child: const Text('Show Setup Instructions'),
            ),
          ],
        ),
      ),
    );
  }
}