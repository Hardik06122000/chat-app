import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static final FlutterSecureStorage _storage = FlutterSecureStorage();
  //##################################################################################
  static const String _tokenKey = 'token';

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

  //##################################################################################
  static const String _roleKey = 'roleId';

  /// Save user token securely
  static Future<void> saveRole(String role) async {
    await _storage.write(key: _roleKey, value: role);
    role = role;
    debugPrint("Save Role $role");
  }

  /// Retrieve user token
  static Future<String?> getRole() async {
    role = await _storage.read(key: _roleKey);
    debugPrint("Get Role $role");
    return role;
  }

  /// Delete stored token
  static Future<void> deleteRole() async {
    await _storage.delete(key: _roleKey);
    role = null;
    debugPrint("Delete Role $role");
  }

  //##################################################################################
  static const String _idKey = 'userId';

  /// Save user Id securely
  static Future<void> saveId(String id) async {
    await _storage.write(key: _idKey, value: id);
    userId = id;
    debugPrint("Save Id $userId");
  }

  /// Retrieve user Id
  static Future<String?> getId() async {
    userId = await _storage.read(key: _idKey);
    debugPrint("Get Id $userId");
    return userId;
  }

  /// Delete stored Id
  static Future<void> deleteId() async {
    await _storage.delete(key: _idKey);
    userId = null;
    debugPrint("Delete Id $userId");
  }
}
