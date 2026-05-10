import 'package:cloud_firestore/cloud_firestore.dart';

class TripModel {
  final String id;
  final String userId;
  final String title;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final String? imageUrl;
  final DateTime createdAt;

  TripModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.budget,
    this.imageUrl,
    required this.createdAt,
  });

  factory TripModel.fromMap(String id, Map<String, dynamic> map) => TripModel(
    id: id,
    userId: map['userId'] ?? '',
    title: map['title'] ?? '',
    destination: map['destination'] ?? '',
    startDate: (map['startDate'] as Timestamp).toDate(),
    endDate: (map['endDate'] as Timestamp).toDate(),
    budget: (map['budget'] as num).toDouble(),
    imageUrl: map['imageUrl'],
    createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'title': title,
    'destination': destination,
    'startDate': Timestamp.fromDate(startDate),
    'endDate': Timestamp.fromDate(endDate),
    'budget': budget,
    'imageUrl': imageUrl,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  bool get isUpcoming => startDate.isAfter(DateTime.now());
  bool get isOngoing =>
      startDate.isBefore(DateTime.now()) && endDate.isAfter(DateTime.now());
  bool get isPast => endDate.isBefore(DateTime.now());

  int get durationDays => endDate.difference(startDate).inDays;
}
