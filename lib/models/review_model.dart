
class Review {
  final int productId;
  final String username;
  final int rating;
  final String comment;
  final DateTime createdAt;

  Review({
    required this.productId,
    required this.username,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'username': username,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      productId: json['productId'],
      username: json['username'],
      rating: json['rating'],
      comment: json['comment'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
