class ProductModel {
  final int id;
  final int idCategory;
  final String categoryName;
  final String name;
  final String description;
  final bool available;
  final int stock;
  final String expired;
  final String? createdAt;
  final String? updatedAt;
  final String? publishedAt;

  const ProductModel({
    required this.id,
    required this.idCategory,
    required this.categoryName,
    required this.name,
    required this.description,
    required this.available,
    required this.stock,
    required this.expired,
    this.createdAt,
    this.updatedAt,
    this.publishedAt,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: int.tryParse('${map['id'] ?? 0}') ?? 0,
      idCategory: int.tryParse('${map['id_category'] ?? map['idCategory'] ?? 0}') ?? 0,
      categoryName: '${map['category_name'] ?? map['categoryName'] ?? ''}',
      name: '${map['name'] ?? ''}',
      description: '${map['description'] ?? ''}',
      available: map['available'] == true || '${map['available']}'.toLowerCase() == 'true' || '${map['available']}' == '1',
      stock: int.tryParse('${map['stock'] ?? 0}') ?? 0,
      expired: '${map['expired'] ?? ''}',
      createdAt: map['createdAt']?.toString(),
      updatedAt: map['updatedAt']?.toString(),
      publishedAt: map['publishedAt']?.toString(),
    );
  }
}
