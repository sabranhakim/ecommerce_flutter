import 'package:ecommerce_flutter/screens/all_reviews_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Import provider
import '../models/product.dart';
import '../models/review.dart';
import '../services/api_service.dart';
import '../services/review_service.dart';
import 'package:ecommerce_flutter/user/services/auth_service.dart'; // Import AuthService
import 'package:ecommerce_flutter/user/models/user.dart'; // Import User model
import 'add_edit_product_screen.dart';
import 'add_review_screen.dart';
import 'edit_review_screen.dart';
import '../services/cart_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;

  const ProductDetailScreen({Key? key, required this.productId})
      : super(key: key);

  @override
  _ProductDetailScreenState createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Future<Product> futureProduct;
  final ApiService apiService = ApiService();
  final ReviewService reviewService = ReviewService();
  bool _productWasEdited = false;
  // AuthService? authService; // Declared here - removed as it will be accessed via Provider.of

  List<Review> _reviews = [];
  bool _isLoadingReviews = true;
  String? _reviewsError;

  @override
  void initState() {
    super.initState();
    _refreshProduct();
    _fetchReviews();
    // authService = Provider.of<AuthService>(
    //   context,
    //   listen: false,
    // ); // Initialized here - removed as it will be accessed via Provider.of
  }

  Future<void> _fetchReviews() async {
    setState(() {
      _isLoadingReviews = true;
      _reviewsError = null;
    });
    try {
      final reviews = await reviewService.getReviewsForProduct(
        widget.productId,
      );
      setState(() {
        _reviews = reviews;
        _isLoadingReviews = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingReviews = false;
        _reviewsError = 'Failed to load reviews: $e';
      });
    }
  }

  Future<void> _refreshProduct() async {
    setState(() {
      futureProduct = apiService.getProductById(widget.productId);
    });
  }

  void _navigateToEditScreen(Product product) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditProductScreen(product: product),
      ),
    );

    if (result == true) {
      _productWasEdited = true;
      _refreshProduct();
    }
  }

  void _navigateToAddReviewScreen(int productId) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddReviewScreen(productId: productId),
      ),
    );

    if (result == true) {
      _fetchReviews(); // Refresh reviews after adding a new one
    }
  }

  Future<void> _deleteProduct(BuildContext context, int id) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Product'),
          content: const Text('Are you sure you want to delete this product?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            TextButton(
              child: Text(
                'Delete',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onPressed: () async {
                try {
                  await apiService.deleteProduct(id);
                  Navigator.of(dialogContext).pop(); // Close dialog
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Product deleted successfully!'),
                      ),
                    );
                    Navigator.of(context).pop(true); // Go back to list
                  }
                } catch (e) {
                  Navigator.of(dialogContext).pop(); // Close dialog
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to delete product: $e')),
                    );
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Access AuthService here with listen: true to rebuild when user changes
    final authService = Provider.of<AuthService>(context);
    final currentUser = authService.user;

    return PopScope(
      canPop: !_productWasEdited,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pop(context, _productWasEdited);
      },
      child: Scaffold(
        body: FutureBuilder<Product>(
          future: futureProduct,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (!snapshot.hasData) {
              return const Center(child: Text('Product not found'));
            } else {
              Product product = snapshot.data!;
              return CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: 300.0,
                    pinned: true,
                    leading: BackButton(
                      onPressed: () => Navigator.pop(context, _productWasEdited),
                    ),
                    actions: [
                      if (currentUser?.role == 'admin') // Use currentUser here
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _navigateToEditScreen(product),
                        ),
                      if (currentUser?.role == 'admin') // Use currentUser here
                        IconButton(
                          icon: const Icon(Icons.delete_outlined),
                          onPressed: () => _deleteProduct(context, product.id),
                        ),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      title: Text(
                        product.name,
                        style: Theme.of(
                          context,
                        ).textTheme.titleLarge?.copyWith(color: Colors.white),
                      ),
                      background: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Theme.of(context).primaryColor.withOpacity(0.8),
                              Theme.of(
                                context,
                              ).colorScheme.secondary.withOpacity(0.8),
                            ],
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.image_outlined,
                            size: 100, // Larger icon
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ),
                      titlePadding: const EdgeInsets.only(left: 56, bottom: 16),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            style: Theme.of(
                              context,
                            ).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ), // Bold title
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Rp${product.price.toStringAsFixed(2)}',
                            style: Theme.of(
                              context,
                            ).textTheme.headlineSmall?.copyWith(
                                  color: Theme.of(context).primaryColor,
                                  fontWeight: FontWeight.bold,
                                ), // Emphasized price
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Description',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            product.description,
                            style: Theme.of(
                              context,
                            ).textTheme.bodyLarge?.copyWith(height: 1.6),
                          ),
                          const SizedBox(height: 24),
                          const Divider(),
                          const SizedBox(height: 16),
                          _buildReviewsSection(context, product.id),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }
          },
        ),
        bottomNavigationBar: FutureBuilder<Product>(
          future: futureProduct,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              // Pass currentUser to _buildAddToCartButton
              return _buildAddToCartButton(context, snapshot.data!, currentUser);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildReviewsSection(BuildContext context, int productId) {
    final currentUser = Provider.of<AuthService>(context).user; // Access currentUser here

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Reviews', style: Theme.of(context).textTheme.titleLarge),
            if (_reviews.isNotEmpty)
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AllReviewsScreen(productId: productId),
                  ),
                ),
                child: const Text('See All'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (_isLoadingReviews)
          const Center(child: CircularProgressIndicator())
        else if (_reviewsError != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Center(
              child: Column(
                children: [
                  Text(
                    _reviewsError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _fetchReviews,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          )
        else if (_reviews.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20.0),
            child: Center(child: Text('No reviews yet. Be the first!')),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _reviews.length > 3 ? 3 : _reviews.length, // Show max 3
            itemBuilder: (context, index) {
              final review = _reviews[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  title: Row(
                    children: [
                      ...List.generate(5, (starIndex) {
                        return Icon(
                          starIndex < review.rating
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                          size: 20,
                        );
                      }),
                      // Removed Edit/Delete buttons as they are now on AllReviewsScreen
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(review.review),
                  ),
                ),
              );
            },
          ),
        const SizedBox(height: 20),
        if (currentUser?.role == 'customer')
          Center(
            child: ElevatedButton(
              onPressed: () => _navigateToAddReviewScreen(productId),
              child: const Text('Add Your Review'),
            ),
          ),
      ],
    );
  }

  Widget _buildAddToCartButton(BuildContext context, Product product, User? currentUser) {
    final cartService = Provider.of<CartService>(context, listen: false);
    // final currentUser = authService?.user; // Removed: currentUser is now passed as a parameter

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
      child: ElevatedButton(
        onPressed: currentUser == null
            ? null
            : () async {
                try {
                  print('Attempting to add ${product.name} to cart for userId: ${currentUser.id}...');
                  await cartService.addToCart(
                    int.parse(currentUser.id), // Use passed currentUser
                    product.id, // ✅ INT product_id
                    1, // qty
                  );

                  if (!mounted) return;
                  print('Add to cart successful for ${product.name}. Showing SnackBar.');

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${product.name} added to cart'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;
                  print('Add to cart failed for ${product.name}. Error: $e');

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to add to cart: $e'),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
              },
        child: const Text('Add to Cart'),
      ),
    );
  }
}
