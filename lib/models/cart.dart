class CartItem {
  final int id;
  final String name;
  final int quantity;
  final double price;

  CartItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.price,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final product = json['product'];

    return CartItem(
      id: product['id'],
      name: product['name'],
      price: double.parse(product['price'].toString()),
      quantity: json['quantity'],
    );
  }
}
