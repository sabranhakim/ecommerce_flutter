class Review {
  final String id;
  final int productId;
  final String review;
  final int rating;
  final String userId; // Added userId field

  Review({
    required this.id,
    required this.productId,
    required this.review,
    required this.rating,
    required this.userId, // Added to constructor
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'].toString(),
      productId: json['product_id'],
      review: json['review'],
      rating: json['rating'],
      userId: json['user_id'].toString(), // Added to fromJson
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'review': review,
      'rating': rating,
      'user_id': userId, // Added to toJson
    };
  }
}
