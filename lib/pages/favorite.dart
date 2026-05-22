import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/library_provider.dart';
import '../providers/book_provider.dart';
import 'details.dart';

class FavoritePage extends ConsumerWidget {
  const FavoritePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booksAsyncValue = ref.watch(booksProvider);
    final userData = ref.watch(userDataProvider);
    final libraryNotifier = ref.read(userDataProvider.notifier);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent, 
        elevation: 0,
        title: const Text('Wishlist', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: booksAsyncValue.when(
        loading: () => const Center(child: CircularProgressIndicator(color: Colors.white)),
        error: (error, _) => Center(child: Text("Error: $error")),
        data: (booksByCategory) {
          if (userData.isLoading) {
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          }

          // Flatten books and filter by favorites
          List<Map<String, dynamic>> allBooks = [];
          for (var list in booksByCategory.values) {
            allBooks.addAll(list);
          }

          final favoriteBooks = allBooks.where((book) {
            final bookId = book['bookId']?.toString();
            return bookId != null && userData.favorites.contains(bookId);
          }).toList();

          if (favoriteBooks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center, 
                children: [
                  Icon(LucideIcons.heart, size: 80, color: Colors.grey[800]),
                  const SizedBox(height: 24),
                  const Text('No favorites yet!', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Text('Tap the ❤️ icon on books you love', style: TextStyle(color: Colors.grey[500], fontSize: 15)),
                ]
              )
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(booksProvider);
              ref.invalidate(userDataProvider);
            },
            color: Theme.of(context).primaryColor,
            child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100), 
            itemCount: favoriteBooks.length,
            itemBuilder: (context, index) {
              final book = favoriteBooks[index];
              String bookId = book['bookId'];
              final isFree = book['isFree'] == true || book['isFree'] == 'true' || book['isFree']?.toString().toLowerCase() == 'true';
              final primaryColor = Theme.of(context).primaryColor;

              return Dismissible(
                key: Key(bookId), 
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight, 
                  padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(color: Colors.red[800], borderRadius: BorderRadius.circular(16)),
                  child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(LucideIcons.trash2, color: Colors.white, size: 28), 
                    SizedBox(height: 4),
                    Text('Remove', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ]),
                ),
                confirmDismiss: (direction) async {
                  return await showDialog(context: context, builder: (BuildContext ctx) {
                    return AlertDialog(
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      title: const Text('Remove from Wishlist?', style: TextStyle(color: Colors.white)),
                      content: Text('Remove "${book['title']}" from your wishlist?', style: TextStyle(color: Colors.grey[400])),
                      actions: [
                        TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
                        TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text('Remove', style: TextStyle(color: Colors.red[400]))),
                      ],
                    );
                  });
                },
                onDismissed: (direction) => libraryNotifier.toggleFavorite(bookId),
                child: GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => BookDetailPage(bookId: bookId, bookData: book))),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: Row(children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
                        child: CachedNetworkImage(
                          imageUrl: book['coverUrl'] ?? '', 
                          width: 100, 
                          height: 140, 
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(width: 100, height: 140, color: Colors.grey[800], child: const Center(child: CircularProgressIndicator())),
                          errorWidget: (context, url, error) => Container(width: 100, height: 140, color: Colors.grey[800], child: const Icon(LucideIcons.book, size: 40, color: Colors.white))
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12), 
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start, 
                            children: [
                              Text(book['title'] ?? 'Unknown Title', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16), maxLines: 2, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 6),
                              Text(book['author'] ?? 'Unknown Author', style: TextStyle(color: Colors.grey[400], fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 12),
                              Row(children: [
                                if (book['rating'] != null) ...[
                                  const Icon(LucideIcons.star, color: Colors.amber, size: 14), 
                                  const SizedBox(width: 4),
                                  Text(book['rating'].toString(), style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                                  const SizedBox(width: 12),
                                ],
                                Icon(isFree ? LucideIcons.unlock : LucideIcons.book, size: 14, color: isFree ? primaryColor : Colors.white),
                                const SizedBox(width: 4),
                                Text(isFree ? 'Free' : 'Premium', style: TextStyle(color: isFree ? primaryColor : Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
                              ]),
                            ]
                          )
                        )
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 16), 
                        child: IconButton(
                          icon: Icon(LucideIcons.heart, color: Theme.of(context).colorScheme.secondary, size: 24), 
                          onPressed: () => libraryNotifier.toggleFavorite(bookId)
                        ),
                      ),
                    ]),
                  ),
                ),
              );
            },
          ),
          );
        }
      ),
    );
  }
}