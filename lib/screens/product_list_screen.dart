import 'package:ecommerce_flutter/user/screens/login_screen.dart';
import 'package:ecommerce_flutter/user/screens/user_list_screen.dart';
import 'package:ecommerce_flutter/user/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import 'add_edit_product_screen.dart';
import 'product_detail_screen.dart';
import 'cart_screen.dart';
import 'all_reviews_screen.dart'; // Import AllReviewsScreen

class ProductListScreen extends StatefulWidget {
  @override
  _ProductListScreenState createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late Future<List<Product>> futureProducts;
  final ApiService apiService = ApiService();
  AuthService? authService;
  int _currentIndex = 0; // New: To control BottomNavigationBar selection

  @override
  void initState() {
    super.initState();
    _refreshProducts();
    authService = Provider.of<AuthService>(context, listen: false);
  }

  Future<void> _refreshProducts() async {
    setState(() {
      futureProducts = apiService.getProducts();
    });
  }

  void _navigateToAddEditScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditProductScreen()),
    );

    if (result == true) {
      _refreshProducts();
    }
  }

  // New: Method to handle tab changes
  void onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = authService?.user;

    // Determine the actual children based on user role if necessary
    List<Widget> actualChildren;
    List<BottomNavigationBarItem> bottomNavBarItems;

    if (user != null && user.role == 'admin') {
      bottomNavBarItems = [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.reviews), label: 'Reviews'),
        BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Users'),
      ];
      actualChildren = [
        _buildProductListBody(), // Current ProductListScreen body
        AllReviewsScreen(),
        UserListScreen(),
      ];
    } else {
      bottomNavBarItems = [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_cart_outlined),
          label: 'Cart',
        ),
        BottomNavigationBarItem(icon: Icon(Icons.reviews), label: 'Reviews'),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Profile',
        ), // Placeholder
      ];
      actualChildren = [
        _buildProductListBody(), // Current ProductListScreen body
        CartScreen(),
        AllReviewsScreen(),
        Text('User Profile Content'), // Placeholder for user profile
      ];
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentIndex == 0
              ? 'E-Commerce'
              : bottomNavBarItems[_currentIndex].label!,
        ), // Dynamically change title
        centerTitle: true,
        actions: [
          // Simplified AppBar actions - keeping only logout here for now as an example,
          // but it could be moved to a profile screen.
          // For now, removing all navigation buttons from AppBar.
          if (user != null)
            IconButton(
              icon: Icon(Icons.logout),
              onPressed: () {
                Provider.of<AuthService>(context, listen: false).logout();
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => LoginScreen()),
                );
              },
            ),
        ],
      ),
      body: IndexedStack(
        // Use IndexedStack to preserve state of tabs
        index: _currentIndex,
        children: actualChildren,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: onTabTapped,
        type: BottomNavigationBarType.fixed, // or .shifting
        items: bottomNavBarItems,
      ),
      floatingActionButton:
          user?.role == 'admin' &&
                  _currentIndex ==
                      0 // Show FAB only on Home tab for admin
              ? FloatingActionButton(
                onPressed: _navigateToAddEditScreen,
                child: Icon(Icons.add),
                tooltip: 'Add Product',
              )
              : null,
    );
  }

  // New: Extract the current ProductListScreen body into a separate method
  Widget _buildProductListBody() {
    // This is the content that was previously directly in the Scaffold's body
    return RefreshIndicator(
      onRefresh: _refreshProducts,
      color: Theme.of(context).primaryColor,
      child: FutureBuilder<List<Product>>(
        future: futureProducts,
        builder: (context, snapshot) {
          // ... existing FutureBuilder logic ...
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No products found'));
          } else {
            return GridView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: snapshot.data!.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.75,
              ),
              itemBuilder: (context, index) {
                Product product = snapshot.data![index];
                return Card(
                  elevation: 4, // Added elevation
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ), // Added rounded corners
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    // Keep InkWell for product detail navigation
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) =>
                                  ProductDetailScreen(productId: product.id),
                        ),
                      );
                      if (result == true) {
                        _refreshProducts();
                      }
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Container(
                            color:
                                Colors
                                    .grey[200], // Changed background for placeholder
                            child: Center(
                              child: Icon(
                                Icons.image_outlined,
                                size: 60, // Increased size
                                color: Colors.grey[600], // Changed color
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Rp${product.price.toStringAsFixed(2)}',
                                style: Theme.of(
                                  context,
                                ).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).primaryColor,
                                ), // Emphasized price
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}
