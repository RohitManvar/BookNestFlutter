import 'package:flutter/foundation.dart';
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

class DownloadNotifier extends Notifier<Map<String, DownloadState>> {
  @override
  Map<String, DownloadState> build() => {};

  DownloadService get _downloadService => ref.read(downloadServiceProvider);

  Future<void> checkDownloadStatus(String bookId) async {
    if (kIsWeb) return; // No file system in the browser.
    final isDownloaded = await _downloadService.isBookDownloaded(bookId);
    if (isDownloaded) {
      final path = await _downloadService.getLocalPdfPath(bookId);
      state = {
        ...state,
        bookId: DownloadState(
          status: DownloadStatus.downloaded,
          progress: 1.0,
          localPath: path,
        ),
      };
    } else {
      state = {
        ...state,
        bookId: const DownloadState(status: DownloadStatus.notDownloaded),
      };
    }
  }

  /// Returns false when the download failed.
  Future<bool> downloadBook(String bookId, String url) async {
    state = {
      ...state,
      bookId: const DownloadState(
        status: DownloadStatus.downloading,
        progress: 0.0,
      ),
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
              bookId: DownloadState(
                status: DownloadStatus.downloading,
                progress: progress,
              ),
            };
          }
        },
      );

      state = {
        ...state,
        bookId: DownloadState(
          status: DownloadStatus.downloaded,
          progress: 1.0,
          localPath: path,
        ),
      };
      return true;
    } catch (e) {
      // A partial file would otherwise look like a finished download.
      await _downloadService.deleteDownloadedBook(bookId);
      state = {
        ...state,
        bookId: const DownloadState(status: DownloadStatus.notDownloaded),
      };
      return false;
    }
  }

  Future<void> deleteBook(String bookId) async {
    await _downloadService.deleteDownloadedBook(bookId);
    state = {
      ...state,
      bookId: const DownloadState(status: DownloadStatus.notDownloaded),
    };
  }
}

final downloadProvider =
    NotifierProvider<DownloadNotifier, Map<String, DownloadState>>(
      DownloadNotifier.new,
    );
