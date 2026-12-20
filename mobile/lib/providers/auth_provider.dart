import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../core/api_service.dart';
import '../models/user_model.dart';

class AppAuthProvider extends ChangeNotifier {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  AppUser? _user;
  bool _initializing = true;
  bool _busy = false;
  String? _error;

  AppUser? get user => _user;
  bool get initializing => _initializing;
  bool get busy => _busy;
  String? get error => _error;

  AppAuthProvider() {
    _restoreSession();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> _restoreSession() async {
    try {
      final fbUser = _firebaseAuth.currentUser;
      if (fbUser != null) {
        await syncWithBackend();
      }
    } catch (_) {
      await _firebaseAuth.signOut();
      _user = null;
    } finally {
      _initializing = false;
      notifyListeners();
    }
  }

  Future<bool> login({required String email, required String password}) async {
    _busy = true;
    _error = null;
    notifyListeners();

    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await syncWithBackend();

      if (_user?.role == 'ADMIN') {
        await _firebaseAuth.signOut();
        _user = null;
        _error =
            'Super Admin accounts must sign in through the Web Admin Portal.';
        return false;
      }
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _mapFirebaseError(e.code);
      return false;
    } catch (e) {
      await _firebaseAuth.signOut();
      _user = null;
      _error = ApiService.extractError(e);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> registerStudent({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _busy = true;
    _error = null;
    notifyListeners();

    try {
      await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await syncWithBackend(fullName: fullName.trim());
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _mapFirebaseError(e.code);
      return false;
    } catch (e) {
      _error = ApiService.extractError(e);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> completeOnboarding({
    required String rollNumber,
    required String departmentId,
    required int semester,
  }) async {
    _busy = true;
    _error = null;
    notifyListeners();

    try {
      await syncWithBackend(
        rollNumber: rollNumber.trim().toUpperCase(),
        departmentId: departmentId,
        semester: semester,
      );
      return true;
    } catch (e) {
      _error = ApiService.extractError(e);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> syncWithBackend({
    String? fullName,
    String? rollNumber,
    String? departmentId,
    int? semester,
  }) async {
    final payload = <String, dynamic>{};
    if (fullName != null) payload['full_name'] = fullName;
    if (rollNumber != null) payload['roll_number'] = rollNumber;
    if (departmentId != null) payload['department_id'] = departmentId;
    if (semester != null) payload['semester'] = semester;

    final response = await ApiService.dio.post('/auth/sync', data: payload);
    _user = AppUser.fromJson(response.data['user']);
    notifyListeners();
  }

  Future<void> logout() async {
    await _firebaseAuth.signOut();
    _user = null;
    _error = null;
    notifyListeners();
  }

  Future<String?> sendPasswordReset(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapFirebaseError(e.code);
    } catch (_) {
      return 'Could not send password reset email. Please try again.';
    }
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Invalid email or password. Please check your credentials.';
      case 'email-already-in-use':
        return 'This email is already registered. Please sign in instead.';
      case 'weak-password':
        return 'Password is too weak. Use at least 8 characters with letters and numbers.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return 'Authentication failed ($code).';
    }
  }
}
