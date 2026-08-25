class ProductModel {
  final String id;
  final String title;
  final String description;
  final int price;
  final String badge;
  final String iconType;

  ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.badge,
    required this.iconType,
  });

  factory ProductModel.fromMap(String id, Map<String, dynamic> data) {
    return ProductModel(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      price: data['price'] ?? 0,
      badge: data['badge'] ?? '',
      iconType: data['iconType'] ?? 'tv',
    );
  }
}
