import '../services/api_service.dart';
import '../models/user.dart';

class AuthRepository {
  final ApiService api;
  AuthRepository(this.api);

  Future<User> login(String email, String password) => api.login(email, password);
  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    int? age,
    String? gender,
    double? heightCm,
    double? weightKg,
  }) =>
      api.register(
        fullName: fullName,
        email: email,
        password: password,
        age: age,
        gender: gender,
        heightCm: heightCm,
        weightKg: weightKg,
      );
}
