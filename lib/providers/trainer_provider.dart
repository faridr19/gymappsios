import 'package:flutter/foundation.dart';
import '../data/models/trainer.dart';
import '../data/models/booking.dart';
import '../data/services/api_service.dart';

class TrainerProvider extends ChangeNotifier {
  final ApiService api;
  TrainerProvider({required this.api});

  bool _loading = false;
  List<Trainer> _trainers = [];
  List<Booking> _bookings = [];

  bool get isLoading => _loading;
  List<Trainer> get trainers => _trainers;
  List<Booking> get bookings => _bookings;

  Future<void> fetchTrainers() async {
    _loading = true; notifyListeners();
    try {
      _trainers = await api.getTrainers();
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<void> fetchBookings(int userId) async {
    _loading = true; notifyListeners();
    try {
      _bookings = await api.getBookings(userId: userId);
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<Booking?> bookTrainer({required int userId, required int trainerId, required DateTime dateTime}) async {
    _loading = true; notifyListeners();
    try {
      final b = await api.createBooking(userId: userId, trainerId: trainerId, dateTime: dateTime);
      _bookings = await api.getBookings(userId: userId);
      return b;
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<bool> cancelBooking({required int bookingId, required int userId}) async {
    _loading = true; notifyListeners();
    try {
      final ok = await api.cancelBooking(bookingId: bookingId, userId: userId);
      if (ok) {
        _bookings = await api.getBookings(userId: userId);
      }
      return ok;
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<Booking?> reschedule({required int bookingId, required int userId, required DateTime newDateTime}) async {
    _loading = true; notifyListeners();
    try {
      final b = await api.rescheduleBooking(bookingId: bookingId, userId: userId, newDateTime: newDateTime);
      if (b != null) {
        _bookings = await api.getBookings(userId: userId);
      }
      return b;
    } finally {
      _loading = false; notifyListeners();
    }
  }
}
