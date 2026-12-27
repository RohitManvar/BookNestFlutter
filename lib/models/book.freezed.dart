// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'book.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Book {

 String get id; String get title; String get author; String get category; String get coverUrl; String? get pdfUrl; String? get description; bool get isFree; double get price; double get listPrice; double get rating; int get reviews; int get pages; String? get releaseDate; String? get publisher; String? get isbn; String? get language; String? get readTime; String? get series; int get words; int get chapters; int? get year;/// Bundled reflowable text. Books without it open in the PDF reader.
 String? get textAsset; String? get coverAsset; String? get coverCredit;/// Vertical focus of the cover art, from -1 (top) to 1 (bottom).
 double get coverAlign;/// Hex colour sampled from the cover, e.g. "#1F4A41".
 String? get tint;
/// Create a copy of Book
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookCopyWith<Book> get copyWith => _$BookCopyWithImpl<Book>(this as Book, _$identity);

  /// Serializes this Book to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Book&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.author, author) || other.author == author)&&(identical(other.category, category) || other.category == category)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.pdfUrl, pdfUrl) || other.pdfUrl == pdfUrl)&&(identical(other.description, description) || other.description == description)&&(identical(other.isFree, isFree) || other.isFree == isFree)&&(identical(other.price, price) || other.price == price)&&(identical(other.listPrice, listPrice) || other.listPrice == listPrice)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.reviews, reviews) || other.reviews == reviews)&&(identical(other.pages, pages) || other.pages == pages)&&(identical(other.releaseDate, releaseDate) || other.releaseDate == releaseDate)&&(identical(other.publisher, publisher) || other.publisher == publisher)&&(identical(other.isbn, isbn) || other.isbn == isbn)&&(identical(other.language, language) || other.language == language)&&(identical(other.readTime, readTime) || other.readTime == readTime)&&(identical(other.series, series) || other.series == series)&&(identical(other.words, words) || other.words == words)&&(identical(other.chapters, chapters) || other.chapters == chapters)&&(identical(other.year, year) || other.year == year)&&(identical(other.textAsset, textAsset) || other.textAsset == textAsset)&&(identical(other.coverAsset, coverAsset) || other.coverAsset == coverAsset)&&(identical(other.coverCredit, coverCredit) || other.coverCredit == coverCredit)&&(identical(other.coverAlign, coverAlign) || other.coverAlign == coverAlign)&&(identical(other.tint, tint) || other.tint == tint));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,title,author,category,coverUrl,pdfUrl,description,isFree,price,listPrice,rating,reviews,pages,releaseDate,publisher,isbn,language,readTime,series,words,chapters,year,textAsset,coverAsset,coverCredit,coverAlign,tint]);

@override
String toString() {
  return 'Book(id: $id, title: $title, author: $author, category: $category, coverUrl: $coverUrl, pdfUrl: $pdfUrl, description: $description, isFree: $isFree, price: $price, listPrice: $listPrice, rating: $rating, reviews: $reviews, pages: $pages, releaseDate: $releaseDate, publisher: $publisher, isbn: $isbn, language: $language, readTime: $readTime, series: $series, words: $words, chapters: $chapters, year: $year, textAsset: $textAsset, coverAsset: $coverAsset, coverCredit: $coverCredit, coverAlign: $coverAlign, tint: $tint)';
}


}

