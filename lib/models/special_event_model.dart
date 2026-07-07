import 'package:cloud_firestore/cloud_firestore.dart';

class SpecialEvent {
  final String id;
  final String title;        // Mfano: "Siku ya Kuzaliwa ya Mpenzi"
  final DateTime date;       // Tarehe ya tukio
  final String eventType;    // Birthday, Anniversary, Wedding n.k.
  final int notificationId;  // ID ya kipekee kwa ajili ya local notification

  SpecialEvent({
    required this.id,
    required this.title,
    required this.date,
    required this.eventType,
    required this.notificationId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'date': Timestamp.fromDate(date),
      'eventType': eventType,
      'notificationId': notificationId,
    };
  }

  factory SpecialEvent.fromMap(Map<String, dynamic> map) {
    return SpecialEvent(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      eventType: map['eventType'] ?? '',
      notificationId: map['notificationId'] ?? 0,
    );
  }
}