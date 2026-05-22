import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

class DownloadService {
  final Dio _dio = Dio();

  /// Gets the local path where a book's PDF should be saved.
  Future<String> getLocalPdfPath(String bookId) async {
    final dir = await getApplicationDocumentsDirectory();
    final booksDir = Directory('${dir.path}/books');
    if (!await booksDir.exists()) {
      await booksDir.create(recursive: true);
    }
    return '${booksDir.path}/$bookId.pdf';
  }

  /// Checks if a book is already downloaded.
  Future<bool> isBookDownloaded(String bookId) async {
    final path = await getLocalPdfPath(bookId);
    final file = File(path);
    return await file.exists();
  }

  /// Downloads a PDF from the given URL and saves it to local storage.
  /// Reports progress via the [onReceiveProgress] callback.
  Future<String> downloadBook({
    required String bookId,
    required String url,
    required Function(int received, int total) onReceiveProgress,
  }) async {
    final savePath = await getLocalPdfPath(bookId);
    
    // If it already exists, delete it to ensure a fresh download
    final file = File(savePath);
    if (await file.exists()) {
      await file.delete();
    }

    await _dio.download(
      url,
      savePath,
      onReceiveProgress: onReceiveProgress,
    );

    return savePath;
  }

  /// Deletes a downloaded book from local storage.
  Future<void> deleteDownloadedBook(String bookId) async {
    final savePath = await getLocalPdfPath(bookId);
    final file = File(savePath);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
