import 'package:flutter/material.dart';
import '../models/review.dart';
import '../services/review_service.dart';
import 'add_review_screen.dart'; // Will create this next

class AllReviewsScreen extends StatefulWidget {
  const AllReviewsScreen({Key? key}) : super(key: key);

  @override
  _AllReviewsScreenState createState() => _AllReviewsScreenState();
}

class _AllReviewsScreenState extends State<AllReviewsScreen> {
  final ReviewService _reviewService = ReviewService();
  late Future<List<Review>> _allReviews;

  @override
  void initState() {
    super.initState();
    _loadAllReviews();
  }

  void _loadAllReviews() {
    setState(() {
      _allReviews = _reviewService.getReviews();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Reviews'),
      ),
      body: FutureBuilder<List<Review>>(
        future: _allReviews,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
                child: Text('No reviews available.',
                    style: TextStyle(fontSize: 16, color: Colors.grey)));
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
                      horizontal: 16.0, vertical: 8.0),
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
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        'Product ID: ${review.productId}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddReviewScreen()),
          );
          if (result == true) {
            _loadAllReviews(); // Refresh reviews if a new one was added
          }
        },
        child: const Icon(Icons.add),
        tooltip: 'Add New Review',
      ),
    );
  }

  void _showReviewDetailDialog(BuildContext context, Review review) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Text('Review Details (ID: ${review.id})'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Product ID: ${review.productId}',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 10),
                Text(review.review,
                    style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text('Rating: ',
                        style: Theme.of(context).textTheme.titleSmall),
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
