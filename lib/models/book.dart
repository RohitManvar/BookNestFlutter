import 'package:freezed_annotation/freezed_annotation.dart';

part 'book.freezed.dart';
part 'book.g.dart';

@freezed
abstract class Book with _$Book {
  const factory Book({
    required String id,
    required String title,
    required String author,
    required String category,
    required String coverUrl,
    String? pdfUrl,
    String? description,
    @Default(false) bool isFree,
    @Default(0.0) double price,
    @Default(0.0) double listPrice,
    @Default(0.0) double rating,
    @Default(0) int reviews,
    @Default(0) int pages,
    String? releaseDate,
    String? publisher,
    String? isbn,
    String? language,
    String? readTime,
    String? series,
  }) = _Book;

  factory Book.fromJson(Map<String, dynamic> json) => _$BookFromJson(json);

  /// Parses Firebase Realtime Database data where types may be dynamic/mixed.
  factory Book.fromMap(String id, Map<String, dynamic> map) => Book(
        id: id,
        title: map['title']?.toString() ?? 'Unknown Title',
        author: map['author']?.toString() ?? 'Unknown Author',
        category: map['category']?.toString() ?? 'Uncategorized',
        coverUrl: map['coverUrl']?.toString() ?? '',
        pdfUrl: map['pdfUrl']?.toString(),
        description: map['description']?.toString(),
        isFree: map['isFree'] == true ||
            map['isFree']?.toString().toLowerCase() == 'true',
        price: _parseDouble(map['price']),
        listPrice: _parseDouble(map['listPrice']),
        rating: _parseDouble(map['rating']),
        reviews: _parseInt(map['reviews']),
        pages: _parseInt(map['pages']),
        releaseDate: map['releaseDate']?.toString(),
        publisher: map['publisher']?.toString(),
        isbn: map['isbn']?.toString(),
        language: map['language']?.toString(),
        readTime: map['readTime']?.toString(),
        series: map['series']?.toString(),
      );
}

double _parseDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}
