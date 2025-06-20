import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static final FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _tokenKey = 'token';
  static const String _roleKey = 'roleId';

  /// Save user token securely
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
    userToken = token;
    debugPrint("Save Token $userToken");
  }

  /// Retrieve user token
  static Future<String?> getToken() async {
    userToken = await _storage.read(key: _tokenKey);
    debugPrint("Get Token $userToken");
    return userToken;
  }

  /// Delete stored token
  static Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
    userToken = null;
    debugPrint("Delete Token $userToken");
  }

  /// Save user token securely
  static Future<void> saveRole(String role) async {
    await _storage.write(key: _roleKey, value: role);
    roleId = role;
    debugPrint("Save Role $roleId");
  }

  /// Retrieve user token
  static Future<String?> getRole() async {
    roleId = await _storage.read(key: _roleKey);
    debugPrint("Get Role $roleId");
    return roleId;
  }

  /// Delete stored token
  static Future<void> deleteRole() async {
    await _storage.delete(key: _roleKey);
    roleId = null;
    debugPrint("Delete Role $roleId");
  }
}
