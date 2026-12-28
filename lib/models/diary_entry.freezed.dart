// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'diary_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DiaryEntry {

 String get id; String get userId; String get title; String get body; String get createdAt; String get updatedAt; DiaryMood get mood; String? get linkedBookId; String? get linkedBookTitle; int? get linkedPageNumber; String? get quote;/// How many times the quote has been remembered, and the day (yyyy-MM-dd)
/// it next comes back. See `recall.dart`.
 int get recallStep; String? get recallDue;
/// Create a copy of DiaryEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiaryEntryCopyWith<DiaryEntry> get copyWith => _$DiaryEntryCopyWithImpl<DiaryEntry>(this as DiaryEntry, _$identity);

  /// Serializes this DiaryEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiaryEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.mood, mood) || other.mood == mood)&&(identical(other.linkedBookId, linkedBookId) || other.linkedBookId == linkedBookId)&&(identical(other.linkedBookTitle, linkedBookTitle) || other.linkedBookTitle == linkedBookTitle)&&(identical(other.linkedPageNumber, linkedPageNumber) || other.linkedPageNumber == linkedPageNumber)&&(identical(other.quote, quote) || other.quote == quote)&&(identical(other.recallStep, recallStep) || other.recallStep == recallStep)&&(identical(other.recallDue, recallDue) || other.recallDue == recallDue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,userId,title,body,createdAt,updatedAt,mood,linkedBookId,linkedBookTitle,linkedPageNumber,quote,recallStep,recallDue);

@override
String toString() {
  return 'DiaryEntry(id: $id, userId: $userId, title: $title, body: $body, createdAt: $createdAt, updatedAt: $updatedAt, mood: $mood, linkedBookId: $linkedBookId, linkedBookTitle: $linkedBookTitle, linkedPageNumber: $linkedPageNumber, quote: $quote, recallStep: $recallStep, recallDue: $recallDue)';
}


}

