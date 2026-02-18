class ProductModel {
  final dynamic id;
  final String name;
  final int price;
  final String description;
  final String status; // 'active' | 'draft'
  final String updatedAt; // ISO string UTC
  final int dirty; // 0/1

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.status,
    required this.updatedAt,
    this.dirty = 0,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    id: json['id'] as int?,
    name: (json['name'] ?? '') as String,
    price: (json['price'] as num).toInt(),
    description: (json['description'] ?? '') as String,
    status: (json['status'] ?? 'draft') as String,
    updatedAt:
        (json['updatedAt'] ?? DateTime.now().toUtc().toIso8601String())
            as String,
    dirty: (json['dirty'] ?? 0) as int,
  );

  factory ProductModel.fromJsonCreated(Map<String, dynamic> json) =>
      ProductModel(
        id: json['id'] as String,
        name: (json['name'] ?? '') as String,
        price: (json['price'] as num).toInt(),
        description: (json['description'] ?? '') as String,
        status: (json['status'] ?? 'draft') as String,
        updatedAt:
            (json['updatedAt'] ?? DateTime.now().toUtc().toIso8601String())
                as String,
        dirty: (json['dirty'] ?? 0) as int,
      );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'name': name,
    'price': price,
    'description': description,
    'status': status,
    'updatedAt': updatedAt,
  };

  Map<String, dynamic> toDb() => {
    'id': id,
    'name': name,
    'price': price,
    'description': description,
    'status': status,
    'updatedAt': updatedAt,
    'dirty': dirty,
  };

  factory ProductModel.fromDb(Map<String, dynamic> row) => ProductModel(
    id: row['id'] as int?,
    name: row['name'] as String,
    price: (row['price'] as num).toInt(),
    description: row['description'] as String,
    status: row['status'] as String,
    updatedAt: row['updatedAt'] as String,
    dirty: (row['dirty'] as num).toInt(),
  );

  ProductModel copyWith({
    int? id,
    String? name,
    int? price,
    String? description,
    String? status,
    String? updatedAt,
    int? dirty,
  }) => ProductModel(
    id: id ?? this.id,
    name: name ?? this.name,
    price: price ?? this.price,
    description: description ?? this.description,
    status: status ?? this.status,
    updatedAt: updatedAt ?? this.updatedAt,
    dirty: dirty ?? this.dirty,
  );
}
