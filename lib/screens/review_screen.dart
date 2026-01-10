import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Import Provider
import '../models/review.dart';
import '../services/review_service.dart';
import 'package:ecommerce_flutter/user/services/auth_service.dart'; // Import AuthService

class ReviewScreen extends StatefulWidget {
  final int productId;

  const ReviewScreen({Key? key, required this.productId}) : super(key: key);

  @override
  _ReviewScreenState createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final ReviewService _reviewService = ReviewService();
  AuthService? _authService; // Declare AuthService
  late Future<List<Review>> _reviews;

  @override
  void initState() {
    super.initState();
    _authService = Provider.of<AuthService>(
      context,
      listen: false,
    ); // Initialize AuthService
    _loadReviews();
  }

  void _loadReviews() {
    setState(() {
      _reviews = _reviewService.getReviewsForProduct(widget.productId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Reviews for Product ${widget.productId}')),
      body: FutureBuilder<List<Review>>(
        future: _reviews,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'No reviews yet.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final reviews = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            itemCount: reviews.length,
            itemBuilder: (context, index) {
              final review = reviews[index];
              return InkWell(
                onTap: () => _showReviewDetailDialog(context, review),
                child: Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16.0),
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      child: Text(
                        review.rating.toString(),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(
                      review.review,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (i) {
                        return Icon(
                          i < review.rating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 16,
                        );
                      }),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton:
          _authService?.user?.role == 'customer'
              ? FloatingActionButton(
                onPressed: () => _showAddReviewDialog(context),
                child: const Icon(Icons.add),
                tooltip: 'Add Review',
              )
              : null,
    );
  }

  void _showAddReviewDialog(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final _reviewController = TextEditingController();
    int _rating = 3; // Default rating

    final inputDecoration = InputDecoration(
      filled: true,
      fillColor: Colors.grey[100],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Theme.of(context).primaryColor),
      ),
      labelStyle: TextStyle(color: Colors.grey[700]),
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Text('Add a New Review'),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextFormField(
                  controller: _reviewController,
                  decoration: inputDecoration.copyWith(
                    labelText: 'Review',
                    hintText: 'Write your review here',
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter some text';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                StatefulBuilder(
                  builder: (BuildContext context, StateSetter setState) {
                    return DropdownButtonFormField<int>(
                      value: _rating,
                      decoration: inputDecoration.copyWith(labelText: 'Rating'),
                      items:
                          [1, 2, 3, 4, 5].map((rating) {
                            return DropdownMenuItem<int>(
                              value: rating,
                              child: Text('$rating Star(s)'),
                            );
                          }).toList(),
                      onChanged: (newValue) {
                        setState(() {
                          _rating = newValue!;
                        });
                      },
                    );
                  },
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              child: const Text('Submit'),
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  if (_authService?.user?.id == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('User not logged in. Cannot add review.'),
                      ),
                    );
                    Navigator.of(context).pop();
                    return;
                  }
                  _reviewService
                      .createReview(
                        productId: widget.productId,
                        review: _reviewController.text,
                        rating: _rating,
                        userId: int.parse(_authService!.user!.id),
                      )
                      .then((_) {
                        Navigator.of(context).pop();
                        _loadReviews(); // Refresh the list
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Review added successfully!'),
                          ),
                        );
                      })
                      .catchError((error) {
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Failed to add review: $error'),
                          ),
                        );
                      });
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _showReviewDetailDialog(BuildContext context, Review review) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text('Review Details (ID: ${review.id})'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(
                  'Product ID: ${review.productId}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  review.review,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      'Rating: ',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    ...List.generate(5, (i) {
                      return Icon(
                        i < review.rating ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 20,
                      );
                    }),
                  ],
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Close'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
