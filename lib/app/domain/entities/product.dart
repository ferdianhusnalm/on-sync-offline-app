import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final int id;
  final String name;
  final int price;
  final String description;
  final String status;
  final DateTime updatedAt;
  final bool dirty;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.status,
    required this.updatedAt,
    required this.dirty,
  });

  Product copyWith({
    int? id,
    String? name,
    int? price,
    String? description,
    String? status,
    DateTime? updatedAt,
    bool? dirty,
  }) => Product(
    id: id ?? this.id,
    name: name ?? this.name,
    price: price ?? this.price,
    description: description ?? this.description,
    status: status ?? this.status,
    updatedAt: updatedAt ?? this.updatedAt,
    dirty: dirty ?? this.dirty,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    price,
    description,
    status,
    updatedAt,
    dirty,
  ];
}
