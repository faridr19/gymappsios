import 'package:flutter/foundation.dart';
import '../data/models/training.dart';
import '../data/services/api_service.dart';

class TrainingProvider extends ChangeNotifier {
  final ApiService api;
  TrainingProvider({required this.api});

  bool _loading = false;
  List<Training> _trainings = [];
  List<Training> _myTrainings = [];

  bool get isLoading => _loading;
  List<Training> get trainings => _trainings;
  List<Training> get myTrainings => _myTrainings;

  Future<void> fetchTrainings() async {
    _loading = true; notifyListeners();
    try {
      _trainings = await api.getTrainings();
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<void> fetchMyTrainings(int userId) async {
    _loading = true; notifyListeners();
    try {
      _myTrainings = await api.getJoinedTrainings(userId: userId);
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<bool> join(int trainingId, int userId) async {
    _loading = true; notifyListeners();
    try {
      final ok = await api.joinTraining(trainingId: trainingId, userId: userId);
      if (ok) {
        _myTrainings = await api.getJoinedTrainings(userId: userId);
        _trainings = await api.getTrainings();
      }
      return ok;
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<bool> leave(int trainingId, int userId) async {
    _loading = true; notifyListeners();
    try {
      final ok = await api.leaveTraining(trainingId: trainingId, userId: userId);
      if (ok) {
        _myTrainings = await api.getJoinedTrainings(userId: userId);
        _trainings = await api.getTrainings();
      }
      return ok;
    } finally {
      _loading = false; notifyListeners();
    }
  }
}
