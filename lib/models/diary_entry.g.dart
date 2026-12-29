// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diary_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DiaryEntry _$DiaryEntryFromJson(Map<String, dynamic> json) => _DiaryEntry(
  id: json['id'] as String,
  userId: json['userId'] as String,
  title: json['title'] as String,
  body: json['body'] as String,
  createdAt: json['createdAt'] as String,
  updatedAt: json['updatedAt'] as String,
  mood: $enumDecodeNullable(_$DiaryMoodEnumMap, json['mood']) ?? DiaryMood.calm,
  linkedBookId: json['linkedBookId'] as String?,
  linkedBookTitle: json['linkedBookTitle'] as String?,
  linkedPageNumber: (json['linkedPageNumber'] as num?)?.toInt(),
  quote: json['quote'] as String?,
  recallStep: (json['recallStep'] as num?)?.toInt() ?? 0,
  recallDue: json['recallDue'] as String?,
);

Map<String, dynamic> _$DiaryEntryToJson(_DiaryEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'title': instance.title,
      'body': instance.body,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
      'mood': _$DiaryMoodEnumMap[instance.mood]!,
      'linkedBookId': instance.linkedBookId,
      'linkedBookTitle': instance.linkedBookTitle,
      'linkedPageNumber': instance.linkedPageNumber,
      'quote': instance.quote,
      'recallStep': instance.recallStep,
      'recallDue': instance.recallDue,
    };

const _$DiaryMoodEnumMap = {
  DiaryMood.happy: 'happy',
  DiaryMood.calm: 'calm',
  DiaryMood.thoughtful: 'thoughtful',
  DiaryMood.sad: 'sad',
  DiaryMood.excited: 'excited',
  DiaryMood.grateful: 'grateful',
};
