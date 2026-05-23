// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'book_review.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BookReview {

 String get reviewId; String get userId; String get userName; double get rating; String get text; String get createdAt;
/// Create a copy of BookReview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookReviewCopyWith<BookReview> get copyWith => _$BookReviewCopyWithImpl<BookReview>(this as BookReview, _$identity);

  /// Serializes this BookReview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookReview&&(identical(other.reviewId, reviewId) || other.reviewId == reviewId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.text, text) || other.text == text)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reviewId,userId,userName,rating,text,createdAt);

@override
String toString() {
  return 'BookReview(reviewId: $reviewId, userId: $userId, userName: $userName, rating: $rating, text: $text, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $BookReviewCopyWith<$Res>  {
  factory $BookReviewCopyWith(BookReview value, $Res Function(BookReview) _then) = _$BookReviewCopyWithImpl;
@useResult
$Res call({
 String reviewId, String userId, String userName, double rating, String text, String createdAt
});




}
/// @nodoc
class _$BookReviewCopyWithImpl<$Res>
    implements $BookReviewCopyWith<$Res> {
  _$BookReviewCopyWithImpl(this._self, this._then);

  final BookReview _self;
  final $Res Function(BookReview) _then;

/// Create a copy of BookReview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reviewId = null,Object? userId = null,Object? userName = null,Object? rating = null,Object? text = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
reviewId: null == reviewId ? _self.reviewId : reviewId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,userName: null == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BookReview].
extension BookReviewPatterns on BookReview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookReview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookReview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookReview value)  $default,){
final _that = this;
switch (_that) {
case _BookReview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookReview value)?  $default,){
final _that = this;
switch (_that) {
case _BookReview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String reviewId,  String userId,  String userName,  double rating,  String text,  String createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookReview() when $default != null:
return $default(_that.reviewId,_that.userId,_that.userName,_that.rating,_that.text,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String reviewId,  String userId,  String userName,  double rating,  String text,  String createdAt)  $default,) {final _that = this;
switch (_that) {
case _BookReview():
return $default(_that.reviewId,_that.userId,_that.userName,_that.rating,_that.text,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String reviewId,  String userId,  String userName,  double rating,  String text,  String createdAt)?  $default,) {final _that = this;
switch (_that) {
case _BookReview() when $default != null:
return $default(_that.reviewId,_that.userId,_that.userName,_that.rating,_that.text,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BookReview implements BookReview {
  const _BookReview({required this.reviewId, required this.userId, required this.userName, required this.rating, required this.text, required this.createdAt});
  factory _BookReview.fromJson(Map<String, dynamic> json) => _$BookReviewFromJson(json);

@override final  String reviewId;
@override final  String userId;
@override final  String userName;
@override final  double rating;
@override final  String text;
@override final  String createdAt;

/// Create a copy of BookReview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookReviewCopyWith<_BookReview> get copyWith => __$BookReviewCopyWithImpl<_BookReview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookReviewToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookReview&&(identical(other.reviewId, reviewId) || other.reviewId == reviewId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.text, text) || other.text == text)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reviewId,userId,userName,rating,text,createdAt);

@override
String toString() {
  return 'BookReview(reviewId: $reviewId, userId: $userId, userName: $userName, rating: $rating, text: $text, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$BookReviewCopyWith<$Res> implements $BookReviewCopyWith<$Res> {
  factory _$BookReviewCopyWith(_BookReview value, $Res Function(_BookReview) _then) = __$BookReviewCopyWithImpl;
@override @useResult
$Res call({
 String reviewId, String userId, String userName, double rating, String text, String createdAt
});




}
/// @nodoc
class __$BookReviewCopyWithImpl<$Res>
    implements _$BookReviewCopyWith<$Res> {
  __$BookReviewCopyWithImpl(this._self, this._then);

  final _BookReview _self;
  final $Res Function(_BookReview) _then;

/// Create a copy of BookReview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reviewId = null,Object? userId = null,Object? userName = null,Object? rating = null,Object? text = null,Object? createdAt = null,}) {
  return _then(_BookReview(
reviewId: null == reviewId ? _self.reviewId : reviewId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,userName: null == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
