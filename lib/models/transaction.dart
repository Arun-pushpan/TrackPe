import 'package:equatable/equatable.dart';

class Transaction extends Equatable {
  final String id;
  final double amount;
  final String note;
  final String type; // 'credit' or 'debit'
  final String categoryId;
  final String? categoryName; // Populated via SQL JOIN
  final bool isSynced;
  final bool isDeleted;
  final DateTime createdAt;

  const Transaction({
    required this.id,
    required this.amount,
    required this.note,
    required this.type,
    required this.categoryId,
    this.categoryName,
    this.isSynced = false,
    this.isDeleted = false,
    required this.createdAt,
  });

  Transaction copyWith({
    String? id,
    double? amount,
    String? note,
    String? type,
    String? categoryId,
    String? categoryName,
    bool? isSynced,
    bool? isDeleted,
    DateTime? createdAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      isSynced: isSynced ?? this.isSynced,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Check if it is debit/expense
  bool get isDebit => type == 'debit';
  bool get isCredit => type == 'credit';

  // Database serialization
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'note': note,
      'type': type,
      'category_id': categoryId,
      'is_synced': isSynced ? 1 : 0,
      'is_deleted': isDeleted ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Database deserialization (includes SQL JOIN category_name mapping)
  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as String,
      amount: map['amount'] as double,
      note: map['note'] as String,
      type: map['type'] as String,
      categoryId: map['category_id'] as String,
      categoryName: map['category_name'] as String?, // From JOIN select!
      isSynced: (map['is_synced'] as int) == 1,
      isDeleted: (map['is_deleted'] as int) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  // API JSON serialization
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'note': note,
      'type': type,
      'category_id': categoryId,
      'is_deleted': isDeleted,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // API JSON deserialization
  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      note: json['note'] as String,
      type: json['type'] as String,
      categoryId: json['category_id'] as String,
      isSynced: true, // Synced by default if retrieved from remote
      isDeleted: json['is_deleted'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  @override
  List<Object?> get props => [
    id,
    amount,
    note,
    type,
    categoryId,
    categoryName,
    isSynced,
    isDeleted,
    createdAt,
  ];
}
