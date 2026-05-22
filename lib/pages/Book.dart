/// Data model for a book in the BookNest app.
///
/// Use [Book.fromMap] to safely parse data coming from Firebase Realtime
/// Database. Every field handles `null` and type-mismatch gracefully.
class Book {
  final String id;
  final String title;
  final String author;
  final String category;
  final String coverUrl;
  final String? pdfUrl;
  final String? description;
  final bool isFree;
  final double price;
  final double listPrice;
  final double rating;
  final int reviews;
  final int pages;
  final String? releaseDate;
  final String? publisher;
  final String? isbn;
  final String? language;
  final String? readTime;
  final String? series;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.coverUrl,
    this.pdfUrl,
    this.description,
    required this.isFree,
    this.price = 0.0,
    this.listPrice = 0.0,
    this.rating = 0.0,
    this.reviews = 0,
    this.pages = 0,
    this.releaseDate,
    this.publisher,
    this.isbn,
    this.language,
    this.readTime,
    this.series,
  });

  factory Book.fromMap(String id, Map<String, dynamic> map) {
    return Book(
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

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'category': category,
      'coverUrl': coverUrl,
      'pdfUrl': pdfUrl,
      'description': description,
      'isFree': isFree,
      'price': price,
      'listPrice': listPrice,
      'rating': rating,
      'reviews': reviews,
      'pages': pages,
      'releaseDate': releaseDate,
      'publisher': publisher,
      'isbn': isbn,
      'language': language,
      'readTime': readTime,
      'series': series,
    };
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
