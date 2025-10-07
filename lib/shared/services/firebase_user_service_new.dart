import 'package:firebase_auth/firebase_auth.dart' as FirebaseAuth;
import 'package:firebase_database/firebase_database.dart';
import '../models/user.dart' as UserModel;

class FirebaseUserService {
  final FirebaseAuth.FirebaseAuth _auth = FirebaseAuth.FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  // Get current user
  FirebaseAuth.User? get currentFirebaseUser => _auth.currentUser;
  
  // Check if user is logged in
  bool get isLoggedIn => _auth.currentUser != null;
  
  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Register user with email and password
  Future<UserModel.User?> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    bool isAdmin = false,
  }) async {
    try {
      // Create Firebase Auth user
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      final firebaseUser = credential.user;
      if (firebaseUser == null) return null;
      
      // Create user document in Realtime Database
      final user = UserModel.User(
        id: firebaseUser.uid,
        isAdmin: isAdmin,
        name: name,
        email: email,
        password: '', // Don't store password in database
      );
      
      // Save to Realtime Database at /users/{uid}
      await _database.child('users').child(firebaseUser.uid).set(user.toMap());
      
      print('User registered successfully: $email');
      return user;
      
    } catch (e) {
      print('Registration error: $e');
      throw e;
    }
  }

  // Sign in with email and password
  Future<UserModel.User?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      // Sign in with Firebase Auth
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      final firebaseUser = credential.user;
      if (firebaseUser == null) return null;
      
      // Get user data from Realtime Database
      final snapshot = await _database.child('users').child(firebaseUser.uid).get();
      
      if (snapshot.exists) {
        final userData = Map<String, dynamic>.from(snapshot.value as Map);
        final user = UserModel.User.fromMap(userData);
        print('User signed in successfully: $email');
        return user;
      } else {
        // Create user document if it doesn't exist (for existing Firebase Auth users)
        final user = UserModel.User(
          id: firebaseUser.uid,
          isAdmin: false,
          name: firebaseUser.displayName ?? 'User',
          email: firebaseUser.email ?? email,
          password: '',
        );
        
        await _database.child('users').child(firebaseUser.uid).set(user.toMap());
        print('User document created for existing Firebase user: $email');
        return user;
      }
      
    } catch (e) {
      print('Sign in error: $e');
      throw e;
    }
  }

  // Get user by ID from Realtime Database
  Future<UserModel.User?> getUserById(String userId) async {
    try {
      final snapshot = await _database.child('users').child(userId).get();
      
      if (snapshot.exists) {
        final userData = Map<String, dynamic>.from(snapshot.value as Map);
        return UserModel.User.fromMap(userData);
      }
      
      return null;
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
      
      if (name != null) {
        updates['name'] = name;
        // Also update Firebase Auth display name
        await _auth.currentUser?.updateDisplayName(name);
      }
      
      if (email != null) {
        updates['email'] = email;
        // Also update Firebase Auth email
        await _auth.currentUser?.updateEmail(email);
      }
      
      if (updates.isNotEmpty) {
        await _database.child('users').child(userId).update(updates);
        print('User profile updated successfully');
        return true;
      }
      
      return false;
    } catch (e) {
      print('Error updating user profile: $e');
      return false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      print('User signed out successfully');
    } catch (e) {
      print('Sign out error: $e');
      throw e;
    }
  }

  // Check if email exists
  Future<bool> emailExists(String email) async {
    try {
      final methods = await _auth.fetchSignInMethodsForEmail(email);
      return methods.isNotEmpty;
    } catch (e) {
      print('Error checking email existence: $e');
      return false;
    }
  }

  // Reset password
  Future<bool> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      print('Password reset email sent to: $email');
      return true;
    } catch (e) {
      print('Error sending password reset email: $e');
      return false;
    }
  }

  // Get current user data from Realtime Database
  Future<UserModel.User?> getCurrentUser() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;
    
    return await getUserById(firebaseUser.uid);
  }

  // Listen to authentication state changes
  Stream<FirebaseAuth.User?> get authStateChanges => _auth.authStateChanges();
  
  // Listen to user data changes in Realtime Database
  Stream<UserModel.User?> listenToUserData(String userId) {
    return _database.child('users').child(userId).onValue.map((event) {
      if (event.snapshot.exists) {
        final userData = Map<String, dynamic>.from(event.snapshot.value as Map);
        return UserModel.User.fromMap(userData);
      }
      return null;
    });
  }
}