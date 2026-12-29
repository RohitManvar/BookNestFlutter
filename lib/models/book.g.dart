// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'book.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Book _$BookFromJson(Map<String, dynamic> json) => _Book(
  id: json['id'] as String,
  title: json['title'] as String,
  author: json['author'] as String,
  category: json['category'] as String,
  coverUrl: json['coverUrl'] as String,
  pdfUrl: json['pdfUrl'] as String?,
  description: json['description'] as String?,
  isFree: json['isFree'] as bool? ?? false,
  price: (json['price'] as num?)?.toDouble() ?? 0.0,
  listPrice: (json['listPrice'] as num?)?.toDouble() ?? 0.0,
  rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
  reviews: (json['reviews'] as num?)?.toInt() ?? 0,
  pages: (json['pages'] as num?)?.toInt() ?? 0,
  releaseDate: json['releaseDate'] as String?,
  publisher: json['publisher'] as String?,
  isbn: json['isbn'] as String?,
  language: json['language'] as String?,
  readTime: json['readTime'] as String?,
  series: json['series'] as String?,
  words: (json['words'] as num?)?.toInt() ?? 0,
  chapters: (json['chapters'] as num?)?.toInt() ?? 0,
  year: (json['year'] as num?)?.toInt(),
  textAsset: json['textAsset'] as String?,
  coverAsset: json['coverAsset'] as String?,
  coverCredit: json['coverCredit'] as String?,
  coverAlign: (json['coverAlign'] as num?)?.toDouble() ?? 0.0,
  tint: json['tint'] as String?,
);

Map<String, dynamic> _$BookToJson(_Book instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'author': instance.author,
  'category': instance.category,
  'coverUrl': instance.coverUrl,
  'pdfUrl': instance.pdfUrl,
  'description': instance.description,
  'isFree': instance.isFree,
  'price': instance.price,
  'listPrice': instance.listPrice,
  'rating': instance.rating,
  'reviews': instance.reviews,
  'pages': instance.pages,
  'releaseDate': instance.releaseDate,
  'publisher': instance.publisher,
  'isbn': instance.isbn,
  'language': instance.language,
  'readTime': instance.readTime,
  'series': instance.series,
  'words': instance.words,
  'chapters': instance.chapters,
  'year': instance.year,
  'textAsset': instance.textAsset,
  'coverAsset': instance.coverAsset,
  'coverCredit': instance.coverCredit,
  'coverAlign': instance.coverAlign,
  'tint': instance.tint,
};
