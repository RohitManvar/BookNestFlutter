import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/book_provider.dart';
import 'details.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});
  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  List<Map<String, dynamic>> _searchResults = [];
  List<String> _searchHistory = [];
  bool _hasSearched = false;

  String _selectedFilter = 'all'; // legacy simple filter: all, free, top, new

  // Advanced filters
  String _sortOption = 'relevant';
  final List<String> _selectedCategories = [];

  // Available categories for the bottom sheet
  final List<String> _allCategories = [
    'Fiction',
    'Business',
    'Self-Help',
    'Technology',
    'Science',
    'Fantasy',
    'Romance',
    'Mystery',
  ];

  @override
  void initState() {
    super.initState();
    _searchFocusNode.requestFocus();
    _loadSearchHistory();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList('search_history') ?? [];
    if (mounted) {
      setState(() {
        _searchHistory = history;
      });
    }
  }

  Future<void> _addToSearchHistory(String query) async {
    if (query.trim().isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final history = List<String>.from(_searchHistory);
    history.remove(query);
    history.insert(0, query);
    if (history.length > 10) history.removeRange(10, history.length);
    await prefs.setStringList('search_history', history);
    if (mounted) {
      setState(() {
        _searchHistory = history;
      });
    }
  }

  void _performSearch(String query) {
    if (query.trim().isEmpty && _selectedCategories.isEmpty) {
      setState(() {
        _searchResults = [];
        _hasSearched = false;
      });
      return;
    }
    setState(() {
      _hasSearched = true;
    });
    if (query.trim().isNotEmpty) {
      unawaited(_addToSearchHistory(query));
    }

    final booksAsyncValue = ref.read(booksProvider);
    booksAsyncValue.whenData((booksByCategory) {
      List<Map<String, dynamic>> allBooks = [];
      for (var list in booksByCategory.values) {
        allBooks.addAll(list);
      }

      // Remove duplicates
      final uniqueBooks = {
        for (var book in allBooks) book['bookId']: book,
      }.values.toList();

      String searchLower = query.toLowerCase();
      List<Map<String, dynamic>> results = [];

      for (var book in uniqueBooks) {
        String title = book['title']?.toString().toLowerCase() ?? '';
        String author = book['author']?.toString().toLowerCase() ?? '';
        String category = book['category']?.toString().toLowerCase() ?? '';

        bool matchesText =
            query.isEmpty ||
            title.contains(searchLower) ||
            author.contains(searchLower) ||
            category.contains(searchLower);

        // Simple Filter
        bool matchesSimpleFilter = true;
        if (_selectedFilter == 'free') {
          matchesSimpleFilter =
              book['isFree'] == true || book['isFree']?.toString() == 'true';
        } else if (_selectedFilter == 'top') {
          matchesSimpleFilter = category == 'top sellers';
        } else if (_selectedFilter == 'new') {
          matchesSimpleFilter = category == 'new releases';
        }

        // Advanced Category Filter
        bool matchesAdvancedCategory =
            _selectedCategories.isEmpty ||
            _selectedCategories.any((c) => category.contains(c.toLowerCase()));

        if (matchesText && matchesSimpleFilter && matchesAdvancedCategory) {
          results.add(book);
        }
      }

      // Apply Sort
      _applySorting(results);

      setState(() {
        _searchResults = results;
      });
    });
  }

  void _applySorting(List<Map<String, dynamic>> results) {
    if (_sortOption == 'price_low_high') {
      results.sort((a, b) => _getPrice(a).compareTo(_getPrice(b)));
    } else if (_sortOption == 'price_high_low') {
      results.sort((a, b) => _getPrice(b).compareTo(_getPrice(a)));
    } else if (_sortOption == 'rating') {
      results.sort((a, b) => _getRating(b).compareTo(_getRating(a)));
    } else if (_sortOption == 'pages') {
      results.sort((a, b) => _getPages(b).compareTo(_getPages(a)));
    }
  }

  double _getPrice(Map<String, dynamic> book) {
    if (book['isFree'] == true || book['isFree']?.toString() == 'true')
      return 0.0;
    final val = book['price'];
    if (val == null) return 0.0;
    if (val is double) return val;
    if (val is int) return val.toDouble();
    if (val is String) return double.tryParse(val) ?? 0.0;
    return 0.0;
  }

  double _getRating(Map<String, dynamic> book) {
    final val = book['rating'];
    if (val == null) return 0.0;
    if (val is double) return val;
    if (val is int) return val.toDouble();
    if (val is String) return double.tryParse(val) ?? 0.0;
    return 0.0;
  }

  int _getPages(Map<String, dynamic> book) {
    final val = book['pages'];
    if (val == null) return 0;
    if (val is int) return val;
    if (val is String) return int.tryParse(val) ?? 0;
    return 0;
  }

  void _openBookDetail(Map<String, dynamic> book) {
    String bookId = book['id'] ?? book['bookId'];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDetailPage(bookId: bookId, bookData: book),
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Sort & Filter',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(LucideIcons.x, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Sort Section
                const Text(
                  'Sort By',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildSortChip('Relevant', 'relevant', setModalState),
                    _buildSortChip('Highest Rated', 'rating', setModalState),
                    _buildSortChip(
                      'Price: Low to High',
                      'price_low_high',
                      setModalState,
                    ),
                    _buildSortChip(
                      'Price: High to Low',
                      'price_high_low',
                      setModalState,
                    ),
                    _buildSortChip('Most Pages', 'pages', setModalState),
                  ],
                ),

                const SizedBox(height: 32),

                // Filter Section
                const Text(
                  'Categories',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _allCategories
                      .map((c) => _buildCategoryChip(c, setModalState))
                      .toList(),
                ),

                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _performSearch(_searchController.text);
                    },
                    child: const Text(
                      'Apply Filters',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSortChip(String label, String value, StateSetter setModalState) {
    bool isSelected = _sortOption == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setModalState(() => _sortOption = value);
      },
      backgroundColor: Theme.of(context).colorScheme.surface,
      selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
      labelStyle: TextStyle(
        color: isSelected ? Theme.of(context).primaryColor : Colors.grey[300],
      ),
      side: BorderSide(
        color: isSelected
            ? Theme.of(context).primaryColor
            : Colors.white.withOpacity(0.1),
      ),
    );
  }

  Widget _buildCategoryChip(String category, StateSetter setModalState) {
    bool isSelected = _selectedCategories.contains(category);
    return FilterChip(
      label: Text(category),
      selected: isSelected,
      onSelected: (selected) {
        setModalState(() {
          if (selected) {
            _selectedCategories.add(category);
          } else {
            _selectedCategories.remove(category);
          }
        });
      },
      backgroundColor: Theme.of(context).colorScheme.surface,
      selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
      labelStyle: TextStyle(
        color: isSelected ? Theme.of(context).primaryColor : Colors.grey[300],
      ),
      side: BorderSide(
        color: isSelected
            ? Theme.of(context).primaryColor
            : Colors.white.withOpacity(0.1),
      ),
      checkmarkColor: Theme.of(context).primaryColor,
    );
  }

  @override
  Widget build(BuildContext context) {
    int activeFilters =
        _selectedCategories.length + (_sortOption != 'relevant' ? 1 : 0);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _searchController,
          focusNode: _searchFocusNode,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          onChanged: (value) {
            if (value.isEmpty && _selectedCategories.isEmpty) {
              setState(() {
                _searchResults = [];
                _hasSearched = false;
              });
            } else {
              _performSearch(value); // Real-time search!
            }
          },
          onSubmitted: _performSearch,
          decoration: InputDecoration(
            hintText: 'Search books, authors, or genres...',
            hintStyle: TextStyle(color: Colors.grey[500]),
            border: InputBorder.none,
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(LucideIcons.x, color: Colors.white),
                    onPressed: () {
                      _searchController.clear();
                      _performSearch('');
                    },
                  )
                : null,
          ),
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: Icon(
                  LucideIcons.slidersHorizontal,
                  color: activeFilters > 0
                      ? Theme.of(context).primaryColor
                      : Colors.white,
                ),
                onPressed: _showFilterBottomSheet,
              ),
              if (activeFilters > 0)
                Positioned(
                  top: 12,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      activeFilters.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: _hasSearched ? _buildSearchResults() : _buildSearchSuggestions(),
    );
  }

  Widget _buildSearchSuggestions() {
    return ListView(
      children: [
        if (_searchHistory.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Recent Searches',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
              ),
            ),
          ),
          ..._searchHistory.map(
            (query) => ListTile(
              leading: Icon(LucideIcons.history, color: Colors.grey[600]),
              title: Text(query, style: const TextStyle(color: Colors.white)),
              trailing: IconButton(
                icon: Icon(
                  LucideIcons.arrowUpLeft,
                  color: Colors.grey[600],
                  size: 20,
                ),
                onPressed: () {
                  _searchController.text = query;
                  _searchFocusNode.requestFocus();
                },
              ),
              onTap: () {
                _searchController.text = query;
                _performSearch(query);
              },
            ),
          ),
        ],
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            'Suggested Quick Filters',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1,
            ),
          ),
        ),
        _buildFilterItem(
          icon: LucideIcons.unlock,
          title: 'Free Books',
          onTap: () {
            _searchController.text = 'free';
            _selectedFilter = 'free';
            _performSearch('free');
          },
        ),
        _buildFilterItem(
          icon: LucideIcons.trendingUp,
          title: 'Top Selling',
          onTap: () {
            _searchController.text = 'top selling';
            _selectedFilter = 'top';
            _performSearch('Top Sellers');
          },
        ),
        _buildFilterItem(
          icon: LucideIcons.sparkles,
          title: 'New Releases',
          onTap: () {
            _searchController.text = 'new releases';
            _selectedFilter = 'new';
            _performSearch('New Releases');
          },
        ),
      ],
    );
  }

  Widget _buildFilterItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Theme.of(context).primaryColor, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(
        LucideIcons.chevronRight,
        size: 16,
        color: Colors.grey[600],
      ),
      onTap: onTap,
    );
  }

  Widget _buildSearchResults() {
    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.searchX, size: 64, color: Colors.grey[800]),
            const SizedBox(height: 24),
            const Text(
              'No results found',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Try adjusting your filters or keywords',
              style: TextStyle(color: Colors.grey[500], fontSize: 15),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _searchController.clear();
                  _selectedCategories.clear();
                  _sortOption = 'relevant';
                  _selectedFilter = 'all';
                });
                _performSearch('');
              },
              icon: const Icon(LucideIcons.filterX, size: 16),
              label: const Text('Clear All Filters'),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              _buildFilterChip('All', 'all'),
              const SizedBox(width: 8),
              _buildFilterChip('Free', 'free'),
              const SizedBox(width: 8),
              _buildFilterChip('Top Sellers', 'top'),
              const SizedBox(width: 8),
              _buildFilterChip('New', 'new'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            '${_searchResults.length} results',
            style: TextStyle(color: Colors.grey[400], fontSize: 14),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.55,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: _searchResults.length,
            itemBuilder: (context, index) =>
                _buildBookCard(_searchResults[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String filter) {
    bool isSelected = _selectedFilter == filter;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = filter;
        });
        _performSearch(_searchController.text);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).primaryColor.withOpacity(0.2)
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).primaryColor
                : Colors.white.withOpacity(0.1),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? Theme.of(context).primaryColor
                : Colors.grey[300],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildBookCard(Map<String, dynamic> book) {
    bool isFree =
        book['isFree'] == true || book['isFree']?.toString() == 'true';
    return GestureDetector(
      onTap: () => _openBookDetail(book),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: book['coverUrl'] ?? '',
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (context, url) => Container(
                  color: Colors.grey[800],
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[800],
                  child: const Icon(
                    LucideIcons.book,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            book['title'] ?? 'Unknown',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            book['author'] ?? 'Unknown',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.grey[400], fontSize: 13),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                isFree ? LucideIcons.unlock : LucideIcons.lock,
                size: 12,
                color: isFree ? Theme.of(context).primaryColor : Colors.white,
              ),
              const SizedBox(width: 4),
              Text(
                isFree ? 'Free' : 'Premium',
                style: TextStyle(
                  color: isFree ? Theme.of(context).primaryColor : Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
