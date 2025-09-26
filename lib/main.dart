import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'routes/routes.dart';
import 'providers/auth_provider.dart';
import 'providers/trainer_provider.dart';
import 'providers/training_provider.dart';
import 'data/services/api_service.dart';
import 'data/repositories/auth_repository.dart';

void main() {
  // Pilih salah satu API:
  final api = MockApiService();
  // final api = HttpApiService(baseUrl: 'https://api-kamu.com'); // contoh jika sudah punya server
  final authRepo = AuthRepository(api);

  runApp(MyApp(api: api, authRepo: authRepo));
}

class MyApp extends StatelessWidget {
  final ApiService api;
  final AuthRepository authRepo;
  const MyApp({super.key, required this.api, required this.authRepo});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(repo: authRepo)),
        ChangeNotifierProvider(create: (_) => TrainerProvider(api: api)),
        ChangeNotifierProvider(create: (_) => TrainingProvider(api: api)), // << baru
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'GYM+',
        theme: AppTheme.light(),
        onGenerateRoute: AppRoutes.onGenerateRoute,
        initialRoute: AppRoutes.splash,
      ),
    );
  }
}