/// @nodoc
abstract mixin class $BookCopyWith<$Res>  {
  factory $BookCopyWith(Book value, $Res Function(Book) _then) = _$BookCopyWithImpl;
@useResult
$Res call({
 String id, String title, String author, String category, String coverUrl, String? pdfUrl, String? description, bool isFree, double price, double listPrice, double rating, int reviews, int pages, String? releaseDate, String? publisher, String? isbn, String? language, String? readTime, String? series, int words, int chapters, int? year, String? textAsset, String? coverAsset, String? coverCredit, double coverAlign, String? tint
});




}
/// @nodoc
class _$BookCopyWithImpl<$Res>
    implements $BookCopyWith<$Res> {
  _$BookCopyWithImpl(this._self, this._then);

  final Book _self;
  final $Res Function(Book) _then;

/// Create a copy of Book
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? author = null,Object? category = null,Object? coverUrl = null,Object? pdfUrl = freezed,Object? description = freezed,Object? isFree = null,Object? price = null,Object? listPrice = null,Object? rating = null,Object? reviews = null,Object? pages = null,Object? releaseDate = freezed,Object? publisher = freezed,Object? isbn = freezed,Object? language = freezed,Object? readTime = freezed,Object? series = freezed,Object? words = null,Object? chapters = null,Object? year = freezed,Object? textAsset = freezed,Object? coverAsset = freezed,Object? coverCredit = freezed,Object? coverAlign = null,Object? tint = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,coverUrl: null == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String,pdfUrl: freezed == pdfUrl ? _self.pdfUrl : pdfUrl // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,isFree: null == isFree ? _self.isFree : isFree // ignore: cast_nullable_to_non_nullable
as bool,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,listPrice: null == listPrice ? _self.listPrice : listPrice // ignore: cast_nullable_to_non_nullable
as double,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double,reviews: null == reviews ? _self.reviews : reviews // ignore: cast_nullable_to_non_nullable
as int,pages: null == pages ? _self.pages : pages // ignore: cast_nullable_to_non_nullable
as int,releaseDate: freezed == releaseDate ? _self.releaseDate : releaseDate // ignore: cast_nullable_to_non_nullable
as String?,publisher: freezed == publisher ? _self.publisher : publisher // ignore: cast_nullable_to_non_nullable
as String?,isbn: freezed == isbn ? _self.isbn : isbn // ignore: cast_nullable_to_non_nullable
as String?,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,readTime: freezed == readTime ? _self.readTime : readTime // ignore: cast_nullable_to_non_nullable
as String?,series: freezed == series ? _self.series : series // ignore: cast_nullable_to_non_nullable
as String?,words: null == words ? _self.words : words // ignore: cast_nullable_to_non_nullable
as int,chapters: null == chapters ? _self.chapters : chapters // ignore: cast_nullable_to_non_nullable
as int,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,textAsset: freezed == textAsset ? _self.textAsset : textAsset // ignore: cast_nullable_to_non_nullable
as String?,coverAsset: freezed == coverAsset ? _self.coverAsset : coverAsset // ignore: cast_nullable_to_non_nullable
as String?,coverCredit: freezed == coverCredit ? _self.coverCredit : coverCredit // ignore: cast_nullable_to_non_nullable
as String?,coverAlign: null == coverAlign ? _self.coverAlign : coverAlign // ignore: cast_nullable_to_non_nullable
as double,tint: freezed == tint ? _self.tint : tint // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Book].
extension BookPatterns on Book {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Book value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Book() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Book value)  $default,){
final _that = this;
switch (_that) {
case _Book():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Book value)?  $default,){
final _that = this;
switch (_that) {
case _Book() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String author,  String category,  String coverUrl,  String? pdfUrl,  String? description,  bool isFree,  double price,  double listPrice,  double rating,  int reviews,  int pages,  String? releaseDate,  String? publisher,  String? isbn,  String? language,  String? readTime,  String? series,  int words,  int chapters,  int? year,  String? textAsset,  String? coverAsset,  String? coverCredit,  double coverAlign,  String? tint)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Book() when $default != null:
return $default(_that.id,_that.title,_that.author,_that.category,_that.coverUrl,_that.pdfUrl,_that.description,_that.isFree,_that.price,_that.listPrice,_that.rating,_that.reviews,_that.pages,_that.releaseDate,_that.publisher,_that.isbn,_that.language,_that.readTime,_that.series,_that.words,_that.chapters,_that.year,_that.textAsset,_that.coverAsset,_that.coverCredit,_that.coverAlign,_that.tint);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String author,  String category,  String coverUrl,  String? pdfUrl,  String? description,  bool isFree,  double price,  double listPrice,  double rating,  int reviews,  int pages,  String? releaseDate,  String? publisher,  String? isbn,  String? language,  String? readTime,  String? series,  int words,  int chapters,  int? year,  String? textAsset,  String? coverAsset,  String? coverCredit,  double coverAlign,  String? tint)  $default,) {final _that = this;
switch (_that) {
case _Book():
return $default(_that.id,_that.title,_that.author,_that.category,_that.coverUrl,_that.pdfUrl,_that.description,_that.isFree,_that.price,_that.listPrice,_that.rating,_that.reviews,_that.pages,_that.releaseDate,_that.publisher,_that.isbn,_that.language,_that.readTime,_that.series,_that.words,_that.chapters,_that.year,_that.textAsset,_that.coverAsset,_that.coverCredit,_that.coverAlign,_that.tint);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String author,  String category,  String coverUrl,  String? pdfUrl,  String? description,  bool isFree,  double price,  double listPrice,  double rating,  int reviews,  int pages,  String? releaseDate,  String? publisher,  String? isbn,  String? language,  String? readTime,  String? series,  int words,  int chapters,  int? year,  String? textAsset,  String? coverAsset,  String? coverCredit,  double coverAlign,  String? tint)?  $default,) {final _that = this;
switch (_that) {
case _Book() when $default != null:
return $default(_that.id,_that.title,_that.author,_that.category,_that.coverUrl,_that.pdfUrl,_that.description,_that.isFree,_that.price,_that.listPrice,_that.rating,_that.reviews,_that.pages,_that.releaseDate,_that.publisher,_that.isbn,_that.language,_that.readTime,_that.series,_that.words,_that.chapters,_that.year,_that.textAsset,_that.coverAsset,_that.coverCredit,_that.coverAlign,_that.tint);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Book extends Book {
  const _Book({required this.id, required this.title, required this.author, required this.category, required this.coverUrl, this.pdfUrl, this.description, this.isFree = false, this.price = 0.0, this.listPrice = 0.0, this.rating = 0.0, this.reviews = 0, this.pages = 0, this.releaseDate, this.publisher, this.isbn, this.language, this.readTime, this.series, this.words = 0, this.chapters = 0, this.year, this.textAsset, this.coverAsset, this.coverCredit, this.coverAlign = 0.0, this.tint}): super._();
  factory _Book.fromJson(Map<String, dynamic> json) => _$BookFromJson(json);

@override final  String id;
@override final  String title;
@override final  String author;
@override final  String category;
@override final  String coverUrl;
@override final  String? pdfUrl;
@override final  String? description;
@override@JsonKey() final  bool isFree;
@override@JsonKey() final  double price;
@override@JsonKey() final  double listPrice;
@override@JsonKey() final  double rating;
@override@JsonKey() final  int reviews;
@override@JsonKey() final  int pages;
@override final  String? releaseDate;
@override final  String? publisher;
@override final  String? isbn;
@override final  String? language;
@override final  String? readTime;
@override final  String? series;
@override@JsonKey() final  int words;
@override@JsonKey() final  int chapters;
@override final  int? year;
/// Bundled reflowable text. Books without it open in the PDF reader.
@override final  String? textAsset;
@override final  String? coverAsset;
@override final  String? coverCredit;
/// Vertical focus of the cover art, from -1 (top) to 1 (bottom).
@override@JsonKey() final  double coverAlign;
/// Hex colour sampled from the cover, e.g. "#1F4A41".
@override final  String? tint;

/// Create a copy of Book
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookCopyWith<_Book> get copyWith => __$BookCopyWithImpl<_Book>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Book&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.author, author) || other.author == author)&&(identical(other.category, category) || other.category == category)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.pdfUrl, pdfUrl) || other.pdfUrl == pdfUrl)&&(identical(other.description, description) || other.description == description)&&(identical(other.isFree, isFree) || other.isFree == isFree)&&(identical(other.price, price) || other.price == price)&&(identical(other.listPrice, listPrice) || other.listPrice == listPrice)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.reviews, reviews) || other.reviews == reviews)&&(identical(other.pages, pages) || other.pages == pages)&&(identical(other.releaseDate, releaseDate) || other.releaseDate == releaseDate)&&(identical(other.publisher, publisher) || other.publisher == publisher)&&(identical(other.isbn, isbn) || other.isbn == isbn)&&(identical(other.language, language) || other.language == language)&&(identical(other.readTime, readTime) || other.readTime == readTime)&&(identical(other.series, series) || other.series == series)&&(identical(other.words, words) || other.words == words)&&(identical(other.chapters, chapters) || other.chapters == chapters)&&(identical(other.year, year) || other.year == year)&&(identical(other.textAsset, textAsset) || other.textAsset == textAsset)&&(identical(other.coverAsset, coverAsset) || other.coverAsset == coverAsset)&&(identical(other.coverCredit, coverCredit) || other.coverCredit == coverCredit)&&(identical(other.coverAlign, coverAlign) || other.coverAlign == coverAlign)&&(identical(other.tint, tint) || other.tint == tint));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,title,author,category,coverUrl,pdfUrl,description,isFree,price,listPrice,rating,reviews,pages,releaseDate,publisher,isbn,language,readTime,series,words,chapters,year,textAsset,coverAsset,coverCredit,coverAlign,tint]);

