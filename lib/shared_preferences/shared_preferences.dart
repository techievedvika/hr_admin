import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class UserSession {
  static const String _isLoggedInKey = "isLoggedIn";
  static const String _userDataKey = "userData";
  static const String _selectedTourIdKey = "selectedTourId";

  /// Save login state (true = logged in, false = logged out)
  static Future<void> setUserLoggedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, value);
  }

  /// Save full user data as JSON string
  static Future<void> setUserData(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    String jsonString = jsonEncode(data);
    await prefs.setString(_userDataKey, jsonString);
  }

  /// Get user data
  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    String? jsonString = prefs.getString(_userDataKey);
    if (jsonString == null) return null;
    return jsonDecode(jsonString);
  }

  /// Get login state
  static Future<bool> isUserLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  /// Logout user
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, false);
    await prefs.remove(_userDataKey);
    await prefs.remove(_selectedTourIdKey);
  }


}
