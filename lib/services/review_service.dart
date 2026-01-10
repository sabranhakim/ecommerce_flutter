import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/review.dart';

class ReviewService {
  final String baseUrl = "http://10.101.157.163:5002/reviews";

  /// =========================
  /// GET ALL REVIEWS
  /// =========================
  Future<List<Review>> getReviews() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final Map<String, dynamic> res = json.decode(response.body);
      return (res['data'] as List).map((e) => Review.fromJson(e)).toList();
    }
    throw Exception('Failed to load reviews');
  }

  /// =========================
  /// GET REVIEWS BY PRODUCT
  /// =========================
  Future<List<Review>> getReviewsForProduct(int productId) async {
    final response = await http.get(Uri.parse('$baseUrl/$productId'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> res = json.decode(response.body);
      return (res['data'] as List).map((e) => Review.fromJson(e)).toList();
    }
    throw Exception('Failed to load product reviews');
  }

  Future<Review> getReviewById(String id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> res = json.decode(response.body);
      return Review.fromJson(res['data']);
    }
    throw Exception('Failed to load review with ID: $id');
  }

  /// =========================
  /// CREATE REVIEW
  /// =========================
  Future<Review> createReview({
    required int productId,
    required String review,
    required int rating,
    required int userId,
  }) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'product_id': productId,
        'review': review,
        'rating': rating,
        'user_id': userId,
      }),
    );

    if (response.statusCode == 201) {
      final Map<String, dynamic> res = json.decode(response.body);
      return Review.fromJson(res['data']);
    }

    throw Exception('Failed to create review: ${response.body}');
  }

  /// =========================
  /// UPDATE REVIEW (NO user_id)
  /// =========================
  Future<Review> updateReview(
    String reviewId, {
    String? review,
    int? rating,
    required int userId,
  }) async {
    final Map<String, dynamic> data = {'user_id': userId};

    if (review != null) data['review'] = review;
    if (rating != null) data['rating'] = rating;

    final response = await http.put(
      Uri.parse('$baseUrl/$reviewId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      final res = json.decode(response.body);
      return Review.fromJson(res['data']);
    }

    throw Exception('Failed to update review: ${response.body}');
  }


  /// =========================
  /// DELETE REVIEW (NO BODY)
  /// =========================
  Future<void> deleteReview(String reviewId, int userId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$reviewId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'user_id': userId}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete review: ${response.body}');
    }
  }
}
