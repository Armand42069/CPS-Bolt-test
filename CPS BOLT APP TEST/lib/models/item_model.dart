class ItemModel {
  final String id;
  final String code;
  final String name;
  final String? description;
  final String? category;
  final double price;
  final double? cost;
  final String unit;
  final String? imageUrl;
  final List<String>? images;
  final int stockQuantity;
  final String status;
  final String? createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  ItemModel({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    this.category,
    required this.price,
    this.cost,
    required this.unit,
    this.imageUrl,
    this.images,
    required this.stockQuantity,
    required this.status,
    this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    List<String>? imagesList;
    if (json['images'] != null) {
      if (json['images'] is List) {
        imagesList = (json['images'] as List).map((e) => e.toString()).toList();
      }
    }

    return ItemModel(
      id: json['id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      category: json['category'] as String?,
      price: (json['price'] as num).toDouble(),
      cost: json['cost'] != null ? (json['cost'] as num).toDouble() : null,
      unit: json['unit'] as String? ?? 'unit',
      imageUrl: json['image_url'] as String?,
      images: imagesList,
      stockQuantity: json['stock_quantity'] as int? ?? 0,
      status: json['status'] as String? ?? 'active',
      createdBy: json['created_by'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'description': description,
      'category': category,
      'price': price,
      'cost': cost,
      'unit': unit,
      'image_url': imageUrl,
      'images': images,
      'stock_quantity': stockQuantity,
      'status': status,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  ItemModel copyWith({
    String? id,
    String? code,
    String? name,
    String? description,
    String? category,
    double? price,
    double? cost,
    String? unit,
    String? imageUrl,
    List<String>? images,
    int? stockQuantity,
    String? status,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ItemModel(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      cost: cost ?? this.cost,
      unit: unit ?? this.unit,
      imageUrl: imageUrl ?? this.imageUrl,
      images: images ?? this.images,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isActive => status == 'active';
  bool get hasStock => stockQuantity > 0;
  double get profitMargin => cost != null ? ((price - cost!) / cost!) * 100 : 0;
}
