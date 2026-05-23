import 'package:equatable/equatable.dart';

class Category extends Equatable {
  final String id;
  final String name;
  final bool isSynced;
  final bool isDeleted;

  const Category({
    required this.id,
    required this.name,
    this.isSynced = false,
    this.isDeleted = false,
  });

  Category copyWith({
    String? id,
    String? name,
    bool? isSynced,
    bool? isDeleted,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      isSynced: isSynced ?? this.isSynced,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  // Database serialization
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'is_synced': isSynced ? 1 : 0,
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  // Database deserialization
  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as String,
      name: map['name'] as String,
      isSynced: (map['is_synced'] as int) == 1,
      isDeleted: (map['is_deleted'] as int) == 1,
    );
  }

  // API JSON serialization
  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'is_deleted': isDeleted};
  }

  // API JSON deserialization
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      isSynced: true, // Synced by default if loaded from server
      isDeleted: json['is_deleted'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [id, name, isSynced, isDeleted];
}
