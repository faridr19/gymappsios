class Trainer {
  final int id;
  final String name;
  final String specialty;
  final double rating; // 0..5
  final int pricePerSession; // in IDR

  const Trainer({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.pricePerSession,
  });
}
