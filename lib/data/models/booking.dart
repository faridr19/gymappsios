class Booking {
  final int id;
  final int trainerId;
  final int userId;
  final DateTime dateTime;

  const Booking({
    required this.id,
    required this.trainerId,
    required this.userId,
    required this.dateTime,
  });
}
