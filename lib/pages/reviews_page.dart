import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../repositories/review_repository.dart';
import '../providers/review_provider.dart';

class ReviewsPage extends ConsumerStatefulWidget {
  final String bookId;
  final String bookTitle;

  const ReviewsPage({super.key, required this.bookId, required this.bookTitle});

  @override
  ConsumerState<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends ConsumerState<ReviewsPage> {
  @override
  Widget build(BuildContext context) {
    final reviewsAsync = ref.watch(reviewsProvider(widget.bookId));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtextColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Reviews', style: TextStyle(color: textColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showWriteReviewSheet(context),
        icon: const Icon(LucideIcons.edit, size: 20),
        label: const Text('Write Review'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: isDark ? Colors.black : Colors.white,
      ),
      body: reviewsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e', style: TextStyle(color: textColor))),
        data: (reviews) {
          if (reviews.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.messageSquare, size: 64, color: subtextColor.withAlpha(80)),
                  const SizedBox(height: 24),
                  Text('No reviews yet', style: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Text('Be the first to review this book!', style: TextStyle(color: subtextColor, fontSize: 15)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: reviews.length,
            itemBuilder: (context, index) {
              final review = reviews[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? Colors.white.withAlpha(13) : Colors.black.withAlpha(13)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: Theme.of(context).primaryColor.withAlpha(51),
                          child: Text(
                            review.userName.isNotEmpty ? review.userName[0].toUpperCase() : '?',
                            style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(review.userName, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 15)),
                              const SizedBox(height: 2),
                              Text(_formatDate(review.createdAt), style: TextStyle(color: subtextColor, fontSize: 12)),
                            ],
                          ),
                        ),
                        Row(
                          children: List.generate(5, (i) => Icon(
                            i < review.rating.round() ? LucideIcons.star : LucideIcons.star,
                            size: 16,
                            color: i < review.rating.round() ? Colors.amber : subtextColor.withAlpha(60),
                          )),
                        ),
                      ],
                    ),
                    if (review.text.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(review.text, style: TextStyle(color: textColor, fontSize: 14, height: 1.6)),
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    } catch (_) {
      return isoDate;
    }
  }

  void _showWriteReviewSheet(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    double selectedRating = 5.0;
    final textController = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Write a Review', style: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.bold)),
                    IconButton(icon: Icon(LucideIcons.x, color: textColor), onPressed: () => Navigator.pop(context)),
                  ],
                ),
                const SizedBox(height: 24),

                // Star rating
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(5, (i) => GestureDetector(
                      onTap: () => setModalState(() => selectedRating = (i + 1).toDouble()),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          LucideIcons.star,
                          size: 36,
                          color: i < selectedRating.round() ? Colors.amber : Colors.grey,
                        ),
                      ),
                    )),
                  ),
                ),
                const SizedBox(height: 8),
                Center(child: Text(_ratingLabel(selectedRating), style: TextStyle(color: Colors.amber, fontSize: 14, fontWeight: FontWeight.w600))),

                const SizedBox(height: 24),
                TextField(
                  controller: textController,
                  maxLines: 4,
                  style: TextStyle(color: textColor),
                  decoration: InputDecoration(
                    hintText: 'Share your thoughts about this book... (optional)',
                    hintStyle: TextStyle(color: Colors.grey[500]),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () async {
                      final repo = ref.read(reviewRepositoryProvider);
                      await repo.submitReview(
                        bookId: widget.bookId,
                        userId: user.uid,
                        userName: user.displayName ?? 'Anonymous',
                        rating: selectedRating,
                        text: textController.text.trim(),
                      );
                      ref.invalidate(reviewsProvider(widget.bookId));
                      ref.invalidate(averageRatingProvider(widget.bookId));
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: const Text('Submit Review', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _ratingLabel(double rating) {
    if (rating >= 5) return 'Amazing!';
    if (rating >= 4) return 'Great';
    if (rating >= 3) return 'Good';
    if (rating >= 2) return 'Fair';
    return 'Poor';
  }
}
