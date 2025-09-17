import 'package:cloud_firestore/cloud_firestore.dart';

class Transactions {
  final String type; // e.g., "Add Funds", "Purchase"
  final double amount;
  final DateTime date;
  final String description; // Optional: can describe the transaction

  Transactions({
    required this.type,
    required this.amount,
    required this.date,
    required this.description,
  });

  // Convert Firestore data to Transaction object
  factory Transactions.fromMap(Map<String, dynamic> map) {
    return Transactions(
      type: map['type'] ?? '',
      amount: (map['amount'] as num).toDouble(),
      date: (map['date'] as Timestamp).toDate(),
      description: map['description'] ?? '',
    );
  }

  // Convert Transaction object to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'amount': amount,
      'date': date,
      'description': description,
    };
  }
}
