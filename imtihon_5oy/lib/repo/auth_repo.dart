import 'dart:convert';

import 'package:imtihon_5oy/auth/auth_service.dart';
import 'package:imtihon_5oy/auth/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepository {
  final AuthService authService;

  AuthRepository({required this.authService});

  Future<User> register(String email, String password) async {
    try {
      final response =
          await authService.authenticate(email, password, 'signUp');
      final user = User(
        email: email,
        id: response['localId'],
        expiryDate: DateTime.now()
            .add(Duration(seconds: int.parse(response['expiresIn']))),
        token: response['idToken'],
        imageurl: '',
        fullName: '',
        biography: '',
      );
      await _saveUserToLocalStorage(user);
      return user;
    } catch (e) {
      // Handle error, rethrow if necessary
      throw Exception('Registration failed: $e');
    }
  }

  Future<User> login(String email, String password) async {
    try {
      final response =
          await authService.authenticate(email, password, 'signInWithPassword');
      final user = User(
        email: email,
        id: response['localId'],
        expiryDate: DateTime.now()
            .add(Duration(seconds: int.parse(response['expiresIn']))),
        token: response['idToken'],
        imageurl: '',
        fullName: '',
        biography: '',
      );
      await _saveUserToLocalStorage(user);
      return user;
    } catch (e) {
      // Handle error, rethrow if necessary
      throw Exception('Login failed: $e');
    }
  }

  Future<void> logout() async {
    try {
      SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      await sharedPreferences.remove('userData');
    } catch (e) {
      // Handle error, rethrow if necessary
      throw Exception('Logout failed: $e');
    }
  }

  Future<bool> isLoggedIn() async {
    try {
      SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      String? userData = sharedPreferences.getString('userData');
      if (userData == null) return false;

      final user = User.fromMap(jsonDecode(userData));
      return DateTime.now().isBefore(user.expiryDate);
    } catch (e) {
      // Handle error, return false if any issue occurs
      return false;
    }
  }

  Future<void> changePassword(String email) async {
    try {
      await authService.sendPasswordResetEmail(email);
    } catch (e) {
      // Handle error, rethrow if necessary
      throw Exception('Password reset failed: $e');
    }
  }

  Future<void> _saveUserToLocalStorage(User user) async {
    try {
      SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      await sharedPreferences.setString('userData', jsonEncode(user.toMap()));
    } catch (e) {
      // Handle error, rethrow if necessary
      throw Exception('Failed to save user data to local storage: $e');
    }
  }
}
