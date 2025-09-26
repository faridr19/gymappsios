import 'package:flutter/foundation.dart';
import '../data/models/user.dart';
import '../data/repositories/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository repo;
  User? _currentUser;
  bool _loading = false;

  AuthProvider({required this.repo});

  User? get currentUser => _currentUser;
  bool get isLoading => _loading;
  bool get isLoggedIn => _currentUser != null;

  Future<bool> login(String email, String password) async {
    _loading = true; notifyListeners();
    try {
      _currentUser = await repo.login(email, password);
      await _persistUser();
      return true;
    } catch (_) {
      _currentUser = null;
      return false;
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    int? age,
    String? gender,
    double? heightCm,
    double? weightKg,
  }) async {
    _loading = true; notifyListeners();
    try {
      final ok = await repo.register(
        fullName: fullName,
        email: email,
        password: password,
        age: age,
        gender: gender,
        heightCm: heightCm,
        weightKg: weightKg,
      );
      return ok;
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<void> tryRestoreSession() async {
    final sp = await SharedPreferences.getInstance();
    final id = sp.getInt('user_id');
    final name = sp.getString('user_name');
    final email = sp.getString('user_email');
    if (id != null && name != null && email != null) {
      _currentUser = User(id: id, fullName: name, email: email);
      notifyListeners();
    }
  }

  void logout() async {
    _currentUser = null;
    notifyListeners();
    final sp = await SharedPreferences.getInstance();
    await sp.remove('user_id');
    await sp.remove('user_name');
    await sp.remove('user_email');
  }

  Future<void> _persistUser() async {
    if (_currentUser == null) return;
    final sp = await SharedPreferences.getInstance();
    await sp.setInt('user_id', _currentUser!.id);
    await sp.setString('user_name', _currentUser!.fullName);
    await sp.setString('user_email', _currentUser!.email);
  }
}
