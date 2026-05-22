import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../repositories/user_repository.dart';

class PDFReaderScreen extends ConsumerStatefulWidget {
  final String pdfUrl;
  final String title;
  final String bookId;
  final String? localPath;

  const PDFReaderScreen({
    super.key,
    required this.pdfUrl,
    required this.title,
    required this.bookId,
    this.localPath,
  });

  @override
  ConsumerState<PDFReaderScreen> createState() => _PDFReaderScreenState();
}

class _PDFReaderScreenState extends ConsumerState<PDFReaderScreen> {
  final PdfViewerController _pdfViewerController = PdfViewerController();
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();

  bool _isLoading = true;
  bool _isInitPageLoaded = false;
  bool _hasError = false;
  String _errorMessage = '';
  
  int _currentPage = 1;
  int _initialPage = 1;
  int _totalPages = 0;
  
  double _zoomLevel = 1.0;
  bool _showControls = true;

  // Bookmarks
  List<Map<String, dynamic>> _bookmarks = [];
  bool _isCurrentPageBookmarked = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _loadSavedProgress();
    _loadBookmarks();
  }

  Future<void> _loadSavedProgress() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      final userRepo = ref.read(userRepositoryProvider);
      final page = await userRepo.getReadingProgress(userId, widget.bookId);
      if (mounted) {
        setState(() {
          _initialPage = page;
          _isInitPageLoaded = true;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _isInitPageLoaded = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _pdfViewerController.dispose();
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    super.dispose();
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  void _showPageJumpDialog() {
    final TextEditingController pageController = TextEditingController(
      text: _currentPage.toString(),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2E),
        title: const Text('Go to Page', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: pageController,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            labelText: 'Page Number',
            labelStyle: const TextStyle(color: Colors.grey),
            hintText: '1 - $_totalPages',
            hintStyle: const TextStyle(color: Colors.grey),
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              final pageNumber = int.tryParse(pageController.text);
              if (pageNumber != null && pageNumber >= 1 && pageNumber <= _totalPages) {
                _pdfViewerController.jumpToPage(pageNumber);
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Please enter a valid page number (1-$_totalPages)'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Go'),
          ),
        ],
      ),
    );
  }

  void _showSearchDialog() {
    final TextEditingController searchController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2E),
        title: const Text('Search in PDF', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: searchController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'Search Text',
            labelStyle: TextStyle(color: Colors.grey),
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.search, color: Colors.grey),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              if (searchController.text.isNotEmpty) {
                _pdfViewerController.searchText(searchController.text);
                Navigator.pop(context);
              }
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitPageLoaded) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _showControls
          ? AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (_totalPages > 0)
                    Text(
                      'Page $_currentPage of $_totalPages${widget.localPath != null ? ' (Offline)' : ''}',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                ],
              ),
              backgroundColor: Colors.black87,
              iconTheme: const IconThemeData(color: Colors.white),
              actions: [
                // Bookmark toggle
                IconButton(
                  icon: Icon(_isCurrentPageBookmarked ? Icons.bookmark : Icons.bookmark_border, color: _isCurrentPageBookmarked ? Colors.amber : Colors.white),
                  tooltip: _isCurrentPageBookmarked ? 'Remove Bookmark' : 'Bookmark Page',
                  onPressed: _toggleBookmark,
                ),
                // Bookmarks list
                IconButton(
                  icon: const Icon(Icons.bookmarks_outlined),
                  tooltip: 'View Bookmarks',
                  onPressed: _showBookmarksList,
                ),
                IconButton(icon: const Icon(Icons.search), tooltip: 'Search', onPressed: _showSearchDialog),
                IconButton(icon: const Icon(Icons.format_list_numbered), tooltip: 'Go to Page', onPressed: _totalPages > 0 ? _showPageJumpDialog : null),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  color: const Color(0xFF2C2C2E),
                  onSelected: (value) {
                    switch (value) {
                      case 'zoom_in': _pdfViewerController.zoomLevel = (_zoomLevel + 0.25).clamp(1.0, 3.0); break;
                      case 'zoom_out': _pdfViewerController.zoomLevel = (_zoomLevel - 0.25).clamp(1.0, 3.0); break;
                      case 'reset_zoom': _pdfViewerController.zoomLevel = 1.0; break;
                      case 'first_page': _pdfViewerController.jumpToPage(1); break;
                      case 'last_page': _pdfViewerController.jumpToPage(_totalPages); break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'zoom_in', child: Row(children: [Icon(Icons.zoom_in, color: Colors.white), SizedBox(width: 12), Text('Zoom In', style: TextStyle(color: Colors.white))])),
                    const PopupMenuItem(value: 'zoom_out', child: Row(children: [Icon(Icons.zoom_out, color: Colors.white), SizedBox(width: 12), Text('Zoom Out', style: TextStyle(color: Colors.white))])),
                    const PopupMenuItem(value: 'reset_zoom', child: Row(children: [Icon(Icons.fit_screen, color: Colors.white), SizedBox(width: 12), Text('Reset Zoom', style: TextStyle(color: Colors.white))])),
                    const PopupMenuDivider(),
                    const PopupMenuItem(value: 'first_page', child: Row(children: [Icon(Icons.first_page, color: Colors.white), SizedBox(width: 12), Text('First Page', style: TextStyle(color: Colors.white))])),
                    const PopupMenuItem(value: 'last_page', child: Row(children: [Icon(Icons.last_page, color: Colors.white), SizedBox(width: 12), Text('Last Page', style: TextStyle(color: Colors.white))])),
                  ],
                ),
              ],
            )
          : null,
      body: Stack(
        children: [
          GestureDetector(
            onTap: _toggleControls,
            child: widget.localPath != null
                ? SfPdfViewer.file(
                    File(widget.localPath!),
                    key: _pdfViewerKey,
                    controller: _pdfViewerController,
                    canShowScrollHead: true,
                    canShowScrollStatus: true,
                    enableDoubleTapZooming: true,
                    enableTextSelection: true,
                    interactionMode: PdfInteractionMode.selection,
                    onDocumentLoaded: _onDocumentLoaded,
                    onDocumentLoadFailed: _onDocumentLoadFailed,
                    onPageChanged: _onPageChanged,
                    onZoomLevelChanged: _onZoomLevelChanged,
                  )
                : SfPdfViewer.network(
                    widget.pdfUrl,
                    key: _pdfViewerKey,
                    controller: _pdfViewerController,
                    canShowScrollHead: true,
                    canShowScrollStatus: true,
                    enableDoubleTapZooming: true,
                    enableTextSelection: true,
                    interactionMode: PdfInteractionMode.selection,
                    onDocumentLoaded: _onDocumentLoaded,
                    onDocumentLoadFailed: _onDocumentLoadFailed,
                    onPageChanged: _onPageChanged,
                    onZoomLevelChanged: _onZoomLevelChanged,
                  ),
          ),

          if (_isLoading)
            Container(
              color: Colors.black87,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                    SizedBox(height: 16),
                    Text('Loading PDF...', style: TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ),

          if (_hasError && !_isLoading)
            Container(
              color: Colors.black87,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 64),
                      const SizedBox(height: 16),
                      const Text('Failed to Load PDF', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(_errorMessage, style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() { _isLoading = true; _hasError = false; });
                          _pdfViewerKey.currentState?.dispose();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          if (_showControls && !_isLoading && !_hasError && _totalPages > 0)
            Positioned(
              bottom: 16, left: 0, right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2))],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.first_page, color: Colors.white), onPressed: _currentPage > 1 ? () => _pdfViewerController.firstPage() : null),
                      IconButton(icon: const Icon(Icons.chevron_left, color: Colors.white), onPressed: _currentPage > 1 ? () => _pdfViewerController.previousPage() : null),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                        child: Text('$_currentPage / $_totalPages', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                      ),
                      IconButton(icon: const Icon(Icons.chevron_right, color: Colors.white), onPressed: _currentPage < _totalPages ? () => _pdfViewerController.nextPage() : null),
                      IconButton(icon: const Icon(Icons.last_page, color: Colors.white), onPressed: _currentPage < _totalPages ? () => _pdfViewerController.lastPage() : null),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _onDocumentLoaded(PdfDocumentLoadedDetails details) {
    setState(() {
      _isLoading = false;
      _hasError = false;
      _totalPages = details.document.pages.count;
    });
    if (_initialPage > 1 && _initialPage <= _totalPages) {
      _pdfViewerController.jumpToPage(_initialPage);
    }
  }

  void _onDocumentLoadFailed(PdfDocumentLoadFailedDetails details) {
    setState(() {
      _isLoading = false;
      _hasError = true;
      _errorMessage = details.error;
    });
  }

  void _onPageChanged(PdfPageChangedDetails details) {
    setState(() {
      _currentPage = details.newPageNumber;
      _updateBookmarkState();
    });
    
    // Save progress!
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      ref.read(userRepositoryProvider).saveReadingProgress(userId, widget.bookId, details.newPageNumber);
    }
  }

  void _onZoomLevelChanged(PdfZoomDetails details) {
    setState(() {
      _zoomLevel = details.newZoomLevel;
    });
  }

  // ─── Bookmark Methods ────────────────────────────────────────────────

  Future<void> _loadBookmarks() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;
    final userRepo = ref.read(userRepositoryProvider);
    final bm = await userRepo.fetchBookmarks(userId, widget.bookId);
    if (mounted) {
      setState(() {
        _bookmarks = bm;
        _updateBookmarkState();
      });
    }
  }

  void _updateBookmarkState() {
    _isCurrentPageBookmarked = _bookmarks.any((b) => b['pageNumber'] == _currentPage);
  }

  Future<void> _toggleBookmark() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;
    final userRepo = ref.read(userRepositoryProvider);

    if (_isCurrentPageBookmarked) {
      await userRepo.removeBookmark(userId, widget.bookId, _currentPage);
    } else {
      await userRepo.addBookmark(userId, widget.bookId, _currentPage, null);
    }
    await _loadBookmarks();
  }

  void _showBookmarksList() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C1C1E),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        if (_bookmarks.isEmpty) {
          return SizedBox(
            height: 200,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bookmark_border, size: 48, color: Colors.grey[600]),
                  const SizedBox(height: 12),
                  const Text('No bookmarks yet', style: TextStyle(color: Colors.white70, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text('Tap the bookmark icon to save a page', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                ],
              ),
            ),
          );
        }
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text('Bookmarks', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            ..._bookmarks.map((bm) => ListTile(
              leading: const Icon(Icons.bookmark, color: Colors.amber),
              title: Text('Page ${bm['pageNumber']}', style: const TextStyle(color: Colors.white)),
              subtitle: bm['note'] != null && (bm['note'] as String).isNotEmpty
                  ? Text(bm['note'], style: TextStyle(color: Colors.grey[500], fontSize: 12))
                  : null,
              trailing: Icon(Icons.chevron_right, color: Colors.grey[600]),
              onTap: () {
                Navigator.pop(context);
                _pdfViewerController.jumpToPage(bm['pageNumber'] as int);
              },
            )),
          ],
        );
      },
    );
  }
}