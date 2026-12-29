import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/db_helper.dart';

class User {
  const User(this.id, this.name, this.email);
  final int id;
  final String name, email;
}

/// PBKDF2-HMAC-SHA256: a salted, deliberately slow password hash.
String _pbkdf2((String, String, int) input) {
  final (password, salt, rounds) = input;
  final hmac = Hmac(sha256, utf8.encode(password));
  var block = hmac.convert([...base64Decode(salt), 0, 0, 0, 1]).bytes;
  final result = List<int>.of(block);
  for (var i = 1; i < rounds; i++) {
    block = hmac.convert(block).bytes;
    for (var j = 0; j < result.length; j++) {
      result[j] ^= block[j];
    }
  }
  return base64Encode(result);
}

class AuthService {
  static const _rounds = 30000;
  static const _key = 'userId';
  static final _db = DbHelper.instance;

  static User _toUser(Map<String, Object?> row) => User(
      row['id'] as int, row['name'] as String, row['email'] as String);

  static Future<void> _saveSession(int id) async =>
      (await SharedPreferences.getInstance()).setInt(_key, id);

  static Future<User?> currentUser() async {
    final id = (await SharedPreferences.getInstance()).getInt(_key);
    if (id == null) return null;
    final row = await _db.findUser('id', id);
    return row == null ? null : _toUser(row);
  }

  static Future<User> register(
      String name, String email, String password) async {
    email = email.trim().toLowerCase();
    if (await _db.findUser('email', email) != null) {
      throw const FormatException('This email is already registered.');
    }
    final random = Random.secure();
    final salt = base64Encode(List.generate(16, (_) => random.nextInt(256)));
    // compute() runs the hashing off the UI thread.
    final hash = await compute(_pbkdf2, (password, salt, _rounds));
    final id =
        await _db.insertUser(name.trim(), email, '$_rounds:$salt:$hash');
    await _saveSession(id);
    return User(id, name.trim(), email);
  }

  static Future<User> login(String email, String password) async {
    final row = await _db.findUser('email', email.trim().toLowerCase());
    if (row != null) {
      final parts = (row['password_hash'] as String).split(':');
      final hash = await compute(
          _pbkdf2, (password, parts[1], int.parse(parts[0])));
      if (hash == parts[2]) {
        await _saveSession(row['id'] as int);
        return _toUser(row);
      }
    }
    throw const FormatException('Incorrect email or password.');
  }

  static Future<void> logout() async =>
      (await SharedPreferences.getInstance()).remove(_key);
}
