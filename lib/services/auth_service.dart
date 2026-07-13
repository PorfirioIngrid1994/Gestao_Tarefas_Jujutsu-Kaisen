import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'firestore_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();
  
  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;

  Future<void> signInAnonymously() async {
    if (_auth.currentUser == null) {
      await _auth.signInAnonymously();
    }
  }

  Future<bool> loginWithPin(AppUser user, String pin) async {
    if (user.pin == pin) {
      _currentUser = user;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('logged_user_id', user.id);
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('logged_user_id');
  }

  Future<AppUser?> tryAutoLogin() async {
    await signInAnonymously();
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('logged_user_id');
    
    if (userId != null) {
      final users = await _firestoreService.getUsers();
      try {
        _currentUser = users.firstWhere((u) => u.id == userId);
        return _currentUser;
      } catch (e) {
        return null; // User not found
      }
    }
    return null;
  }
}
