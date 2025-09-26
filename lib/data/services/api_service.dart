import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../../data/models/user.dart';
import '../../data/models/trainer.dart';
import '../../data/models/booking.dart';
import '../../data/models/training.dart';

/// Abstraksi API supaya nanti mudah diganti ke API beneran.
abstract class ApiService {
  // Auth
  Future<User> login(String email, String password);
  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    int? age,
    String? gender,
    double? heightCm,
    double? weightKg,
  });

  // Trainer & Booking
  Future<List<Trainer>> getTrainers();
  Future<Booking> createBooking({required int userId, required int trainerId, required DateTime dateTime});
  Future<List<Booking>> getBookings({required int userId});
  Future<bool> cancelBooking({required int bookingId, required int userId});
  Future<Booking?> rescheduleBooking({required int bookingId, required int userId, required DateTime newDateTime});

  // Training (FITUR BARU)
  Future<List<Training>> getTrainings();
  Future<bool> joinTraining({required int trainingId, required int userId});
  Future<List<Training>> getJoinedTrainings({required int userId});
  Future<bool> leaveTraining({required int trainingId, required int userId});
}

/// Implementasi mock untuk development tanpa backend.
class MockApiService implements ApiService {
  int _userIdAutoInc = 2; // 1 dipakai oleh default user
  int _bookingIdAutoInc = 1;

  final List<Map<String, dynamic>> _users = [
    {
      'id': 1,
      'fullName': 'Test User',
      'email': 'test@example.com',
      'password': '123456',
    },
  ];

  final List<Trainer> _trainers = const [
    Trainer(id: 1, name: 'Andi Pratama', specialty: 'Weight Training', rating: 4.7, pricePerSession: 150000),
    Trainer(id: 2, name: 'Siti Lestari', specialty: 'Yoga & Mobility', rating: 4.9, pricePerSession: 170000),
    Trainer(id: 3, name: 'Budi Santoso', specialty: 'HIIT & Cardio', rating: 4.5, pricePerSession: 140000),
    Trainer(id: 4, name: 'Nadia Putri', specialty: 'Pilates', rating: 4.8, pricePerSession: 180000),
  ];

  final Map<int, List<Booking>> _bookingsByUser = {};

  // ====== DATA TRAINING (BARU) ======
  List<Training> _trainings = [
    Training(
      id: 1,
      trainerId: 1,
      trainerName: 'Andi Pratama',
      title: 'Beginner Weight Training',
      description: 'Fundamental gerakan compound untuk pemula',
      startAt: DateTime.now().add(const Duration(days: 2, hours: 10)),
      capacity: 10,
      joinedCount: 3,
    ),
    Training(
      id: 2,
      trainerId: 2,
      trainerName: 'Siti Lestari',
      title: 'Sunrise Yoga Flow',
      description: 'Mobilitas & pernapasan, cocok semua level',
      startAt: DateTime.now().add(const Duration(days: 3, hours: 7)),
      capacity: 20,
      joinedCount: 12,
    ),
  ];
  final Map<int, Set<int>> _joinedTrainingByUser = {}; // userId -> set trainingId

