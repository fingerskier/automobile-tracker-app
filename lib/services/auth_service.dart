import 'package:google_sign_in/google_sign_in.dart';
import '../models/user.dart';
import 'api_service.dart';

class AuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  static GoogleSignInAccount? _currentGoogleUser;
  static AppUser? currentUser;

  static Future<AppUser?> signIn() async {
    try {
      _currentGoogleUser = await _googleSignIn.signIn();
      if (_currentGoogleUser == null) return null;

      final auth = await _currentGoogleUser!.authentication;
      final idToken = auth.idToken;
      if (idToken == null) throw Exception('Failed to get Google ID token');

      // Exchange Google token for our API JWT
      final response = await ApiService.post('/auth/google', {
        'idToken': idToken,
      });

      await ApiService.setToken(response['token']);
      currentUser = AppUser.fromJson(response['user']);
      return currentUser;
    } catch (e) {
      rethrow;
    }
  }

  static Future<AppUser?> silentSignIn() async {
    try {
      _currentGoogleUser = await _googleSignIn.signInSilently();
      if (_currentGoogleUser == null) return null;

      final auth = await _currentGoogleUser!.authentication;
      final idToken = auth.idToken;
      if (idToken == null) return null;

      final response = await ApiService.post('/auth/google', {
        'idToken': idToken,
      });

      await ApiService.setToken(response['token']);
      currentUser = AppUser.fromJson(response['user']);
      return currentUser;
    } catch (_) {
      return null;
    }
  }

  static Future<void> signOut() async {
    await _googleSignIn.signOut();
    await ApiService.clearToken();
    _currentGoogleUser = null;
    currentUser = null;
  }
}
