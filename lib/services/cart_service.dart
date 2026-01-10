import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/cart.dart';
import '../models/product.dart';
import 'api_service.dart';

class CartService extends ChangeNotifier {
  final String baseUrl = 'http://10.101.157.163:8001';
  final ApiService apiService = ApiService();

  Future<List<CartItem>> getCartItems(int userId) async {
    print('CartService: Fetching cart items for userId: $userId');
    final response = await http.get(
      Uri.parse('$baseUrl/cart/$userId'),
      headers: {'Accept': 'application/json'},
    );

    print('CartService: getCartItems Status: ${response.statusCode}');
    print('CartService: getCartItems Body: ${response.body}');

    if (response.statusCode == 200) {
      final List<dynamic> itemsJson = json.decode(response.body);
      print('CartService: Raw items from backend: $itemsJson');

      if (itemsJson.isEmpty) {
        print('CartService: Backend returned an empty cart list.');
        return [];
      }

      final List<Future<CartItem>> futureCartItems = itemsJson.map((item) async {
        final int productId = item['product_id'];
        final int quantity = item['quantity'];
        print('CartService: Fetching product details for productId: $productId');

        try {
          final Product product = await apiService.getProductById(productId);
          print('CartService: Successfully fetched product: ${product.name}');
          return CartItem(
            id: product.id,
            name: product.name,
            price: product.price,
            quantity: quantity,
          );
        } catch (e) {
          print('CartService: Failed to fetch product $productId. Error: $e');
          // Decide how to handle this: either return a placeholder, skip the item, or re-throw.
          // For now, we'll return a CartItem with partial info or skip it.
          // Let's return a CartItem with error state for debugging
          return CartItem(
            id: productId, // Use product ID as item ID
            name: 'Error: Product $productId not found',
            price: 0.0,
            quantity: quantity,
          );
        }
      }).toList();

      final result = await Future.wait(futureCartItems);
      print('CartService: getCartItems finished with ${result.length} items.');
      return result;
    } else {
      throw Exception(
        'Gagal memuat keranjang (Status: ${response.statusCode}), Body: ${response.body}',
      );
    }
  }

  Future<void> addToCart(int userId, int productId, int quantity) async {
    print('CartService: Attempting to add productId: $productId to cart for userId: $userId');
    final response = await http.post(
      Uri.parse('$baseUrl/cart'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, dynamic>{
        'user_id': userId,
        'product_id': productId,
        'quantity': quantity,
      }),
    );

    print('CartService: addToCart Status: ${response.statusCode}');
    print('CartService: addToCart Body: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to add product to cart (Status: ${response.statusCode}), Body: ${response.body}',
      );
    }
    notifyListeners();
    print('CartService: addToCart successful. Listeners notified.');
  }

  Future<void> updateCartItem(int userId, int productId, int quantity) async {
    print('CartService: Attempting to update productId: $productId to quantity: $quantity for userId: $userId');
    final response = await http.put(
      Uri.parse('$baseUrl/cart/$userId'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, dynamic>{
        'product_id': productId,
        'quantity': quantity,
      }),
    );

    print('CartService: updateCartItem Status: ${response.statusCode}');
    print('CartService: updateCartItem Body: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Failed to update cart (Status: ${response.statusCode}), Body: ${response.body}');
    }
    notifyListeners();
    print('CartService: updateCartItem successful. Listeners notified.');
  }

  Future<void> removeCartItem(int userId, int productId) async {
    print('CartService: Attempting to remove productId: $productId for userId: $userId');
    final response = await http.delete(
      Uri.parse('$baseUrl/cart/$userId/item/$productId'),
    );

    print('CartService: removeCartItem Status: ${response.statusCode}');
    print('CartService: removeCartItem Body: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to remove item from cart (Status: ${response.statusCode}), Body: ${response.body}',
      );
    }
    notifyListeners();
    print('CartService: removeCartItem successful. Listeners notified.');
  }
}
