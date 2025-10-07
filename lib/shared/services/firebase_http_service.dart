import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';

class FirebaseRealtimeService {
  static const String databaseUrl = 'https://mealkits-4a262-default-rtdb.firebaseio.com';
  
  // Create or update user in Firebase Realtime Database
  static Future<bool> createUser(User user) async {
    try {
      final url = '$databaseUrl/users/${user.id}.json';
      final response = await http.put(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(user.toMap()),
      );
      
      if (response.statusCode == 200) {
        print('User created in Firebase: ${user.email}');
        return true;
      } else {
        print('Failed to create user: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error creating user: $e');
      return false;
    }
  }

  // Get user by ID from Firebase Realtime Database
  static Future<User?> getUser(String userId) async {
    try {
      final url = '$databaseUrl/users/$userId.json';
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null) {
          return User.fromMap(Map<String, dynamic>.from(data));
        }
      }
      return null;
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }

  // Update user in Firebase Realtime Database
  static Future<bool> updateUser(String userId, Map<String, dynamic> updates) async {
    try {
      final url = '$databaseUrl/users/$userId.json';
      final response = await http.patch(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(updates),
      );
      
      if (response.statusCode == 200) {
        print('User updated in Firebase');
        return true;
      } else {
        print('Failed to update user: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error updating user: $e');
      return false;
    }
  }

  // Delete user from Firebase Realtime Database
  static Future<bool> deleteUser(String userId) async {
    try {
      final url = '$databaseUrl/users/$userId.json';
      final response = await http.delete(Uri.parse(url));
      
      if (response.statusCode == 200) {
        print('User deleted from Firebase');
        return true;
      } else {
        print('Failed to delete user: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error deleting user: $e');
      return false;
    }
  }

  // Get all users from Firebase Realtime Database
  static Future<List<User>> getAllUsers() async {
    try {
      final url = '$databaseUrl/users.json';
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null) {
          final users = <User>[];
          final usersMap = Map<String, dynamic>.from(data);
          
          for (final entry in usersMap.entries) {
            final userData = Map<String, dynamic>.from(entry.value);
            users.add(User.fromMap(userData));
          }
          
          return users;
        }
      }
      return [];
    } catch (e) {
      print('Error getting all users: $e');
      return [];
    }
  }

  // Get user by email
  static Future<User?> getUserByEmail(String email) async {
    try {
      print('🔍 Looking for user with email: $email');
      final url = '$databaseUrl/users.json';
      final response = await http.get(Uri.parse(url));
      
      print('📡 Firebase response status: ${response.statusCode}');
      print('📄 Firebase response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null) {
          final usersMap = Map<String, dynamic>.from(data);
          print('Found ${usersMap.length} users in database');
          
          // Search through all users to find matching email
          for (final entry in usersMap.entries) {
            final userData = Map<String, dynamic>.from(entry.value);
            print('🔍 Checking user: ${userData['email']} vs $email');
            if (userData['email'] == email) {
              print('Found matching user by email: $email');
              print('👤 User data: $userData');
              final user = User.fromMap(userData);
              print('User object created: ${user.name}, ${user.email}');
              return user;
            }
          }
        }
      }
      print('User not found with email: $email');
      return null;
    } catch (e) {
      print('Error getting user by email: $e');
      return null;
    }
  }

  // Test database connection
  static Future<bool> testConnection() async {
    try {
      final url = '$databaseUrl/.json';
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        print('Firebase Realtime Database connection successful!');
        return true;
      } else {
        print('Firebase connection failed: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Firebase connection error: $e');
      return false;
    }
  }
}