  // ====== AUTH ======
  @override
  Future<User> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final user = _users.firstWhere(
      (u) => u['email'] == email && u['password'] == password,
      orElse: () => {},
    );
    if (user.isEmpty) {
      throw Exception('Email atau password salah');
    }
    return User(id: user['id'], fullName: user['fullName'], email: user['email']);
  }

  @override
  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    int? age,
    String? gender,
    double? heightCm,
    double? weightKg,
  }) async {
    await Future.delayed(const Duration(milliseconds: 900));
    final exists = _users.any((u) => u['email'] == email);
    if (exists) return false;

    _users.add({
      'id': _userIdAutoInc++,
      'fullName': fullName,
      'email': email,
      'password': password,
      'age': age,
      'gender': gender,
      'heightCm': heightCm,
      'weightKg': weightKg,
    });
    return true;
  }

  // ====== TRAINER & BOOKING ======
  @override
  Future<List<Trainer>> getTrainers() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _trainers;
  }

  @override
  Future<Booking> createBooking({required int userId, required int trainerId, required DateTime dateTime}) async {
    await Future.delayed(const Duration(milliseconds: 700));
    final booking = Booking(id: _bookingIdAutoInc++, trainerId: trainerId, userId: userId, dateTime: dateTime);
    final list = _bookingsByUser.putIfAbsent(userId, () => []);
    list.add(booking);
    return booking;
  }

  @override
  Future<List<Booking>> getBookings({required int userId}) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return List.unmodifiable(_bookingsByUser[userId] ?? []);
  }

  @override
  Future<bool> cancelBooking({required int bookingId, required int userId}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final list = _bookingsByUser[userId];
    if (list == null) return false;
    final before = list.length;
    list.removeWhere((b) => b.id == bookingId);
    return list.length < before;
  }

  @override
  Future<Booking?> rescheduleBooking({required int bookingId, required int userId, required DateTime newDateTime}) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final list = _bookingsByUser[userId];
    if (list == null) return null;
    final idx = list.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return null;
    final old = list[idx];
    final updated = Booking(id: old.id, trainerId: old.trainerId, userId: old.userId, dateTime: newDateTime);
    list[idx] = updated;
    return updated;
  }

  // ====== TRAINING (BARU) ======
  @override
  Future<List<Training>> getTrainings() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return List.unmodifiable(_trainings);
  }

  @override
  Future<bool> joinTraining({required int trainingId, required int userId}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final tIndex = _trainings.indexWhere((e) => e.id == trainingId);
    if (tIndex == -1) return false;
    final t = _trainings[tIndex];

    final set = _joinedTrainingByUser.putIfAbsent(userId, () => <int>{});
    if (set.contains(trainingId)) return true; // sudah join = sukses
    if (t.joinedCount >= t.capacity) return false; // penuh

    set.add(trainingId);
    _trainings[tIndex] = Training(
      id: t.id,
      trainerId: t.trainerId,
      trainerName: t.trainerName,
      title: t.title,
      description: t.description,
      startAt: t.startAt,
      capacity: t.capacity,
      joinedCount: t.joinedCount + 1,
    );
    return true;
  }

  @override
  Future<List<Training>> getJoinedTrainings({required int userId}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final ids = _joinedTrainingByUser[userId] ?? <int>{};
    return _trainings.where((t) => ids.contains(t.id)).toList(growable: false);
  }

  @override
  Future<bool> leaveTraining({required int trainingId, required int userId}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final set = _joinedTrainingByUser[userId];
    if (set == null) return false;
    final removed = set.remove(trainingId);
    if (removed) {
      final idx = _trainings.indexWhere((e) => e.id == trainingId);
      final t = _trainings[idx];
      _trainings[idx] = Training(
        id: t.id,
        trainerId: t.trainerId,
        trainerName: t.trainerName,
        title: t.title,
        description: t.description,
        startAt: t.startAt,
        capacity: t.capacity,
        joinedCount: (t.joinedCount - 1).clamp(0, t.capacity),
      );
    }
    return removed;
  }

  // Helper format tanggal (dipakai di UI Bookings)
  static String fmt(DateTime dt) => DateFormat('dd MMM yyyy HH:mm').format(dt);
}

/// Contoh implementasi API nyata (REST). Ganti baseUrl sesuai server Anda.
class HttpApiService implements ApiService {
  final String baseUrl;
  final http.Client _client;
  HttpApiService({required this.baseUrl, http.Client? client}) : _client = client ?? http.Client();

