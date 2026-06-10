class CategoryModel {
  final int id;
  final String name;
  final String description;
  final String? createdAt;
  final String? updatedAt;
  final String? publishedAt;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.description,
    this.createdAt,
    this.updatedAt,
    this.publishedAt,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: int.tryParse('${map['id'] ?? 0}') ?? 0,
      name: '${map['name'] ?? ''}',
      description: '${map['description'] ?? ''}',
      createdAt: map['createdAt']?.toString(),
      updatedAt: map['updatedAt']?.toString(),
      publishedAt: map['publishedAt']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'publishedAt': publishedAt,
    };
  }
}
