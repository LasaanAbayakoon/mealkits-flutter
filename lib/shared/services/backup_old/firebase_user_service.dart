import 'package:firebase_auth/firebase_auth.dart' as FirebaseAuth;
import 'package:firebase_database/firebase_database.dart';
import '../models/user.dart' as UserModel;

class FirebaseUserService {
  final FirebaseAuth.FirebaseAuth _auth = FirebaseAuth.FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  // Create a new user
  static Future<String?> createUser(User user) async {
    try {
      final userData = {
        'id': user.id,
        'name': user.name,
        'email': user.email,
        'email_verified_at': user.emailVerifiedAt,
        'remember_token': user.rememberToken,
      };

      final key = await FirebaseRealtimeService.create(_usersPath, userData);
      return key;
    } catch (e) {
      print('Error creating user: $e');
      return null;
    }
  }

  // Get all users
  static Future<List<User>> getAllUsers() async {
    try {
      final usersData = await FirebaseRealtimeService.readAll(_usersPath);
      return usersData.map((userData) => User.fromMap(userData)).toList();
    } catch (e) {
      print('Error getting all users: $e');
      return [];
    }
  }

  // Get user by Firebase key
  static Future<User?> getUserByKey(String key) async {
    try {
      final userData = await FirebaseRealtimeService.read(_usersPath, key);
      if (userData != null) {
        return User.fromMap(userData);
      }
      return null;
    } catch (e) {
      print('Error getting user by key: $e');
      return null;
    }
  }

  // Get user by email
  static Future<User?> getUserByEmail(String email) async {
    try {
      final users = await FirebaseRealtimeService.query(
        _usersPath,
        orderBy: 'email',
        equalTo: email,
        limitToFirst: 1,
      );
      
      if (users.isNotEmpty) {
        return User.fromMap(users.first);
      }
      return null;
    } catch (e) {
      print('Error getting user by email: $e');
      return null;
    }
  }

  // Get user by ID
  static Future<User?> getUserById(String userId) async {
    try {
      final users = await FirebaseRealtimeService.query(
        _usersPath,
        orderBy: 'id',
        equalTo: userId,
        limitToFirst: 1,
      );
      
      if (users.isNotEmpty) {
        return User.fromMap(users.first);
      }
      return null;
    } catch (e) {
      print('Error getting user by ID: $e');
      return null;
    }
  }

  // Update user
  static Future<bool> updateUser(String key, User user) async {
    try {
      final userData = {
        'name': user.name,
        'email': user.email,
        'email_verified_at': user.emailVerifiedAt,
        'remember_token': user.rememberToken,
      };

      return await FirebaseRealtimeService.update(_usersPath, key, userData);
    } catch (e) {
      print('Error updating user: $e');
      return false;
    }
  }

  // Delete user
  static Future<bool> deleteUser(String key) async {
    try {
      return await FirebaseRealtimeService.delete(_usersPath, key);
    } catch (e) {
      print('Error deleting user: $e');
      return false;
    }
  }

  // Check if email exists
  static Future<bool> emailExists(String email) async {
    try {
      final user = await getUserByEmail(email);
      return user != null;
    } catch (e) {
      print('Error checking if email exists: $e');
      return false;
    }
  }

  // Listen to users in real-time
  static Stream<List<User>> listenToUsers() {
    return FirebaseRealtimeService.listen(_usersPath).map(
      (usersData) => usersData.map((userData) => User.fromMap(userData)).toList(),
    );
  }

  // Search users by name
  static Future<List<User>> searchUsersByName(String name) async {
    try {
      final allUsers = await getAllUsers();
      return allUsers.where((user) => 
        user.name.toLowerCase().contains(name.toLowerCase())
      ).toList();
    } catch (e) {
      print('Error searching users by name: $e');
      return [];
    }
  }
}