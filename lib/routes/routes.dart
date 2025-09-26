import 'package:flutter/material.dart';
import '../ui/screens/splash_screen.dart';
import '../ui/screens/login_screen.dart';
import '../ui/screens/register_screen.dart';
import '../ui/screens/home_screen.dart';
import '../ui/screens/trainer_list_screen.dart';
import '../ui/screens/booking_screen.dart';
import '../ui/screens/bookings_screen.dart';
import '../ui/screens/training_list_screen.dart';
import '../ui/screens/my_trainings_screen.dart';

class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const trainers = '/trainers';
  static const booking = '/booking';
  static const bookings = '/bookings';
  static const trainings = '/trainings';
  static const myTrainings = '/my-trainings';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case trainers:
        return MaterialPageRoute(builder: (_) => const TrainerListScreen());
      case bookings:
        return MaterialPageRoute(builder: (_) => const BookingsScreen());
      case booking:
        final args = settings.arguments as Map<String, dynamic>;
        final trainerId = args['trainerId'] as int;
        final trainerName = args['trainerName'] as String;
        return MaterialPageRoute(builder: (_) => BookingScreen(trainerId: trainerId, trainerName: trainerName));
      case trainings:
        return MaterialPageRoute(builder: (_) => const TrainingListScreen());
      case myTrainings:
        return MaterialPageRoute(builder: (_) => const MyTrainingsScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(body: Center(child: Text('Route tidak ditemukan'))),
        );
    }
  }
}
