import 'package:cloud_firestore/cloud_firestore.dart';

class ExpenseModel {
  final String id;
  final String title;
  final double amount;
  final String category;
  final DateTime date;

  ExpenseModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  factory ExpenseModel.fromMap(String id, Map<String, dynamic> map) =>
      ExpenseModel(
        id: id,
        title: map['title'] ?? '',
        amount: (map['amount'] as num).toDouble(),
        category: map['category'] ?? 'Other',
        date: (map['date'] as Timestamp).toDate(),
      );

  Map<String, dynamic> toMap() => {
    'title': title,
    'amount': amount,
    'category': category,
    'date': Timestamp.fromDate(date),
  };
}

class ExpenseCategories {
  static const String food = 'Food';
  static const String transport = 'Transport';
  static const String hotel = 'Hotel';
  static const String activities = 'Activities';
  static const String shopping = 'Shopping';
  static const String other = 'Other';

  static const List<String> all = [
    food, transport, hotel, activities, shopping, other
  ];
}
