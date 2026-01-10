import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/review.dart';
import '../services/review_service.dart';
import '../user/services/auth_service.dart';
import 'add_review_screen.dart';
import 'edit_review_screen.dart';

class AllReviewsScreen extends StatefulWidget {
  final int? productId;

  const AllReviewsScreen({super.key, this.productId});

  @override
  State<AllReviewsScreen> createState() => _AllReviewsScreenState();
}

class _AllReviewsScreenState extends State<AllReviewsScreen> {
  final ReviewService _reviewService = ReviewService();
  late Future<List<Review>> _reviewsFuture;
  late AuthService _authService;

  @override
  void initState() {
    super.initState();
    _authService = Provider.of<AuthService>(context, listen: false);
    _reviewsFuture = _reviewService.getReviews();
  }

  Future<void> _refreshReviews() async {
    setState(() {
      _reviewsFuture = _reviewService.getReviews();
    });
  }

  Future<void> _deleteReview(BuildContext context, Review review) async {
    final currentUser = _authService.user;

    if (currentUser == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User not logged in')));
      return;
    }

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => AlertDialog(
            title: const Text('Delete Review'),
            content: const Text('Are you sure?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () async {
                  try {
                    await _reviewService.deleteReview(
                      review.id,
                       int.parse(currentUser.id), // ✅ INI YANG BENAR
                    );

                    if (!mounted) return;

                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Review deleted')),
                    );

                    _refreshReviews();
                  } catch (e) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(e.toString())));
                  }
                },
                child: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );
  }



  @override
  Widget build(BuildContext context) {
    final currentUser = _authService.user;

    return Scaffold(
      body: FutureBuilder<List<Review>>(
        future: _reviewsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No reviews'));
          }

          final reviews = snapshot.data!;
          return ListView.builder(
            itemCount: reviews.length,
            itemBuilder: (_, i) {
              final review = reviews[i];
              final isOwner =
                  currentUser != null && currentUser.id == review.userId;

              return Card(
                margin: const EdgeInsets.all(12),
                child: ListTile(
                  title: Text(review.review),
                  subtitle: Text('Rating: ${review.rating}'),
                  trailing:
                      isOwner
                          ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.blue,
                                ),
                                onPressed: () async {
                                  final res = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) =>
                                              EditReviewScreen(review: review),
                                    ),
                                  );
                                  if (res == true) _refreshReviews();
                                },
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => _deleteReview(context, review),
                              ),
                            ],
                          )
                          : null,
                ),
              );
            },
          );
        },
      ),
      floatingActionButton:
          widget.productId != null && currentUser?.role == 'customer'
              ? FloatingActionButton(
                child: const Icon(Icons.add),
                onPressed: () async {
                  final res = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => AddReviewScreen(productId: widget.productId!),
                    ),
                  );
                  if (res == true) _refreshReviews();
                },
              )
              : null,
    );
  }
}
