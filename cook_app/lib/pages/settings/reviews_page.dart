import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:timeago/timeago.dart'
    as timeago; // Need to add timeago dependency
import '../../models/cook_user_model.dart';
import '../../services/firestore_service.dart';

// 4e. Customer Reviews Page
class ReviewsPage extends StatelessWidget {
  const ReviewsPage({super.key});

  // Define theme colors
  static const mochaColor = Color(0xFF4E342E);
  static const beigeColor = Color(0xFFF5F5DC);
  static const accentColor = Color(0xFF8D6E63);
  static const starColor = Color(0xFFFFB300);

  // Helper function to calculate rating breakdown from list of reviews
  Map<int, double> _getRatingBreakdown(List<CustomerReview> reviews) {
    if (reviews.isEmpty) return {5: 0.0, 4: 0.0, 3: 0.0, 2: 0.0, 1: 0.0};

    final Map<int, int> counts = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    final int total = reviews.length;

    for (var review in reviews) {
      // Ensure rating is between 1 and 5
      final rating = review.rating.clamp(1, 5);
      counts[rating] = counts[rating]! + 1;
    }

    final Map<int, double> percentages = {};
    for (int star in [5, 4, 3, 2, 1]) {
      percentages[star] = (counts[star] ?? 0) / total;
    }
    return percentages;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beigeColor,
      appBar: AppBar(
        title: const Text(
          'Customer Reviews',
          style: TextStyle(color: mochaColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: mochaColor),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        // Stream 1: Fetch Cook's profile for average rating/count
        stream: FirestoreService.instance.getCookProfileStream(),
        builder: (context, cookSnapshot) {
          final CookUser? cookUser;

          if (cookSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: mochaColor),
            );
          }

          if (cookSnapshot.hasData && cookSnapshot.data!.exists) {
            cookUser = CookUser.fromMap(
              cookSnapshot.data!.data() as Map<String, dynamic>,
              cookSnapshot.data!.id,
            );
          } else {
            cookUser = null;
          }

          // Stream 2: Fetch actual reviews list
          return StreamBuilder<QuerySnapshot>(
            stream: FirestoreService.instance.getReviewsStream(),
            builder: (context, reviewSnapshot) {
              if (reviewSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: mochaColor),
                );
              }

              if (reviewSnapshot.hasError) {
                return Center(
                  child: Text(
                    'Error loading reviews: ${reviewSnapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: mochaColor),
                  ),
                );
              }

              final reviews = reviewSnapshot.data!.docs
                  .map(
                    (doc) => CustomerReview.fromMap(
                      doc.data() as Map<String, dynamic>,
                    ),
                  )
                  .toList();

              final breakdown = _getRatingBreakdown(reviews);

              // Calculate average rating dynamically
              double averageRating = 0.0;
              if (reviews.isNotEmpty) {
                final totalRating =
                    reviews.fold(0, (sum, review) => sum + review.rating);
                averageRating = totalRating / reviews.length;
              }

              return Column(
                children: [
                  // Summary Header with Dynamic Breakdown and Average
                  _buildSummaryHeader(context, cookUser, breakdown,
                      averageRating, reviews.length),
                  const Divider(height: 1, color: accentColor),

                  Expanded(
                    child: reviews.isEmpty
                        ? const Center(
                            child: Text(
                              'No reviews yet! Time to get cooking!',
                              style:
                                  TextStyle(color: accentColor, fontSize: 16),
                            ),
                          )
                        : _ReviewList(
                            reviews: reviews,
                            cookUser: cookUser,
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSummaryHeader(
      BuildContext context,
      CookUser? cookUser,
      Map<int, double> breakdown,
      double averageRating,
      int reviewCount) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Average Rating Score
          Column(
            children: [
              Text(
                averageRating.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: mochaColor,
                ),
              ),
              Text(
                'Average Rating',
                style: TextStyle(
                  color: accentColor,
                  fontWeight: FontWeight.bold,
                  fontSize: reviewCount == 0 ? 12 : 14,
                ),
              ),
              Text(
                'based on $reviewCount reviews',
                style: const TextStyle(color: accentColor, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(width: 32),
          // Rating Bar Breakdown (Dynamic)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _RatingBar(
                  stars: 5, percentage: breakdown[5]!, color: mochaColor),
              _RatingBar(
                  stars: 4, percentage: breakdown[4]!, color: mochaColor),
              _RatingBar(
                  stars: 3, percentage: breakdown[3]!, color: mochaColor),
              _RatingBar(
                  stars: 2, percentage: breakdown[2]!, color: mochaColor),
              _RatingBar(
                  stars: 1, percentage: breakdown[1]!, color: mochaColor),
            ],
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// HELPER WIDGETS
// -----------------------------------------------------------------------------

class _ReviewList extends StatelessWidget {
  final List<CustomerReview> reviews;
  final CookUser? cookUser;

  const _ReviewList({
    required this.reviews,
    this.cookUser,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: reviews.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final review = reviews[index];
        return _ReviewCard(review: review);
      },
    );
  }
}

class _RatingBar extends StatelessWidget {
  final int stars;
  final double percentage;
  final Color color;

  const _RatingBar({
    required this.stars,
    required this.percentage,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Text(
            '$stars',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 12,
            ),
          ),
          const Icon(
            Icons.star_rounded,
            size: 12,
            color: ReviewsPage.starColor,
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 100,
            height: 6,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: percentage.clamp(
                  0.0,
                  1.0,
                ), // Ensure value is between 0 and 1
                backgroundColor: color.withOpacity(0.1),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final CustomerReview review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    // Format date using timeago package (assumes timeago is installed)
    final timeAgo = timeago.format(review.date);
    final isFiveStars = review.rating == 5;

    return Card(
      elevation: 0,
      color: Colors.white.withOpacity(0.6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: ReviewsPage.mochaColor.withOpacity(0.1),
                      child: Text(
                        review.customerName[0],
                        style: const TextStyle(
                          color: ReviewsPage.mochaColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          review.customerName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: ReviewsPage.mochaColor,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          timeAgo,
                          style: const TextStyle(
                            color: ReviewsPage.accentColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isFiveStars
                        ? const Color(0xFFE8F5E9)
                        : const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isFiveStars
                          ? Colors.green.withOpacity(0.3)
                          : ReviewsPage.starColor.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        review.rating.toString(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: isFiveStars
                              ? Colors.green.shade700
                              : ReviewsPage.starColor,
                        ),
                      ),
                      Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: isFiveStars
                            ? Colors.green
                            : ReviewsPage.starColor,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              review.comment,
              style: const TextStyle(
                color: Color(0xFF5D4037),
                height: 1.4,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 16),
            // Reply Button
            InkWell(
              onTap: () {
                // Placeholder action for replying
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Replying to ${review.customerName} is not yet implemented.',
                    ),
                    backgroundColor: ReviewsPage.mochaColor,
                  ),
                );
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(
                    Icons.reply_rounded,
                    size: 18,
                    color: ReviewsPage.accentColor,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Reply to Review',
                    style: TextStyle(
                      color: ReviewsPage.accentColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