  // Auth
  @override
  Future<User> login(String email, String password) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode != 200) throw Exception('Login gagal');
    final json = jsonDecode(res.body) as Map<String, dynamic>;
    return User(id: json['id'], fullName: json['fullName'], email: json['email']);
  }

  @override
  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    int? age,
    String? gender,
    double? heightCm,
    double? weightKg,
  }) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'fullName': fullName,
        'email': email,
        'password': password,
        'age': age,
        'gender': gender,
        'heightCm': heightCm,
        'weightKg': weightKg,
      }),
    );
    return res.statusCode == 201 || res.statusCode == 200;
  }

  // Trainer & booking
  @override
  Future<List<Trainer>> getTrainers() async {
    final res = await _client.get(Uri.parse('$baseUrl/trainers'));
    if (res.statusCode != 200) throw Exception('Gagal memuat trainer');
    final list = (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
    return list
        .map((e) => Trainer(
              id: e['id'],
              name: e['name'],
              specialty: e['specialty'],
              rating: (e['rating'] as num).toDouble(),
              pricePerSession: e['pricePerSession'],
            ))
        .toList();
  }

  @override
  Future<Booking> createBooking({required int userId, required int trainerId, required DateTime dateTime}) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/bookings'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'userId': userId, 'trainerId': trainerId, 'dateTime': dateTime.toIso8601String()}),
    );
    if (res.statusCode != 201 && res.statusCode != 200) throw Exception('Gagal membuat booking');
    final j = jsonDecode(res.body);
    return Booking(id: j['id'], trainerId: j['trainerId'], userId: j['userId'], dateTime: DateTime.parse(j['dateTime']));
  }

  @override
  Future<List<Booking>> getBookings({required int userId}) async {
    final res = await _client.get(Uri.parse('$baseUrl/users/$userId/bookings'));
    if (res.statusCode != 200) throw Exception('Gagal memuat bookings');
    final list = (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
    return list
        .map((j) => Booking(id: j['id'], trainerId: j['trainerId'], userId: j['userId'], dateTime: DateTime.parse(j['dateTime'])))
        .toList();
  }

  @override
  Future<bool> cancelBooking({required int bookingId, required int userId}) async {
    final res = await _client.delete(Uri.parse('$baseUrl/bookings/$bookingId'));
    return res.statusCode == 200 || res.statusCode == 204;
  }

  @override
  Future<Booking?> rescheduleBooking({required int bookingId, required int userId, required DateTime newDateTime}) async {
    final res = await _client.patch(
      Uri.parse('$baseUrl/bookings/$bookingId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'dateTime': newDateTime.toIso8601String()}),
    );
    if (res.statusCode != 200) return null;
    final j = jsonDecode(res.body);
    return Booking(id: j['id'], trainerId: j['trainerId'], userId: j['userId'], dateTime: DateTime.parse(j['dateTime']));
  }

  // ====== TRAINING (BARU) ======
  @override
  Future<List<Training>> getTrainings() async {
    final res = await _client.get(Uri.parse('$baseUrl/trainings'));
    if (res.statusCode != 200) throw Exception('Gagal memuat trainings');
    final list = (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
    return list
        .map((e) => Training(
              id: e['id'],
              trainerId: e['trainerId'],
              trainerName: e['trainerName'],
              title: e['title'],
              description: e['description'] ?? '',
              startAt: DateTime.parse(e['startAt']),
              capacity: e['capacity'] ?? 0,
              joinedCount: e['joinedCount'] ?? 0,
            ))
        .toList();
  }

  @override
  Future<bool> joinTraining({required int trainingId, required int userId}) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/trainings/$trainingId/join'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'userId': userId}),
    );
    return res.statusCode == 200 || res.statusCode == 201;
  }

  @override
  Future<List<Training>> getJoinedTrainings({required int userId}) async {
    final res = await _client.get(Uri.parse('$baseUrl/users/$userId/trainings'));
    if (res.statusCode != 200) throw Exception('Gagal memuat training saya');
    final list = (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
    return list
        .map((e) => Training(
              id: e['id'],
              trainerId: e['trainerId'],
              trainerName: e['trainerName'],
              title: e['title'],
              description: e['description'] ?? '',
              startAt: DateTime.parse(e['startAt']),
              capacity: e['capacity'] ?? 0,
              joinedCount: e['joinedCount'] ?? 0,
            ))
        .toList();
  }

  @override
  Future<bool> leaveTraining({required int trainingId, required int userId}) async {
    final res = await _client.delete(Uri.parse('$baseUrl/trainings/$trainingId/join?userId=$userId'));
    return res.statusCode == 200 || res.statusCode == 204;
  }
}
