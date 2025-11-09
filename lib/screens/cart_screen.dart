import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../models/product.dart';

class CartScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Your Cart'),
      ),
      body: cart.items.isEmpty
          ? Center(
              child: Text('Your cart is empty.', style: theme.textTheme.titleMedium),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.all(16),
                    itemCount: cart.items.length,
                    itemBuilder: (ctx, i) {
                      Product product = cart.items.values.toList()[i];
                      return ListTile(
                        title: Text(product.name, style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
                        trailing: IconButton(
                          icon: Icon(Icons.delete_outline, color: Colors.redAccent),
                          onPressed: () {
                            cart.removeItem(product.id);
                          },
                        ),
                      );
                    },
                    separatorBuilder: (ctx, i) => Divider(),
                  ),
                ),
                _buildTotalSection(context, cart, theme),
              ],
            ),
    );
  }

  Widget _buildTotalSection(BuildContext context, CartProvider cart, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: theme.textTheme.titleLarge?.copyWith(color: Colors.black)),
              Text(
                '\$${cart.totalPrice.toStringAsFixed(2)}',
                style: theme.textTheme.titleLarge?.copyWith(color: Colors.black),
              ),
            ],
          ),
          SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // Checkout logic
              },
              child: Text('Checkout', style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
          ),
          SizedBox(height: 8),
          TextButton(
            onPressed: () {
              cart.clear();
            },
            child: Text('Clear Cart', style: TextStyle(color: Colors.redAccent)),
          )
        ],
      ),
    );
  }
}
