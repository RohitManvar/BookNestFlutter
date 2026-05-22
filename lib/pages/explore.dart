import 'dart:ui';
import 'package:booknest/pages/search.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/book_provider.dart';
import '../providers/recommendation_provider.dart';
import 'details.dart';

class ExplorePage extends ConsumerWidget {
  const ExplorePage({super.key});

  Future<void> _openBookDetail(BuildContext context, Map<String, dynamic> bookData) async {
    String bookId = bookData['id'] ?? bookData['bookId'];
    Navigator.push(context, MaterialPageRoute(
      builder: (context) => BookDetailPage(bookId: bookId, bookData: bookData),
    ));
  }

  Widget _buildShimmerLoading(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Theme.of(context).colorScheme.surface,
      highlightColor: Theme.of(context).colorScheme.surface.withOpacity(0.5),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(3, (index) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                width: 150,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              SizedBox(
                height: 220,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: 4,
                  itemBuilder: (context, idx) => Container(
                    margin: const EdgeInsets.only(right: 16),
                    width: 140,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(height: 14, width: double.infinity, color: Colors.white),
                        const SizedBox(height: 4),
                        Container(height: 12, width: 80, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          )),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booksAsyncValue = ref.watch(booksProvider);
    final recommendedBooks = ref.watch(recommendationProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(booksProvider);
          },
          color: Theme.of(context).primaryColor,
          child: CustomScrollView(
          slivers: [
            // Glassmorphic App Bar
            SliverAppBar(
              floating: true,
              pinned: true,
              elevation: 0,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor.withOpacity(0.8),
              flexibleSpace: ClipRRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(color: Colors.transparent),
                ),
              ),
              title: const Text("Discover"),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(80),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SearchPage())),
                    child: Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: Colors.white.withOpacity(0.05)),
                      ),
                      child: Row(
                        children: [
                          Icon(LucideIcons.search, color: Colors.grey[500], size: 20),
                          const SizedBox(width: 12),
                          Text(
                            "Search for books, authors...",
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            
            // Content
            booksAsyncValue.when(
              loading: () => SliverFillRemaining(child: _buildShimmerLoading(context)),
              error: (error, stackTrace) => SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(LucideIcons.alertCircle, size: 64, color: Theme.of(context).colorScheme.secondary),
                      const SizedBox(height: 16),
                      Text(error.toString(), style: const TextStyle(color: Colors.white, fontSize: 16), textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(onPressed: () => ref.refresh(booksProvider), child: const Text("Retry")),
                    ],
                  ),
                ),
              ),
              data: (booksByCategory) {
                if (booksByCategory.isEmpty) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.bookOpen, size: 64, color: Colors.grey[700]),
                          const SizedBox(height: 16),
                          const Text("No books available", style: TextStyle(color: Colors.white, fontSize: 18)),
                          const SizedBox(height: 16),
                          ElevatedButton(onPressed: () => ref.refresh(booksProvider), child: const Text("Refresh")),
                        ],
                      ),
                    ),
                  );
                }
                
                return SliverPadding(
                  padding: const EdgeInsets.only(bottom: 100), // padding for floating nav bar
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        // If we have recommendations, they are index 0
                        if (recommendedBooks.isNotEmpty) {
                          if (index == 0) {
                            return CategorySection(
                              category: "Recommended for You",
                              books: recommendedBooks,
                              onBookTap: (book) => _openBookDetail(context, book),
                            ).animate().fade(delay: 100.ms).slideY(begin: 0.1, end: 0, duration: 400.ms, curve: Curves.easeOutQuad);
                          }
                          // Shift the other categories down by 1
                          final actualIndex = index - 1;
                          final entry = booksByCategory.entries.elementAt(actualIndex);
                          return CategorySection(
                            category: entry.key,
                            books: entry.value,
                            onBookTap: (book) => _openBookDetail(context, book),
                          ).animate().fade(delay: (50 * actualIndex).ms).slideY(begin: 0.1, end: 0, duration: 400.ms, curve: Curves.easeOutQuad);
                        } else {
                          final entry = booksByCategory.entries.elementAt(index);
                          return CategorySection(
                            category: entry.key,
                            books: entry.value,
                            onBookTap: (book) => _openBookDetail(context, book),
                          ).animate().fade(delay: (50 * index).ms).slideY(begin: 0.1, end: 0, duration: 400.ms, curve: Curves.easeOutQuad);
                        }
                      },
                      childCount: recommendedBooks.isNotEmpty ? booksByCategory.length + 1 : booksByCategory.length,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class CategorySection extends StatelessWidget {
  final String category;
  final List<Map<String, dynamic>> books;
  final Function(Map<String, dynamic>) onBookTap;
  const CategorySection({super.key, required this.category, required this.books, required this.onBookTap});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(category, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.5)),
          Icon(LucideIcons.arrowRight, color: Colors.grey[500], size: 20),
        ]),
      ),
      SizedBox(
        height: 250,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: books.length,
          itemBuilder: (context, index) {
            final book = books[index];
            final String bookId = book['id'] ?? book['bookId'] ?? index.toString();
            final bool isFree = book['isFree'] == true;
            
            return GestureDetector(
              onTap: () => onBookTap(book),
              child: Container(
                width: 140,
                margin: const EdgeInsets.only(right: 16, bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Hero(
                        tag: 'cover_$bookId',
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.5),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              )
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: CachedNetworkImage(
                              imageUrl: book['coverUrl']?.toString() ?? '',
                              fit: BoxFit.cover,
                              width: 140,
                              placeholder: (context, url) => Container(color: Theme.of(context).colorScheme.surface, child: Center(child: Shimmer.fromColors(baseColor: Colors.grey[800]!, highlightColor: Colors.grey[700]!, child: Container(color: Colors.white)))),
                              errorWidget: (context, error, stackTrace) => Container(color: Theme.of(context).colorScheme.surface, child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(LucideIcons.book, color: Colors.white, size: 40), SizedBox(height: 4), Text('No Image', style: TextStyle(color: Colors.white, fontSize: 10))])),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      book['title']?.toString() ?? 'Unknown',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600, height: 1.2),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(isFree ? LucideIcons.unlock : LucideIcons.lock, size: 12, color: isFree ? Theme.of(context).primaryColor : Theme.of(context).colorScheme.secondary),
                        const SizedBox(width: 4),
                        Text(
                          isFree ? "Free" : "Premium",
                          style: TextStyle(color: isFree ? Theme.of(context).primaryColor : Theme.of(context).colorScheme.secondary, fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 8),
    ]);
  }
}