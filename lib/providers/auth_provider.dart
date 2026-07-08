import 'dart:convert';
import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../database/hive_boxes.dart';

/// Simple local authentication. Credentials are hashed and stored in Hive.
/// There is no remote user database in this project (none was requested) —
/// this provides fully working signup/login/remember-me/logout flows
/// entirely on-device.
class AuthProvider extends ChangeNotifier {
  final Box _box = Hive.box(HiveBoxes.authBox);

  bool _isLoggedIn = false;
  String? _currentEmail;
  String? _currentName;

  AuthProvider() {
    _restoreSession();
  }

  bool get isLoggedIn => _isLoggedIn;
  String? get currentEmail => _currentEmail;
  String? get currentName => _currentName;

  void _restoreSession() {
    final remembered = _box.get('remember_me', defaultValue: false) as bool;
    if (remembered) {
      _isLoggedIn = true;
      _currentEmail = _box.get('logged_in_email');
      _currentName = _box.get('logged_in_name');
    }
  }

  String _hash(String value) {
    return crypto.sha256.convert(utf8.encode(value)).toString();
  }

  Future<bool> signup(String name, String email, String password) async {
    final key = 'user_${email.toLowerCase()}';
    if (_box.containsKey(key)) {
      return false; // Already exists
    }
    await _box.put(key, {
      'name': name,
      'email': email,
      'password': _hash(password),
    });
    return true;
  }

  Future<bool> login(String email, String password, {bool rememberMe = false}) async {
    final key = 'user_${email.toLowerCase()}';
    final userData = _box.get(key);
    if (userData == null) return false;
    final map = Map<dynamic, dynamic>.from(userData);
    if (map['password'] != _hash(password)) return false;

    _isLoggedIn = true;
    _currentEmail = email;
    _currentName = map['name'];

    await _box.put('remember_me', rememberMe);
    if (rememberMe) {
      await _box.put('logged_in_email', email);
      await _box.put('logged_in_name', map['name']);
    }
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _currentEmail = null;
    _currentName = null;
    await _box.put('remember_me', false);
    notifyListeners();
  }

  Future<bool> userExists(String email) async {
    return _box.containsKey('user_${email.toLowerCase()}');
  }
}
