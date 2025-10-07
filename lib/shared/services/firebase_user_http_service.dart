import '../models/user.dart';
import 'firebase_http_service.dart';

class FirebaseUserHttpService {
  static User? _currentUser;
  
  // Check if user is logged in
  bool get isLoggedIn => _currentUser != null;
  
  // Get current user ID
  String? get currentUserId => _currentUser?.id;
  
  // Get current user
  User? get currentUser => _currentUser;

  // Register user (creates user in Firebase Realtime Database)
  Future<User?> register(String email, String password, String name, {bool isAdmin = false}) async {
    try {
      // Check if user already exists
      final existingUser = await FirebaseRealtimeService.getUserByEmail(email);
      if (existingUser != null) {
        throw Exception('User with this email already exists');
      }
      
      // Create new user
      final userId = DateTime.now().millisecondsSinceEpoch.toString();
      final user = User(
        id: userId,
        isAdmin: isAdmin,
        name: name,
        email: email,
        password: password, // In production, hash this password
      );
      
      // Save to Firebase Realtime Database
      final success = await FirebaseRealtimeService.createUser(user);
      if (success) {
        _currentUser = user;
        print('User registered successfully: $email');
        return user;
      } else {
        throw Exception('Failed to create user in database');
      }
      
    } catch (e) {
      print('Registration error: $e');
      throw e;
    }
  }

  // Login user (authenticate with Firebase Realtime Database)
  Future<User?> login(String email, String password) async {
    try {
      print('🔍 Attempting login for email: $email');
      
      // Get user by email from Firebase
      final user = await FirebaseRealtimeService.getUserByEmail(email);
      
      if (user == null) {
        print('User not found in Firebase for email: $email');
        throw Exception('User not found');
      }
      
      print('User found in Firebase: ${user.name}, Email: ${user.email}');
      print('🔐 Checking password...');
      
      // Check password (in production, use proper password hashing)
      if (user.password != password) {
        print('Password mismatch for user: ${user.email}');
        throw Exception('Invalid password');
      }
      
      _currentUser = user;
      print('User logged in successfully: $email');
      print('👤 Current user set: ${_currentUser?.name}');
      return user;
      
    } catch (e) {
      print('Login error: $e');
      throw e;
    }
  }

  // Logout user
  Future<void> logout() async {
    _currentUser = null;
    print('User logged out successfully');
  }

  // Get user by ID
  Future<User?> getUserById(String userId) async {
    try {
      return await FirebaseRealtimeService.getUser(userId);
    } catch (e) {
      print('Error getting user by ID: $e');
      return null;
    }
  }

  // Update user profile
  Future<bool> updateUserProfile(String userId, {
    String? name,
    String? email,
  }) async {
    try {
      final updates = <String, dynamic>{};
      
      if (name != null) updates['name'] = name;
      if (email != null) updates['email'] = email;
      
      if (updates.isNotEmpty) {
        final success = await FirebaseRealtimeService.updateUser(userId, updates);
        
        // Update current user if it's the same user
        if (success && _currentUser?.id == userId) {
          _currentUser = _currentUser!.copyWith(
            name: name ?? _currentUser!.name,
            email: email ?? _currentUser!.email,
          );
        }
        
        return success;
      }
      
      return false;
    } catch (e) {
      print('Error updating user profile: $e');
      return false;
    }
  }

  // Check if email exists
  Future<bool> emailExists(String email) async {
    try {
      final user = await FirebaseRealtimeService.getUserByEmail(email);
      return user != null;
    } catch (e) {
      print('Error checking email existence: $e');
      return false;
    }
  }

  // Reset password (mock implementation for Firebase HTTP)
  Future<bool> resetPassword(String email) async {
    try {
      // In a real implementation, you'd integrate with Firebase Auth REST API
      // For now, this is a mock implementation
      print('Password reset requested for: $email');
      print('📧 Password reset email would be sent (mock implementation)');
      return true;
    } catch (e) {
      print('Error resetting password: $e');
      return false;
    }
  }

  // Test Firebase connection
  Future<bool> testFirebaseConnection() async {
    try {
      return await FirebaseRealtimeService.testConnection();
    } catch (e) {
      print('Firebase connection test failed: $e');
      return false;
    }
  }

  // Get all users (admin function)
  Future<List<User>> getAllUsers() async {
    try {
      return await FirebaseRealtimeService.getAllUsers();
    } catch (e) {
      print('Error getting all users: $e');
      return [];
    }
  }
}