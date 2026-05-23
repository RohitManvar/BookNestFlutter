import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../providers/library_provider.dart';
import '../providers/book_provider.dart';
import '../providers/download_provider.dart';
import 'details.dart';
import 'pdfreader.dart';

class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<String> _completedIds = [];
  Map<String, int> _readingProgress = {}; // bookId -> current page
  String _sortOption = 'date_added'; // date_added | title_az | progress

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadCompleted();
    _loadReadingProgress();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadReadingProgress() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;
    final snapshot = await FirebaseDatabase.instance.ref('users/$userId/progress').get();
    if (snapshot.exists && snapshot.value is Map && mounted) {
      final data = snapshot.value as Map;
      final progress = <String, int>{};
      for (final entry in data.entries) {
        if (entry.value is Map) {
          progress[entry.key.toString()] = (entry.value['pageNumber'] as int? ?? 0);
        }
      }
      setState(() => _readingProgress = progress);
    }
  }

  Future<void> _loadCompleted() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;
    final snapshot = await FirebaseDatabase.instance.ref('users/$userId/completed').get();
    if (snapshot.exists && snapshot.value is Map) {
      if (mounted) {
        setState(() {
          _completedIds = (snapshot.value as Map).keys.map((e) => e.toString()).toList();
        });
      }
    }
  }

  void _readBook(BuildContext context, Map<String, dynamic> book, {String? localPath}) {
    final pdfUrl = book['pdfUrl']?.toString().trim();
    if (pdfUrl != null && pdfUrl.isNotEmpty) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => PDFReaderScreen(
        pdfUrl: pdfUrl, 
        title: book['title'] ?? 'Book',
        bookId: book['bookId'] ?? book['id'] ?? '',
        localPath: localPath,
      )));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('PDF not available for "${book['title']}"'), backgroundColor: Colors.red));
    }
  }

  Future<void> _markAsCompleted(BuildContext context, WidgetRef ref, String bookId) async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return;
      
      await FirebaseDatabase.instance.ref('users/$userId/completed/$bookId').set({
        'bookId': bookId, 'completedAt': DateTime.now().toIso8601String(),
      });
      ref.read(userDataProvider.notifier).removeFromLibrary(bookId);
      
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Marked as completed ✅'), backgroundColor: Colors.green[700]));
      _loadCompleted();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("Your Library", style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(LucideIcons.arrowUpDown, color: textColor, size: 20),
            color: Theme.of(context).colorScheme.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            tooltip: 'Sort',
            onSelected: (value) => setState(() => _sortOption = value),
            itemBuilder: (_) => [
              _sortMenuItem('date_added', 'Date Added', LucideIcons.calendar),
              _sortMenuItem('title_az', 'Title A–Z', LucideIcons.wholeWord),
              _sortMenuItem('progress', 'Reading Progress', LucideIcons.barChart2),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: primaryColor,
          labelColor: primaryColor,
          unselectedLabelColor: isDark ? Colors.grey[500] : Colors.grey[600],
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          tabs: const [
            Tab(text: 'Reading'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildReadingTab(context, textColor),
          _buildCompletedTab(context, textColor),
        ],
      ),
    );
  }

  PopupMenuItem<String> _sortMenuItem(String value, String label, IconData icon) {
    final isSelected = _sortOption == value;
    return PopupMenuItem<String>(
      value: value,
      child: Row(children: [
        Icon(icon, size: 18, color: isSelected ? Theme.of(context).primaryColor : Colors.grey),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: isSelected ? Theme.of(context).primaryColor : Colors.white)),
      ]),
    );
  }

  List<Map<String, dynamic>> _applySort(List<Map<String, dynamic>> books) {
    final sorted = List<Map<String, dynamic>>.from(books);
    if (_sortOption == 'title_az') {
      sorted.sort((a, b) => (a['title'] ?? '').toString().compareTo((b['title'] ?? '').toString()));
    } else if (_sortOption == 'progress') {
      sorted.sort((a, b) {
        final aPages = _getPages(a);
        final bPages = _getPages(b);
        final aProgress = aPages > 0 ? (_readingProgress[a['bookId']] ?? 0) / aPages : 0.0;
        final bProgress = bPages > 0 ? (_readingProgress[b['bookId']] ?? 0) / bPages : 0.0;
        return bProgress.compareTo(aProgress);
      });
    }
    return sorted;
  }

  int _getPages(Map<String, dynamic> book) {
    final val = book['pages'];
    if (val == null) return 0;
    if (val is int) return val;
    if (val is String) return int.tryParse(val) ?? 0;
    return 0;
  }

  Widget _buildProgressBar(BuildContext context, String bookId) {
    final currentPage = _readingProgress[bookId] ?? 0;
    // progress is page-based; we show it even without total pages
    if (currentPage == 0) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: null, // indeterminate width bar showing "started"
            backgroundColor: Theme.of(context).primaryColor.withAlpha(30),
            valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
            minHeight: 4,
          ),
        ),
        const SizedBox(height: 4),
        Text('Page $currentPage', style: TextStyle(color: Colors.grey[500], fontSize: 11)),
      ],
    );
  }

  Widget _buildReadingTab(BuildContext context, Color textColor) {
    final booksAsyncValue = ref.watch(booksProvider);
    final userData = ref.watch(userDataProvider);
    final libraryNotifier = ref.read(userDataProvider.notifier);
    final downloadStateMap = ref.watch(downloadProvider);

    return booksAsyncValue.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text("Error: $error")),
      data: (booksByCategory) {
        if (userData.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        List<Map<String, dynamic>> allBooks = [];
        for (var list in booksByCategory.values) {
          allBooks.addAll(list);
        }

        final libraryBooks = _applySort(allBooks.where((book) {
          final bookId = book['bookId']?.toString();
          return bookId != null && userData.library.contains(bookId);
        }).toList());

        for (var book in libraryBooks) {
          final bookId = book['bookId'];
          if (!downloadStateMap.containsKey(bookId)) {
            Future.microtask(() => ref.read(downloadProvider.notifier).checkDownloadStatus(bookId));
          }
        }

        if (libraryBooks.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center, 
              children: [
                Icon(LucideIcons.library, size: 80, color: Colors.grey[700]),
                const SizedBox(height: 24),
                Text("Your library is empty.", style: TextStyle(color: textColor, fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Text("Add books to start reading", style: TextStyle(color: Colors.grey[500], fontSize: 15)),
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
            itemCount: libraryBooks.length,
            itemBuilder: (context, index) {
              final book = libraryBooks[index];
              String bookId = book['bookId'];
              final downloadState = downloadStateMap[bookId];
              final isDownloaded = downloadState?.status == DownloadStatus.downloaded;
              
              return GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => BookDetailPage(bookId: bookId, bookData: book))),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white.withAlpha(13) : Colors.black.withAlpha(13)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12), 
                    child: Row(children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: book['coverUrl'] ?? '', 
                          height: 110, 
                          width: 75, 
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(height: 110, width: 75, color: Colors.grey[800], child: const Center(child: CircularProgressIndicator(strokeWidth: 2))),
                          errorWidget: (context, url, error) => Container(height: 110, width: 75, color: Colors.grey[800], child: const Icon(LucideIcons.book, size: 40, color: Colors.white)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start, 
                          children: [
                            Text(book['title'] ?? 'Unknown Title', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16), maxLines: 2, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 4),
                            Text(book['author'] ?? 'Unknown Author', style: TextStyle(color: Colors.grey[400], fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 10),
                            _buildProgressBar(context, bookId),
                            const SizedBox(height: 8),
                            Row(children: [
                              ElevatedButton.icon(
                                onPressed: () => _readBook(context, book, localPath: downloadState?.localPath), 
                                icon: Icon(isDownloaded ? LucideIcons.bookOpenCheck : LucideIcons.bookOpen, size: 16), 
                                label: Text(isDownloaded ? 'Read Offline' : 'Read'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  backgroundColor: isDownloaded ? Theme.of(context).primaryColor : null,
                                ),
                              ),
                              const Spacer(),
                              PopupMenuButton<String>(
                                icon: Icon(LucideIcons.moreVertical, color: Colors.grey[400], size: 20),
                                color: Theme.of(context).colorScheme.surface,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                onSelected: (value) {
                                  if (value == 'remove') { libraryNotifier.removeFromLibrary(bookId); }
                                  else if (value == 'completed') { _markAsCompleted(context, ref, bookId); }
                                  else if (value == 'delete_download') { ref.read(downloadProvider.notifier).deleteBook(bookId); }
                                },
                                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                                  PopupMenuItem<String>(value: 'completed', child: Row(children: [
                                    Icon(LucideIcons.checkCircle2, color: Colors.green[400], size: 20), 
                                    const SizedBox(width: 12),
                                    const Text('Mark Completed', style: TextStyle(color: Colors.white)),
                                  ])),
                                  if (isDownloaded)
                                    PopupMenuItem<String>(value: 'delete_download', child: Row(children: [
                                      const Icon(LucideIcons.trash, color: Colors.orange, size: 20), 
                                      const SizedBox(width: 12),
                                      const Text('Delete Download', style: TextStyle(color: Colors.white)),
                                    ])),
                                  PopupMenuItem<String>(value: 'remove', child: Row(children: [
                                    Icon(LucideIcons.trash2, color: Colors.red[400], size: 20), 
                                    const SizedBox(width: 12),
                                    const Text('Remove', style: TextStyle(color: Colors.white)),
                                  ])),
                                ],
                              ),
                            ]),
                          ]
                        )
                      ),
                    ])
                  ),
                ),
              );
            },
          ),
        );
      }
    );
  }

  Widget _buildCompletedTab(BuildContext context, Color textColor) {
    final booksAsyncValue = ref.watch(booksProvider);

    return booksAsyncValue.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (booksByCategory) {
        List<Map<String, dynamic>> allBooks = [];
        for (var list in booksByCategory.values) {
          allBooks.addAll(list);
        }

        final completedBooks = allBooks.where((book) {
          final bookId = book['bookId']?.toString();
          return bookId != null && _completedIds.contains(bookId);
        }).toList();

        if (completedBooks.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.trophy, size: 80, color: Colors.grey[700]),
                const SizedBox(height: 24),
                Text("No completed books yet.", style: TextStyle(color: textColor, fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Text("Mark books as completed when you finish them!", style: TextStyle(color: Colors.grey[500], fontSize: 15)),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _loadCompleted,
          color: Theme.of(context).primaryColor,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: completedBooks.length,
            itemBuilder: (context, index) {
              final book = completedBooks[index];
              String bookId = book['bookId'];

              return GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailPage(bookId: bookId, bookData: book))),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white.withAlpha(13) : Colors.black.withAlpha(13)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: book['coverUrl'] ?? '',
                          height: 110, width: 75, fit: BoxFit.cover,
                          placeholder: (context, url) => Container(height: 110, width: 75, color: Colors.grey[800]),
                          errorWidget: (context, url, error) => Container(height: 110, width: 75, color: Colors.grey[800], child: const Icon(LucideIcons.book, size: 40, color: Colors.white)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(book['title'] ?? 'Unknown', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16), maxLines: 2, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 4),
                            Text(book['author'] ?? 'Unknown', style: TextStyle(color: Colors.grey[400], fontSize: 13)),
                            const SizedBox(height: 12),
                            Row(children: [
                              Icon(LucideIcons.checkCircle2, size: 16, color: Colors.green[400]),
                              const SizedBox(width: 6),
                              Text('Completed', style: TextStyle(color: Colors.green[400], fontWeight: FontWeight.w600, fontSize: 13)),
                            ]),
                          ],
                        ),
                      ),
                    ]),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}