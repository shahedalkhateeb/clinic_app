import 'dart:math';

import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/user_model.dart';
import '../utils/app_strings.dart';

class AuthProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  UserModel? _currentUser;
  bool _isLoading = false;

  String? _birthday;
  String? _gender;

  UserModel? _pendingUser;
  String? _activationCode;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;
  String? get birthday => _birthday;
  String? get gender => _gender;
  String? get activationCode => _activationCode;
  String? get pendingPhone => _pendingUser?.phone;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }


  Future<String?> startRegister({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final cleanEmail = email.trim().toLowerCase();
      if (await _db.isEmailTaken(cleanEmail)) {
        return tr('This email is already registered');
      }
      _pendingUser = UserModel(
        fullName: fullName.trim(),
        email: cleanEmail,
        phone: phone.trim(),
        password: password,
      );
      _generateCode();
      return null;
    } catch (e) {
      return tr('Something went wrong, please try again');
    } finally {
      _setLoading(false);
    }
  }

  void _generateCode() {
    _activationCode = (1000 + Random().nextInt(9000)).toString();
  }

  void resendCode() {
    _generateCode();
    notifyListeners();
  }

  Future<String?> confirmActivation(String code) async {
    if (_pendingUser == null) return tr('Something went wrong, please try again');
    if (code != _activationCode) return tr('The code is incorrect');

    _setLoading(true);
    try {
      final id = await _db.insertUser(_pendingUser!);
      _currentUser = await _db.getUserById(id);
      _pendingUser = null;
      _activationCode = null;
      await _loadExtraProfile();
      return null;
    } catch (e) {
      return tr('Something went wrong, please try again');
    } finally {
      _setLoading(false);
    }
  }


  Future<String?> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final user = await _db.getUserByEmailAndPassword(
        email.trim().toLowerCase(),
        password,
      );
      if (user == null) {
        return tr('Incorrect email or password');
      }
      _currentUser = user;
      await _loadExtraProfile();
      return null;
    } catch (e) {
      return tr('Something went wrong, please try again');
    } finally {
      _setLoading(false);
    }
  }

  void logout() {
    _currentUser = null;
    _birthday = null;
    _gender = null;
    notifyListeners();
  }


  Future<String?> resetPassword({
    required String email,
    required String phone,
    required String newPassword,
  }) async {
    _setLoading(true);
    try {
      final rows = await _db.resetPassword(
        email.trim().toLowerCase(),
        phone.trim(),
        newPassword,
      );
      if (rows == 0) {
        return tr('No account matches this email and phone number');
      }
      return null;
    } catch (e) {
      return tr('Something went wrong, please try again');
    } finally {
      _setLoading(false);
    }
  }


  Future<void> _loadExtraProfile() async {
    final id = _currentUser!.id;
    _birthday = await _db.getSetting('birthday_$id');
    _gender = await _db.getSetting('gender_$id');
  }

  Future<String?> updateProfile({
    required String fullName,
    required String email,
    required String phone,
    String? birthday,
    String? gender,
  }) async {
    if (_currentUser == null) return tr('Something went wrong, please try again');

    _setLoading(true);
    try {
      final cleanEmail = email.trim().toLowerCase();
      if (await _db.isEmailTaken(cleanEmail, exceptUserId: _currentUser!.id)) {
        return tr('This email is used by another account');
      }

      final updatedUser = _currentUser!.copyWith(
        fullName: fullName.trim(),
        email: cleanEmail,
        phone: phone.trim(),
      );
      await _db.updateUser(updatedUser);
      _currentUser = updatedUser;

      final id = updatedUser.id;
      if (birthday != null) {
        await _db.setSetting('birthday_$id', birthday);
        _birthday = birthday;
      }
      if (gender != null) {
        await _db.setSetting('gender_$id', gender);
        _gender = gender;
      }
      return null;
    } catch (e) {
      return tr('Something went wrong, please try again');
    } finally {
      _setLoading(false);
    }
  }
}
