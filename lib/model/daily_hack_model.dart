// lib/models/daily_hack_model.dart
class DailyHack {
  final String id;
  final String text;
  final DateTime date;
  final int likes;

  DailyHack({
    required this.id,
    required this.text,
    required this.date,
    required this.likes,
  });

  factory DailyHack.fromMap(Map<String, dynamic> data, String id) {
    return DailyHack(
      id: id,
      text: data['text'] ?? '',
      date: DateTime.parse(data['date']),
      likes: data['likes'] ?? 0,
    );
  }
}
