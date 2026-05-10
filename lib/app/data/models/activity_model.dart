import 'package:cloud_firestore/cloud_firestore.dart';

class ActivityModel {
  final String id;
  final String title;
  final String? time;
  final String? notes;
  final DateTime date;

  ActivityModel({
    required this.id,
    required this.title,
    this.time,
    this.notes,
    required this.date,
  });

  factory ActivityModel.fromMap(String id, Map<String, dynamic> map) =>
      ActivityModel(
        id: id,
        title: map['title'] ?? '',
        time: map['time'],
        notes: map['notes'],
        date: (map['date'] as Timestamp).toDate(),
      );

  Map<String, dynamic> toMap() => {
    'title': title,
    'time': time,
    'notes': notes,
    'date': Timestamp.fromDate(date),
  };
}
