class CategoryDetail {
  final int id;
  final String name;
  final String slug;
  final DateTime createdAt;
  final DateTime updatedAt;

  CategoryDetail({
    required this.id,
    required this.name,
    required this.slug,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CategoryDetail.fromJson(Map<String, dynamic> json) {
    return CategoryDetail(
      id: json['id'] as int,
      name: json['name'] as String,
      slug: json['slug'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}

class CategoryListEnvelope {
  final List<CategoryDetail> data;
  final String message;

  CategoryListEnvelope({required this.data, required this.message});

  factory CategoryListEnvelope.fromJson(Map<String, dynamic> json) {
    return CategoryListEnvelope(
      data: (json['data'] as List)
          .map((e) => CategoryDetail.fromJson(e as Map<String, dynamic>))
          .toList(),
      message: json['message'] as String,
    );
  }
}
