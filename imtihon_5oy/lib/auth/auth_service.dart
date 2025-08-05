import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  final String _apiKey = 'AIzaSyDDGJsVvy7szTGa8U1EhxZwY58zX9Y9wh4';
  final String _databaseUrl =
      'https://exam5-d6037-default-rtdb.firebaseio.com/';

  Future<Map<String, dynamic>> authenticate(
      String email, String password, String action,
      {String? name}) async {
    Uri url = Uri.parse(
        'https://identitytoolkit.googleapis.com/v1/accounts:$action?key=$_apiKey');
    try {
      final response = await http.post(
        url,
        body: jsonEncode({
          'email': email,
          'password': password,
          'returnSecureToken': true,
        }),
        headers: {'Content-Type': 'application/json'},
      );
      final data = jsonDecode(response.body);
      if (response.statusCode != 200) {
        throw (data['error']['message']);
      }

      // Save user to Realtime Database if action is signup
      if (action == 'signUp' && name != null) {
        await saveUserToDatabase(data['localId'], name, email);
      }

      return data;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> saveUserToDatabase(
      String userId, String name, String email) async {
    Uri url = Uri.parse(
        '$_databaseUrl/users/$userId.json'); // The path in the database
    try {
      final response = await http.put(
        url,
        body: jsonEncode({
          'name': name,
          'email': email,
        }),
        headers: {'Content-Type': 'application/json'},
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to save user data');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    Uri url = Uri.parse(
        'https://identitytoolkit.googleapis.com/v1/accounts:sendOobCode?key=$_apiKey');
    try {
      final response = await http.post(
        url,
        body: jsonEncode({
          'requestType': 'PASSWORD_RESET',
          'email': email,
        }),
        headers: {'Content-Type': 'application/json'},
      );
      print(response.body);
      final data = jsonDecode(response.body);
      if (response.statusCode != 200) {
        throw (data['error']['message']);
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Save additional profile information like name, biography, and imageUrl
  Future<void> saveUserProfileToDatabase(
      String userId, String name, String biography, String imageUrl) async {
    Uri url = Uri.parse('$_databaseUrl/users/$userId/profile.json');
    try {
      final response = await http.put(
        url,
        body: jsonEncode({
          'name': name,
          'biography': biography,
          'imageUrl': imageUrl,
        }),
        headers: {'Content-Type': 'application/json'},
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to save profile data');
      }
    } catch (e) {
      throw Exception('Error saving profile to database: $e');
    }
  }

  /// Fetch user profile data from the Realtime Database
  Future<Map<String, dynamic>?> fetchUserProfileFromDatabase(
      String userId) async {
    Uri url = Uri.parse('$_databaseUrl/users/$userId/profile.json');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load profile data');
      }
    } catch (e) {
      throw Exception('Error fetching profile from database: $e');
    }
  }
}
