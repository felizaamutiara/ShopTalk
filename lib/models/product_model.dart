
class Product {
  final int id;
  final String name;
  final String description;
  final String sku;
  final double price;
  final int stock;
  final String? imageUrl;
  final int? categoryId;
  final String? categoryName;

  Product({
    required this.id,
    required this.name,
    required this.description,
    this.sku = '',
    required this.price,
    this.stock = 0,
    this.imageUrl,
    this.categoryId,
    this.categoryName,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final category = json['category'];

    return Product(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name'] ?? json['title'] ?? 'Tanpa nama',
      description: json['description'] ?? '',
      sku: json['sku']?.toString() ?? '',
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0,
      stock: int.tryParse(json['stock']?.toString() ?? '0') ?? 0,
      imageUrl: json['image_url']?.toString(),
      categoryId: int.tryParse(json['category_id']?.toString() ?? ''),
      categoryName: category is Map
          ? category['name']?.toString()
          : category?.toString(),
    );
  }
}