@override
String toString() {
  return 'Book(id: $id, title: $title, author: $author, category: $category, coverUrl: $coverUrl, pdfUrl: $pdfUrl, description: $description, isFree: $isFree, price: $price, listPrice: $listPrice, rating: $rating, reviews: $reviews, pages: $pages, releaseDate: $releaseDate, publisher: $publisher, isbn: $isbn, language: $language, readTime: $readTime, series: $series, words: $words, chapters: $chapters, year: $year, textAsset: $textAsset, coverAsset: $coverAsset, coverCredit: $coverCredit, coverAlign: $coverAlign, tint: $tint)';
}


}

/// @nodoc
abstract mixin class _$BookCopyWith<$Res> implements $BookCopyWith<$Res> {
  factory _$BookCopyWith(_Book value, $Res Function(_Book) _then) = __$BookCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String author, String category, String coverUrl, String? pdfUrl, String? description, bool isFree, double price, double listPrice, double rating, int reviews, int pages, String? releaseDate, String? publisher, String? isbn, String? language, String? readTime, String? series, int words, int chapters, int? year, String? textAsset, String? coverAsset, String? coverCredit, double coverAlign, String? tint
});




}
/// @nodoc
class __$BookCopyWithImpl<$Res>
    implements _$BookCopyWith<$Res> {
  __$BookCopyWithImpl(this._self, this._then);

  final _Book _self;
  final $Res Function(_Book) _then;

/// Create a copy of Book
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? author = null,Object? category = null,Object? coverUrl = null,Object? pdfUrl = freezed,Object? description = freezed,Object? isFree = null,Object? price = null,Object? listPrice = null,Object? rating = null,Object? reviews = null,Object? pages = null,Object? releaseDate = freezed,Object? publisher = freezed,Object? isbn = freezed,Object? language = freezed,Object? readTime = freezed,Object? series = freezed,Object? words = null,Object? chapters = null,Object? year = freezed,Object? textAsset = freezed,Object? coverAsset = freezed,Object? coverCredit = freezed,Object? coverAlign = null,Object? tint = freezed,}) {
  return _then(_Book(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,coverUrl: null == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String,pdfUrl: freezed == pdfUrl ? _self.pdfUrl : pdfUrl // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,isFree: null == isFree ? _self.isFree : isFree // ignore: cast_nullable_to_non_nullable
as bool,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,listPrice: null == listPrice ? _self.listPrice : listPrice // ignore: cast_nullable_to_non_nullable
as double,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double,reviews: null == reviews ? _self.reviews : reviews // ignore: cast_nullable_to_non_nullable
as int,pages: null == pages ? _self.pages : pages // ignore: cast_nullable_to_non_nullable
as int,releaseDate: freezed == releaseDate ? _self.releaseDate : releaseDate // ignore: cast_nullable_to_non_nullable
as String?,publisher: freezed == publisher ? _self.publisher : publisher // ignore: cast_nullable_to_non_nullable
as String?,isbn: freezed == isbn ? _self.isbn : isbn // ignore: cast_nullable_to_non_nullable
as String?,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,readTime: freezed == readTime ? _self.readTime : readTime // ignore: cast_nullable_to_non_nullable
as String?,series: freezed == series ? _self.series : series // ignore: cast_nullable_to_non_nullable
as String?,words: null == words ? _self.words : words // ignore: cast_nullable_to_non_nullable
as int,chapters: null == chapters ? _self.chapters : chapters // ignore: cast_nullable_to_non_nullable
as int,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,textAsset: freezed == textAsset ? _self.textAsset : textAsset // ignore: cast_nullable_to_non_nullable
as String?,coverAsset: freezed == coverAsset ? _self.coverAsset : coverAsset // ignore: cast_nullable_to_non_nullable
as String?,coverCredit: freezed == coverCredit ? _self.coverCredit : coverCredit // ignore: cast_nullable_to_non_nullable
as String?,coverAlign: null == coverAlign ? _self.coverAlign : coverAlign // ignore: cast_nullable_to_non_nullable
as double,tint: freezed == tint ? _self.tint : tint // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
