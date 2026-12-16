class ProductModel {
  final int? id;
  final String name;
  final String category;
  final int price;
  final int stock;
  final String description;
  final String? imagePath;
  final String createdAt;

  const ProductModel({
    this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    required this.description,
    this.imagePath,
    required this.createdAt,
  });

  int get totalStockValue => price * stock;

  ProductModel copyWith({
    int? id,
    String? name,
    String? category,
    int? price,
    int? stock,
    String? description,
    String? imagePath,
    String? createdAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'category': category,
      'price': price,
      'stock': stock,
      'description': description,
      'image_path': imagePath,
      'created_at': createdAt,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as int?,
      name: (map['name'] ?? '') as String,
      category: (map['category'] ?? 'Cake') as String,
      price: (map['price'] as num?)?.toInt() ?? 0,
      stock: (map['stock'] as num?)?.toInt() ?? 0,
      description: (map['description'] ?? '') as String,
      imagePath: map['image_path'] as String?,
      createdAt: (map['created_at'] ?? '') as String,
    );
  }
}
