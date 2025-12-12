import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// -------------------------
  /// SIGN UP FUNCTION
  /// -------------------------
  Future<User?> signUpWithEmail(
    String name,
    String email,
    String password,
  ) async {
    try {
      print('FirebaseService: Starting sign-up for $email');
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;
      print('FirebaseService: Sign-up successful, user: ${user?.uid}');

      await user?.updateDisplayName(name);
      print('FirebaseService: Display name updated to $name');

      if (user != null) {
        await _storeUserData(user.uid, name, email);
      }

      return user;
    } catch (e) {
      print('FirebaseService: Sign-up error: $e');
      if (e is FirebaseAuthException) {
        throw FirebaseAuthException(code: e.code, message: e.message);
      }
      throw Exception('Sign-up failed: $e');
    }
  }

  /// Helper function to store user data in Firestore (non-blocking)
  Future<void> _storeUserData(String uid, String name, String email) async {
    try {
      print('FirebaseService: Storing user data for UID: $uid');
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'name': name,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('FirebaseService: User data stored successfully');

      // Cache user data in shared_preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', name);
      await prefs.setString('user_email', email);
      await prefs.setString('user_phone', 'N/A');
      await prefs.setString('user_uid', uid);
      print('FirebaseService: Cached user data in shared_preferences');
    } catch (e) {
      print('FirebaseService: Error storing user data: $e');
    }
  }

  /// -------------------------
  /// LOGIN FUNCTION
  /// -------------------------
  Future<User?> loginWithEmail(String email, String password) async {
    try {
      print('FirebaseService: Starting login for $email');
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      print('FirebaseService: Login successful, user: ${result.user?.uid}');
      return result.user;
    } catch (e) {
      print('FirebaseService: Login error: $e');
      rethrow;
    }
  }

  /// -------------------------
  /// GET CURRENT USER
  /// -------------------------
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// -------------------------
  /// LOGOUT FUNCTION
  /// -------------------------
  Future<void> logoutUser() async {
    try {
      print('FirebaseService: Logging out user');
      await _auth.signOut();
      // Clear cached user and cart data
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_name');
      await prefs.remove('user_email');
      await prefs.remove('user_phone');
      await prefs.remove('user_uid');
      await prefs.remove('cart_empty');
      print('FirebaseService: Cleared cached data');
      print('FirebaseService: Logout successful');
    } catch (e) {
      print('FirebaseService: Logout error: $e');
      rethrow;
    }
  }

  /// -------------------------
  /// FETCH USER DATA FROM FIRESTORE
  /// -------------------------
  Future<DocumentSnapshot<Map<String, dynamic>>> getUserData(String uid) async {
    try {
      print('FirebaseService: Fetching user data for UID: $uid');
      final doc = await _firestore.collection('users').doc(uid).get();
      print('FirebaseService: User data fetched successfully');
      return doc;
    } catch (e) {
      print('FirebaseService: Error fetching user data: $e');
      if (e is FirebaseException && e.code == 'permission-denied') {
        throw Exception('Permission denied: Unable to access user data.');
      }
      throw Exception('Failed to fetch user data: $e');
    }
  }

  /// -------------------------
  /// ADD TO CART FUNCTION
  /// -------------------------
  Future<void> addToCart(Map<String, dynamic> item) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        print('FirebaseService: No user logged in');
        throw Exception('User not logged in');
      }

      print(
        'FirebaseService: Adding item to cart for user: ${user.uid}, item: ${item['name']}',
      );

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('cart')
          .add({
            'name': item['name'],
            'price': item['price'],
            'image': item['image'],
            'quantity': item['quantity'],
            'addedAt': FieldValue.serverTimestamp(),
          });

      // Update cart_empty cache to false
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('cart_empty', false);
      print('FirebaseService: Updated cart_empty cache to false');

      print(
        'FirebaseService: Item added to cart successfully: ${item['name']}',
      );
    } catch (e) {
      print('FirebaseService: Add to cart error: $e, item: ${item['name']}');
      if (e is FirebaseException && e.code == 'permission-denied') {
        throw Exception('Permission denied: Unable to add item to cart.');
      }
      throw Exception('Failed to add item to cart: $e');
    }
  }
}
