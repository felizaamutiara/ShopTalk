
class Cart {
  final int id;
  final String status;
  final int totalItems;
  final double totalPrice;
  final List<CartItem> items;

  Cart({
    required this.id,
    required this.status,
    required this.totalItems,
    required this.totalPrice,
    required this.items,
  });

  factory Cart.fromJson(Map<String, dynamic> json) {
    return Cart(
      id: int.tryParse(json['id'].toString()) ?? 0,
      status: json['status']?.toString() ?? 'active',
      totalItems:
          int.tryParse(json['total_items'].toString()) ?? 0,
      totalPrice:
          double.tryParse(json['total_price'].toString()) ?? 0,
      items: (json['items'] as List? ?? [])
          .whereType<Map>()
          .map((item) => CartItem.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(),
    );
  }
}

class CartItem {
  final int id;
  final int productId;
  final String productName;
  final String? sku;
  final String? imageUrl;
  final int quantity;
  final double price;
  final double subtotal;

  CartItem({
    required this.id,
    required this.productId,
    required this.productName,
    this.sku,
    this.imageUrl,
    required this.quantity,
    required this.price,
    required this.subtotal,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final product = json['product'] is Map
        ? Map<String, dynamic>.from(json['product'])
        : <String, dynamic>{};

    return CartItem(
      id: int.tryParse(json['id'].toString()) ?? 0,
      productId:
          int.tryParse(product['id'].toString()) ?? 0,
      productName: product['name']?.toString() ?? 'Tanpa Nama',
      sku: product['sku']?.toString(),
      imageUrl: product['image_url']?.toString(),
      quantity:
          int.tryParse(json['quantity'].toString()) ?? 0,
      price: double.tryParse(json['price'].toString()) ?? 0,
      subtotal:
          double.tryParse(json['subtotal'].toString()) ?? 0,
    );
  }
}
