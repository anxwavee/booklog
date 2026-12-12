import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../data/auth_repository.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._repository);

  final AuthRepository _repository;

  bool _isSubmitting = false;
  ApiException? _error;

  bool get isSubmitting => _isSubmitting;
  ApiException? get error => _error;

  Future<bool> signIn(String username, String password) async {
    _isSubmitting = true;
    _error = null;
    notifyListeners();
    try {
      await _repository.signIn(username, password);
      return true;
    } on ApiException catch (e) {
      _error = e;
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> signOut() => _repository.signOut();
}
