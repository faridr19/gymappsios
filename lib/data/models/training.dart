class Training {
  final int id;
  final int trainerId;
  final String trainerName;
  final String title;
  final String description;
  final DateTime startAt;
  final int capacity;
  final int joinedCount;

  const Training({
    required this.id,
    required this.trainerId,
    required this.trainerName,
    required this.title,
    required this.description,
    required this.startAt,
    required this.capacity,
    required this.joinedCount,
  });
}
