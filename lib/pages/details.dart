import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/library_provider.dart';
import '../providers/download_provider.dart';
import '../providers/review_provider.dart';
import '../services/payment_service.dart';
import '../repositories/payment_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'pdfreader.dart';
import 'reviews_page.dart';

class BookDetailPage extends ConsumerStatefulWidget {
  final String bookId;
  final Map<String, dynamic> bookData;

  const BookDetailPage({
    super.key,
    required this.bookId,
    required this.bookData,
  });

  @override
  ConsumerState<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends ConsumerState<BookDetailPage> {
  late PaymentService _paymentService;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref
          .read(downloadProvider.notifier)
          .checkDownloadStatus(widget.bookId),
    );

    _paymentService = PaymentService(ref.read(paymentRepositoryProvider));
    _paymentService.onPaymentSuccess = _handlePaymentSuccess;
    _paymentService.onPaymentError = _handlePaymentError;
  }

  @override
  void dispose() {
    _paymentService.dispose();
    super.dispose();
  }

  void _handlePaymentSuccess(String paymentId, String txId) {
    if (!mounted) return;
    final price = _parseDouble(widget.bookData['price']);
    ref.read(userDataProvider.notifier).addToLibrary(
      widget.bookId,
      purchased: true,
      price: price,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Payment Successful! Book added to your Library.'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _handlePaymentError(String message, String txId) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Payment Failed: $message'),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> _startPurchase() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final price = _parseDouble(widget.bookData['price']);

    try {
      await _paymentService.openCheckout(
        userId: user.uid,
        bookId: widget.bookId,
        bookTitle: widget.bookData['title'] ?? 'Book',
        amount: price,
        contact: '9999999999',
        email: user.email ?? 'test@example.com',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open payment. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _readBook(BuildContext context, {String? localPath}) {
    final pdf = widget.bookData['pdfUrl']?.toString().trim();
    if (pdf != null && pdf.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PDFReaderScreen(
            pdfUrl: pdf,
            title: widget.bookData['title'] ?? 'Book',
            bookId: widget.bookId,
            localPath: localPath,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PDF not available'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final libraryState = ref.watch(userDataProvider);
    final libraryNotifier = ref.read(userDataProvider.notifier);

    final downloadStateMap = ref.watch(downloadProvider);
    final downloadState =
        downloadStateMap[widget.bookId] ??
        const DownloadState(status: DownloadStatus.notDownloaded);
    final downloadNotifier = ref.read(downloadProvider.notifier);

    final bool isFavorite = libraryNotifier.isFavorite(widget.bookId);
    final bool isInLibrary = libraryNotifier.isInLibrary(widget.bookId);
    final bool isLoading = libraryState.isLoading;

    final bool isFree =
        widget.bookData['isFree'] == true ||
        widget.bookData['isFree'] == 'true' ||
        widget.bookData['isFree']?.toString().toLowerCase() == 'true';
    final double price = _parseDouble(widget.bookData['price']);
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.3),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(
              LucideIcons.arrowLeft,
              color: Colors.white,
              size: 20,
            ),
            onPressed: () => Navigator.pop(context, true),
          ),
        ),
        actions: [
          // Share button
          Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(
                LucideIcons.share2,
                color: Colors.white,
                size: 20,
              ),
              onPressed: () {
                final title = widget.bookData['title'] ?? 'A Book';
                final author = widget.bookData['author'] ?? 'Unknown';
                SharePlus.instance.share(
                  ShareParams(
                    text: 'Check out "$title" by $author on BookNest! 📚',
                  ),
                );
              },
            ),
          ),
          if (!isLoading)
            Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(
                  isFavorite ? LucideIcons.heart : LucideIcons.heart,
                  color: isFavorite
                      ? Theme.of(context).colorScheme.secondary
                      : Colors.white,
                  size: 20,
                ),
                onPressed: () => libraryNotifier.toggleFavorite(widget.bookId),
              ),
            ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.only(top: 100, bottom: 40),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Theme.of(context).colorScheme.surface,
                          Theme.of(context).scaffoldBackgroundColor,
                        ],
                      ),
                    ),
                    child: Column(
                      children: [
                        Hero(
                          tag: 'cover_${widget.bookId}',
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: primaryColor.withValues(alpha: 0.15),
                                  blurRadius: 60,
                                  spreadRadius: 10,
                                  offset: const Offset(0, 20),
                                ),
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.5),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: CachedNetworkImage(
                                imageUrl: widget.bookData['coverUrl'] ?? '',
                                width: 180,
                                height: 270,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(
                                  width: 180,
                                  height: 270,
                                  color: Colors.grey[800],
                                  child: const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                ),
                                errorWidget: (context, url, error) => Container(
                                  width: 180,
                                  height: 270,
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
                        ),
                        const SizedBox(height: 32),
                        Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: Text(
                                widget.bookData['title'] ?? 'Unknown Title',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  height: 1.2,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            )
                            .animate()
                            .fade(delay: 200.ms)
                            .slideY(begin: 0.2, end: 0, duration: 400.ms),
                        const SizedBox(height: 12),
                        Text(
                              widget.bookData['author'] ?? 'Unknown Author',
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            )
                            .animate()
                            .fade(delay: 300.ms)
                            .slideY(begin: 0.2, end: 0, duration: 400.ms),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Stats Box
                        Container(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.05),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  _buildStatColumn(
                                    LucideIcons.star,
                                    widget.bookData['rating']?.toString() ??
                                        '4.0',
                                    '${widget.bookData['reviews'] ?? 0} reviews',
                                    Colors.amber,
                                  ),
                                  Container(
                                    width: 1,
                                    height: 40,
                                    color: Colors.grey[800],
                                  ),
                                  _buildStatColumn(
                                    isFree
                                        ? LucideIcons.unlock
                                        : LucideIcons.book,
                                    isFree ? 'Free' : 'Ebook',
                                    widget.bookData['category'] ?? 'Book',
                                    isFree ? primaryColor : Colors.white,
                                  ),
                                  Container(
                                    width: 1,
                                    height: 40,
                                    color: Colors.grey[800],
                                  ),
                                  _buildStatColumn(
                                    LucideIcons.fileText,
                                    widget.bookData['pages']?.toString() ??
                                        '18',
                                    'Pages',
                                    Colors.white,
                                  ),
                                ],
                              ),
                            )
                            .animate()
                            .fade(delay: 400.ms)
                            .scaleXY(
                              begin: 0.95,
                              end: 1.0,
                              duration: 400.ms,
                              curve: Curves.easeOutBack,
                            ),

                        const SizedBox(height: 32),

                        // Main Action Button (Read or Buy)
                        if (isFree || isInLibrary) ...[
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                if (isFree && !isInLibrary) {
                                  await libraryNotifier.addToLibrary(
                                    widget.bookId,
                                  );
                                }
                                if (context.mounted) {
                                  _readBook(
                                    context,
                                    localPath: downloadState.localPath,
                                  );
                                }
                              },
                              icon: Icon(
                                downloadState.status ==
                                        DownloadStatus.downloaded
                                    ? LucideIcons.bookOpenCheck
                                    : LucideIcons.bookOpen,
                                size: 20,
                              ),
                              label: Text(
                                downloadState.status ==
                                        DownloadStatus.downloaded
                                    ? 'Read Offline'
                                    : (isInLibrary
                                          ? 'Read Book'
                                          : 'Read Now (Free)'),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Download Button
                          if (downloadState.status ==
                              DownloadStatus.notDownloaded)
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  final url = widget.bookData['pdfUrl']
                                      ?.toString()
                                      .trim();
                                  if (url != null && url.isNotEmpty) {
                                    downloadNotifier.downloadBook(
                                      widget.bookId,
                                      url,
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Download not available'),
                                      ),
                                    );
                                  }
                                },
                                icon: const Icon(
                                  LucideIcons.download,
                                  size: 20,
                                ),
                                label: const Text('Download for Offline'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: BorderSide(color: Colors.grey[800]!),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ),

                          if (downloadState.status ==
                              DownloadStatus.downloading)
                            Container(
                              width: double.infinity,
                              height: 56,
                              decoration: BoxDecoration(
                                color: Colors.grey[900],
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: primaryColor.withValues(alpha: 0.5),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      value: downloadState.progress,
                                      strokeWidth: 3,
                                      color: primaryColor,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Text(
                                    'Downloading ${(downloadState.progress * 100).toStringAsFixed(0)}%',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          if (downloadState.status == DownloadStatus.downloaded)
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: OutlinedButton.icon(
                                onPressed: () => _showDeleteDownloadDialog(
                                  context,
                                  downloadNotifier,
                                ),
                                icon: const Icon(
                                  LucideIcons.trash2,
                                  size: 20,
                                  color: Colors.redAccent,
                                ),
                                label: const Text(
                                  'Delete Download',
                                  style: TextStyle(color: Colors.redAccent),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: Colors.redAccent.withValues(alpha: 0.3),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ),
                        ] else ...[
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 56,
                                  child: OutlinedButton.icon(
                                    onPressed: () => libraryNotifier
                                        .addToLibrary(widget.bookId),
                                    icon: const Icon(
                                      LucideIcons.library,
                                      size: 20,
                                    ),
                                    label: const Text('Add to Wishlist'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side: BorderSide(
                                        color: Colors.grey[800]!,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: SizedBox(
                                  height: 56,
                                  child: ElevatedButton(
                                    onPressed: _startPurchase,
                                    child: Text(
                                      'Buy ₹${price.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],

                        const SizedBox(height: 40),

                        // Description
                        const Text(
                          'Synopsis',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.bookData['description'] ??
                              'No description available.',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 16,
                            height: 1.6,
                          ),
                        ),

                        const SizedBox(height: 32),
                        const Divider(color: Colors.white10),
                        const SizedBox(height: 24),

                        // Reviews Section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Reviews',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.5,
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ReviewsPage(
                                    bookId: widget.bookId,
                                    bookTitle: widget.bookData['title'] ?? '',
                                  ),
                                ),
                              ),
                              child: Text(
                                'See All',
                                style: TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildReviewsPreview(context, primaryColor),

                        const SizedBox(height: 32),
                        const Divider(color: Colors.white10),
                        const SizedBox(height: 24),

                        // Extra Info
                        if (widget.bookData['publisher'] != null) ...[
                          _buildInfoRow(
                            'Publisher',
                            widget.bookData['publisher'],
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (widget.bookData['isbn'] != null) ...[
                          _buildInfoRow('ISBN', widget.bookData['isbn']),
                          const SizedBox(height: 16),
                        ],
                        if (widget.bookData['language'] != null) ...[
                          _buildInfoRow(
                            'Language',
                            widget.bookData['language'],
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (widget.bookData['releaseDate'] != null) ...[
                          _buildInfoRow(
                            'Released',
                            widget.bookData['releaseDate'],
                          ),
                          const SizedBox(height: 40),
                        ],
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  void _showDeleteDownloadDialog(
    BuildContext context,
    DownloadNotifier notifier,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2E),
        title: const Text(
          'Delete Download?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to delete this book from your device? You will need to download it again to read offline.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              notifier.deleteBook(widget.bookId);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(
    IconData icon,
    String title,
    String subtitle,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: TextStyle(color: Colors.grey[500], fontSize: 13)),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: TextStyle(color: Colors.grey[500], fontSize: 15),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Widget _buildReviewsPreview(BuildContext context, Color primaryColor) {
    final reviewsAsync = ref.watch(reviewsProvider(widget.bookId));
    final avgRatingAsync = ref.watch(averageRatingProvider(widget.bookId));

    return reviewsAsync.when(
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (e, _) => Text(
        'Could not load reviews',
        style: TextStyle(color: Colors.grey[500]),
      ),
      data: (reviews) {
        final avgRating = avgRatingAsync.value ?? 0.0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Average rating row
            Row(
              children: [
                ...List.generate(
                  5,
                  (i) => Icon(
                    LucideIcons.star,
                    size: 20,
                    color: i < avgRating.round()
                        ? Colors.amber
                        : Colors.grey[700],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  avgRating > 0
                      ? '${avgRating.toStringAsFixed(1)} (${reviews.length} reviews)'
                      : 'No reviews yet',
                  style: TextStyle(color: Colors.grey[400], fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Show first 2 reviews
            if (reviews.isEmpty)
              OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReviewsPage(
                      bookId: widget.bookId,
                      bookTitle: widget.bookData['title'] ?? '',
                    ),
                  ),
                ),
                icon: const Icon(LucideIcons.edit, size: 16),
                label: const Text('Be the first to review'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryColor,
                  side: BorderSide(color: primaryColor.withAlpha(80)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              )
            else
              ...reviews
                  .take(2)
                  .map(
                    (r) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withAlpha(13)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                r.userName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const Spacer(),
                              ...List.generate(
                                5,
                                (i) => Icon(
                                  LucideIcons.star,
                                  size: 12,
                                  color: i < r.rating.round()
                                      ? Colors.amber
                                      : Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                          if (r.text.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              r.text,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
          ],
        );
      },
    );
  }
}
