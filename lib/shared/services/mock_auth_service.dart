import '../models/user.dart' as UserModel;

class MockAuthService {
  static UserModel.User? _currentUser;
  static final Map<String, Map<String, String>> _users = {};

  // Check if user is logged in
  bool get isLoggedIn => _currentUser != null;

  // Get current user ID
  String? get currentUserId => _currentUser?.id;

  // Get current user
  UserModel.User? get currentUser => _currentUser;

  // Register with email and password
  Future<UserModel.User?> register(String email, String password, String name) async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Check if user already exists
      if (_users.containsKey(email)) {
        throw Exception('User already exists');
      }

      // Create new user
      final userId = DateTime.now().millisecondsSinceEpoch.toString();
      _users[email] = {
        'id': userId,
        'name': name,
        'email': email,
        'password': password,
      };

      final user = UserModel.User(
        id: userId,
        isAdmin: false, // Default to non-admin
        name: name,
        email: email,
        password: password,
      );

      print('Mock registration successful for $email');
      return user;
    } catch (e) {
      print('Mock registration error: $e');
      throw e;
    }
  }

  // Login with email and password
  Future<UserModel.User?> login(String email, String password) async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Check if user exists and password matches
      if (!_users.containsKey(email)) {
        throw Exception('User not found');
      }

      final userData = _users[email]!;
      if (userData['password'] != password) {
        throw Exception('Wrong password');
      }

      _currentUser = UserModel.User(
        id: userData['id']!,
        isAdmin: false, // Default to non-admin
        name: userData['name']!,
        email: userData['email']!,
        password: userData['password']!,
      );

      print('Mock login successful for $email');
      return _currentUser;
    } catch (e) {
      print('Mock login error: $e');
      throw e;
    }
  }

  // Logout
  Future<void> logout() async {
    _currentUser = null;
    print('Mock logout successful');
  }

  // Get user by ID
  Future<UserModel.User?> getUserById(String userId) async {
    try {
      for (var userData in _users.values) {
        if (userData['id'] == userId) {
          return UserModel.User(
            id: userData['id']!,
            isAdmin: false, // Default to non-admin
            name: userData['name']!,
            email: userData['email']!,
            password: userData['password']!,
          );
        }
      }
      return null;
    } catch (e) {
      print('Error getting user by ID: $e');
      return null;
    }
  }

  // Update user profile
  Future<bool> updateUserProfile(String userId, String name, String email) async {
    try {
      // Find and update user
      for (var entry in _users.entries) {
        if (entry.value['id'] == userId) {
          _users[entry.key] = {
            ...entry.value,
            'name': name,
            'email': email,
          };
          
          // Update current user if it's the same
          if (_currentUser?.id == userId) {
            _currentUser = _currentUser!.copyWith(name: name, email: email);
          }
          
          return true;
        }
      }
      return false;
    } catch (e) {
      print('Error updating user profile: $e');
      return false;
    }
  }

  // Reset password (mock implementation)
  Future<bool> resetPassword(String email) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      print('Password reset email sent to $email (mock)');
      return true;
    } catch (e) {
      print('Password reset error: $e');
      return false;
    }
  }

  // Check if email exists
  Future<bool> emailExists(String email) async {
    try {
      await Future.delayed(const Duration(milliseconds: 200));
      return _users.containsKey(email);
    } catch (e) {
      print('Error checking email existence: $e');
      return false;
    }
  }
}