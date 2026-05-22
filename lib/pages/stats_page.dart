import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../repositories/user_repository.dart';
import '../providers/library_provider.dart';
import '../providers/book_provider.dart';

class StatsPage extends ConsumerStatefulWidget {
  const StatsPage({super.key});

  @override
  ConsumerState<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends ConsumerState<StatsPage> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  int _completedCount = 0;
  int _totalPagesRead = 0;
  String _favoriteGenre = 'N/A';
  int _libraryCount = 0;
  int _favoriteCount = 0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _loadStats();
  }

  Future<void> _loadStats() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    final userRepo = ref.read(userRepositoryProvider);
    final completedIds = await userRepo.fetchCompletedBooks(userId);
    final allProgress = await userRepo.fetchAllProgress(userId);

    // Calculate total pages from progress data
    int totalPages = 0;
    for (var entry in allProgress.entries) {
      totalPages += (entry.value as int? ?? 0);
    }

    // Get favorite genre from library
    final userData = ref.read(userDataProvider);
    final booksAsync = ref.read(booksProvider);
    String topGenre = 'N/A';

    booksAsync.whenData((booksByCategory) {
      List<Map<String, dynamic>> allBooks = [];
      for (var list in booksByCategory.values) {
        allBooks.addAll(list);
      }

      Map<String, int> genreCount = {};
      for (var book in allBooks) {
        final bookId = book['bookId']?.toString();
        if (bookId != null && userData.library.contains(bookId)) {
          final cat = book['category']?.toString() ?? 'Other';
          genreCount[cat] = (genreCount[cat] ?? 0) + 1;
        }
      }
      if (genreCount.isNotEmpty) {
        final sorted = genreCount.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
        topGenre = sorted.first.key;
      }
    });

    if (mounted) {
      setState(() {
        _completedCount = completedIds.length;
        _totalPagesRead = totalPages;
        _favoriteGenre = topGenre;
        _libraryCount = userData.library.length;
        _favoriteCount = userData.favorites.length;
      });
      _animController.forward();
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtextColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Reading Stats', style: TextStyle(color: textColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Cards Row
            Row(
              children: [
                Expanded(child: _buildStatCard(
                  context, LucideIcons.bookOpenCheck, 'Completed',
                  _completedCount.toString(), primaryColor, textColor, subtextColor,
                )),
                const SizedBox(width: 16),
                Expanded(child: _buildStatCard(
                  context, LucideIcons.fileText, 'Pages Read',
                  _totalPagesRead.toString(), Colors.amber, textColor, subtextColor,
                )),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildStatCard(
                  context, LucideIcons.library, 'In Library',
                  _libraryCount.toString(), Colors.blue, textColor, subtextColor,
                )),
                const SizedBox(width: 16),
                Expanded(child: _buildStatCard(
                  context, LucideIcons.heart, 'Favorites',
                  _favoriteCount.toString(), Theme.of(context).colorScheme.secondary, textColor, subtextColor,
                )),
              ],
            ),

            const SizedBox(height: 32),

            // Favorite Genre
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isDark ? Colors.white.withAlpha(13) : Colors.black.withAlpha(13)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: primaryColor.withAlpha(26),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(LucideIcons.sparkles, color: primaryColor, size: 28),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Favorite Genre', style: TextStyle(color: subtextColor, fontSize: 14)),
                        const SizedBox(height: 4),
                        Text(_favoriteGenre, style: TextStyle(color: textColor, fontSize: 22, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Reading Progress Bar
            Text('Reading Progress', style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildProgressItem(context, 'Books Completed', _completedCount, _libraryCount > 0 ? _libraryCount : 1, primaryColor, textColor, subtextColor),
            const SizedBox(height: 16),
            _buildProgressItem(context, 'Library Filled', _libraryCount, 50, Colors.blue, textColor, subtextColor),
            const SizedBox(height: 16),
            _buildProgressItem(context, 'Wishlist', _favoriteCount, 30, Theme.of(context).colorScheme.secondary, textColor, subtextColor),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, IconData icon, String label, String value, Color color, Color textColor, Color subtextColor) {
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, child) {
        return Opacity(
          opacity: _animController.value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - _animController.value)),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white.withAlpha(13) : Colors.black.withAlpha(13)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withAlpha(26), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 16),
            Text(value, style: TextStyle(color: textColor, fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: subtextColor, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressItem(BuildContext context, String label, int current, int total, Color color, Color textColor, Color subtextColor) {
    final progress = total > 0 ? (current / total).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: textColor, fontSize: 15)),
            Text('$current / $total', style: TextStyle(color: subtextColor, fontSize: 13)),
          ],
        ),
        const SizedBox(height: 8),
        AnimatedBuilder(
          animation: _animController,
          builder: (context, _) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress * _animController.value,
                backgroundColor: color.withAlpha(26),
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 10,
              ),
            );
          },
        ),
      ],
    );
  }
}
