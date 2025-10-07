import '../models/user.dart';
import 'database_helper.dart';

class UserService {
  final DatabaseHelper _db = DatabaseHelper();

  // Create user (Register)
  Future<String> createUser(User user) async {
    try {
      final id = await _db.insert('users', user.toMap());
      return id.toString();
    } catch (e) {
      print('Error creating user: $e');
      return '';
    }
  }

  // Get user by email and password (Login)
  Future<User?> loginUser(String email, String password) async {
    try {
      final List<Map<String, dynamic>> maps = await _db.query(
        'users',
        where: 'email = ? AND password = ?',
        whereArgs: [email, password],
        limit: 1,
      );

      if (maps.isNotEmpty) {
        return User.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('Error during login: $e');
      return null;
    }
  }

  // Get user by ID
  Future<User?> getUserById(String id) async {
    try {
      final List<Map<String, dynamic>> maps = await _db.query(
        'users',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (maps.isNotEmpty) {
        return User.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('Error getting user by ID: $e');
      return null;
    }
  }

  // Get user by email
  Future<User?> getUserByEmail(String email) async {
    try {
      final List<Map<String, dynamic>> maps = await _db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
        limit: 1,
      );

      if (maps.isNotEmpty) {
        return User.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('Error getting user by email: $e');
      return null;
    }
  }

  // Update user
  Future<bool> updateUser(User user) async {
    try {
      final int count = await _db.update(
        'users',
        user.copyWith(updatedAt: DateTime.now().toIso8601String()).toMap(),
        where: 'id = ?',
        whereArgs: [user.id],
      );
      return count > 0;
    } catch (e) {
      print('Error updating user: $e');
      return false;
    }
  }

  // Delete user
  Future<bool> deleteUser(String id) async {
    try {
      final int count = await _db.delete(
        'users',
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } catch (e) {
      print('Error deleting user: $e');
      return false;
    }
  }

  // Get all users (Admin function)
  Future<List<User>> getAllUsers() async {
    try {
      final List<Map<String, dynamic>> maps = await _db.query('users');
      return List.generate(maps.length, (i) => User.fromMap(maps[i]));
    } catch (e) {
      print('Error getting all users: $e');
      return [];
    }
  }

  // Check if email exists
  Future<bool> emailExists(String email) async {
    try {
      final List<Map<String, dynamic>> maps = await _db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
        limit: 1,
      );
      return maps.isNotEmpty;
    } catch (e) {
      print('Error checking email existence: $e');
      return false;
    }
  }
}