/// @nodoc
abstract mixin class $DiaryEntryCopyWith<$Res>  {
  factory $DiaryEntryCopyWith(DiaryEntry value, $Res Function(DiaryEntry) _then) = _$DiaryEntryCopyWithImpl;
@useResult
$Res call({
 String id, String userId, String title, String body, String createdAt, String updatedAt, DiaryMood mood, String? linkedBookId, String? linkedBookTitle, int? linkedPageNumber, String? quote, int recallStep, String? recallDue
});




}
/// @nodoc
class _$DiaryEntryCopyWithImpl<$Res>
    implements $DiaryEntryCopyWith<$Res> {
  _$DiaryEntryCopyWithImpl(this._self, this._then);

  final DiaryEntry _self;
  final $Res Function(DiaryEntry) _then;

/// Create a copy of DiaryEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? title = null,Object? body = null,Object? createdAt = null,Object? updatedAt = null,Object? mood = null,Object? linkedBookId = freezed,Object? linkedBookTitle = freezed,Object? linkedPageNumber = freezed,Object? quote = freezed,Object? recallStep = null,Object? recallDue = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,mood: null == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as DiaryMood,linkedBookId: freezed == linkedBookId ? _self.linkedBookId : linkedBookId // ignore: cast_nullable_to_non_nullable
as String?,linkedBookTitle: freezed == linkedBookTitle ? _self.linkedBookTitle : linkedBookTitle // ignore: cast_nullable_to_non_nullable
as String?,linkedPageNumber: freezed == linkedPageNumber ? _self.linkedPageNumber : linkedPageNumber // ignore: cast_nullable_to_non_nullable
as int?,quote: freezed == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as String?,recallStep: null == recallStep ? _self.recallStep : recallStep // ignore: cast_nullable_to_non_nullable
as int,recallDue: freezed == recallDue ? _self.recallDue : recallDue // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DiaryEntry].
extension DiaryEntryPatterns on DiaryEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiaryEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiaryEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiaryEntry value)  $default,){
final _that = this;
switch (_that) {
case _DiaryEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiaryEntry value)?  $default,){
final _that = this;
switch (_that) {
case _DiaryEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userId,  String title,  String body,  String createdAt,  String updatedAt,  DiaryMood mood,  String? linkedBookId,  String? linkedBookTitle,  int? linkedPageNumber,  String? quote,  int recallStep,  String? recallDue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiaryEntry() when $default != null:
return $default(_that.id,_that.userId,_that.title,_that.body,_that.createdAt,_that.updatedAt,_that.mood,_that.linkedBookId,_that.linkedBookTitle,_that.linkedPageNumber,_that.quote,_that.recallStep,_that.recallDue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userId,  String title,  String body,  String createdAt,  String updatedAt,  DiaryMood mood,  String? linkedBookId,  String? linkedBookTitle,  int? linkedPageNumber,  String? quote,  int recallStep,  String? recallDue)  $default,) {final _that = this;
switch (_that) {
case _DiaryEntry():
return $default(_that.id,_that.userId,_that.title,_that.body,_that.createdAt,_that.updatedAt,_that.mood,_that.linkedBookId,_that.linkedBookTitle,_that.linkedPageNumber,_that.quote,_that.recallStep,_that.recallDue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userId,  String title,  String body,  String createdAt,  String updatedAt,  DiaryMood mood,  String? linkedBookId,  String? linkedBookTitle,  int? linkedPageNumber,  String? quote,  int recallStep,  String? recallDue)?  $default,) {final _that = this;
switch (_that) {
case _DiaryEntry() when $default != null:
return $default(_that.id,_that.userId,_that.title,_that.body,_that.createdAt,_that.updatedAt,_that.mood,_that.linkedBookId,_that.linkedBookTitle,_that.linkedPageNumber,_that.quote,_that.recallStep,_that.recallDue);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DiaryEntry implements DiaryEntry {
  const _DiaryEntry({required this.id, required this.userId, required this.title, required this.body, required this.createdAt, required this.updatedAt, this.mood = DiaryMood.calm, this.linkedBookId, this.linkedBookTitle, this.linkedPageNumber, this.quote, this.recallStep = 0, this.recallDue});
  factory _DiaryEntry.fromJson(Map<String, dynamic> json) => _$DiaryEntryFromJson(json);

@override final  String id;
@override final  String userId;
@override final  String title;
@override final  String body;
@override final  String createdAt;
@override final  String updatedAt;
@override@JsonKey() final  DiaryMood mood;
@override final  String? linkedBookId;
@override final  String? linkedBookTitle;
@override final  int? linkedPageNumber;
@override final  String? quote;
/// How many times the quote has been remembered, and the day (yyyy-MM-dd)
/// it next comes back. See `recall.dart`.
@override@JsonKey() final  int recallStep;
@override final  String? recallDue;

/// Create a copy of DiaryEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiaryEntryCopyWith<_DiaryEntry> get copyWith => __$DiaryEntryCopyWithImpl<_DiaryEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiaryEntryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiaryEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.mood, mood) || other.mood == mood)&&(identical(other.linkedBookId, linkedBookId) || other.linkedBookId == linkedBookId)&&(identical(other.linkedBookTitle, linkedBookTitle) || other.linkedBookTitle == linkedBookTitle)&&(identical(other.linkedPageNumber, linkedPageNumber) || other.linkedPageNumber == linkedPageNumber)&&(identical(other.quote, quote) || other.quote == quote)&&(identical(other.recallStep, recallStep) || other.recallStep == recallStep)&&(identical(other.recallDue, recallDue) || other.recallDue == recallDue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,userId,title,body,createdAt,updatedAt,mood,linkedBookId,linkedBookTitle,linkedPageNumber,quote,recallStep,recallDue);

@override
String toString() {
  return 'DiaryEntry(id: $id, userId: $userId, title: $title, body: $body, createdAt: $createdAt, updatedAt: $updatedAt, mood: $mood, linkedBookId: $linkedBookId, linkedBookTitle: $linkedBookTitle, linkedPageNumber: $linkedPageNumber, quote: $quote, recallStep: $recallStep, recallDue: $recallDue)';
}


}

/// @nodoc
abstract mixin class _$DiaryEntryCopyWith<$Res> implements $DiaryEntryCopyWith<$Res> {
  factory _$DiaryEntryCopyWith(_DiaryEntry value, $Res Function(_DiaryEntry) _then) = __$DiaryEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String userId, String title, String body, String createdAt, String updatedAt, DiaryMood mood, String? linkedBookId, String? linkedBookTitle, int? linkedPageNumber, String? quote, int recallStep, String? recallDue
});




}
/// @nodoc
class __$DiaryEntryCopyWithImpl<$Res>
    implements _$DiaryEntryCopyWith<$Res> {
  __$DiaryEntryCopyWithImpl(this._self, this._then);

  final _DiaryEntry _self;
  final $Res Function(_DiaryEntry) _then;

/// Create a copy of DiaryEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? title = null,Object? body = null,Object? createdAt = null,Object? updatedAt = null,Object? mood = null,Object? linkedBookId = freezed,Object? linkedBookTitle = freezed,Object? linkedPageNumber = freezed,Object? quote = freezed,Object? recallStep = null,Object? recallDue = freezed,}) {
  return _then(_DiaryEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,mood: null == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as DiaryMood,linkedBookId: freezed == linkedBookId ? _self.linkedBookId : linkedBookId // ignore: cast_nullable_to_non_nullable
as String?,linkedBookTitle: freezed == linkedBookTitle ? _self.linkedBookTitle : linkedBookTitle // ignore: cast_nullable_to_non_nullable
as String?,linkedPageNumber: freezed == linkedPageNumber ? _self.linkedPageNumber : linkedPageNumber // ignore: cast_nullable_to_non_nullable
as int?,quote: freezed == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as String?,recallStep: null == recallStep ? _self.recallStep : recallStep // ignore: cast_nullable_to_non_nullable
as int,recallDue: freezed == recallDue ? _self.recallDue : recallDue // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
