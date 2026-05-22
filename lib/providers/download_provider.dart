import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/download_service.dart';

final downloadServiceProvider = Provider<DownloadService>((ref) {
  return DownloadService();
});

enum DownloadStatus { notDownloaded, downloading, downloaded }

class DownloadState {
  final DownloadStatus status;
  final double progress;
  final String? localPath;

  const DownloadState({
    required this.status,
    this.progress = 0.0,
    this.localPath,
  });

  DownloadState copyWith({
    DownloadStatus? status,
    double? progress,
    String? localPath,
  }) {
    return DownloadState(
      status: status ?? this.status,
      progress: progress ?? this.progress,
      localPath: localPath ?? this.localPath,
    );
  }
}

class DownloadNotifier extends StateNotifier<Map<String, DownloadState>> {
  final DownloadService _downloadService;

  DownloadNotifier(this._downloadService) : super({});

  /// Initializes the state for a specific book by checking if it already exists on disk.
  Future<void> checkDownloadStatus(String bookId) async {
    final isDownloaded = await _downloadService.isBookDownloaded(bookId);
    if (isDownloaded) {
      final path = await _downloadService.getLocalPdfPath(bookId);
      state = {
        ...state,
        bookId: DownloadState(status: DownloadStatus.downloaded, progress: 1.0, localPath: path),
      };
    } else {
      state = {
        ...state,
        bookId: const DownloadState(status: DownloadStatus.notDownloaded),
      };
    }
  }

  /// Initiates a download for a book.
  Future<void> downloadBook(String bookId, String url) async {
    state = {
      ...state,
      bookId: const DownloadState(status: DownloadStatus.downloading, progress: 0.0),
    };

    try {
      final path = await _downloadService.downloadBook(
        bookId: bookId,
        url: url,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = received / total;
            state = {
              ...state,
              bookId: DownloadState(status: DownloadStatus.downloading, progress: progress),
            };
          }
        },
      );

      state = {
        ...state,
        bookId: DownloadState(status: DownloadStatus.downloaded, progress: 1.0, localPath: path),
      };
    } catch (e) {
      // Revert to notDownloaded on failure
      state = {
        ...state,
        bookId: const DownloadState(status: DownloadStatus.notDownloaded),
      };
    }
  }

  /// Deletes a downloaded book.
  Future<void> deleteBook(String bookId) async {
    await _downloadService.deleteDownloadedBook(bookId);
    state = {
      ...state,
      bookId: const DownloadState(status: DownloadStatus.notDownloaded),
    };
  }
}

final downloadProvider = StateNotifierProvider<DownloadNotifier, Map<String, DownloadState>>((ref) {
  final downloadService = ref.watch(downloadServiceProvider);
  return DownloadNotifier(downloadService);
});
