import 'package:freezed_annotation/freezed_annotation.dart';

part 'diary_entry.freezed.dart';
part 'diary_entry.g.dart';

enum DiaryMood { happy, calm, thoughtful, sad, excited, grateful }

@freezed
abstract class DiaryEntry with _$DiaryEntry {
  const factory DiaryEntry({
    required String id,
    required String userId,
    required String title,
    required String body,
    required String createdAt,
    required String updatedAt,
    @Default(DiaryMood.calm) DiaryMood mood,
    String? linkedBookId,
    String? linkedBookTitle,
    int? linkedPageNumber,
    String? quote,

    /// How many times the quote has been remembered, and the day (yyyy-MM-dd)
    /// it next comes back. See `recall.dart`.
    @Default(0) int recallStep,
    String? recallDue,
  }) = _DiaryEntry;

  factory DiaryEntry.fromJson(Map<String, dynamic> json) =>
      _$DiaryEntryFromJson(json);

  factory DiaryEntry.fromMap(String key, Map<dynamic, dynamic> data) =>
      DiaryEntry(
        id: key,
        userId: data['userId']?.toString() ?? '',
        title: data['title']?.toString() ?? '',
        body: data['body']?.toString() ?? '',
        createdAt: data['createdAt']?.toString() ?? '',
        updatedAt: data['updatedAt']?.toString() ?? '',
        mood: DiaryMood.values.firstWhere(
          (m) => m.name == data['mood']?.toString(),
          orElse: () => DiaryMood.calm,
        ),
        linkedBookId: data['linkedBookId']?.toString(),
        linkedBookTitle: data['linkedBookTitle']?.toString(),
        linkedPageNumber: data['linkedPageNumber'] != null
            ? int.tryParse(data['linkedPageNumber'].toString())
            : null,
        quote: data['quote']?.toString(),
        recallStep: int.tryParse('${data['recallStep']}') ?? 0,
        recallDue: data['recallDue']?.toString(),
      );

  factory DiaryEntry.empty(String userId) => DiaryEntry(
        id: '',
        userId: userId,
        title: '',
        body: '',
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
        mood: DiaryMood.calm,
      );
}

extension DiaryMoodExtension on DiaryMood {
  String get emoji {
    switch (this) {
      case DiaryMood.happy:
        return '😊';
      case DiaryMood.calm:
        return '😌';
      case DiaryMood.thoughtful:
        return '🤔';
      case DiaryMood.sad:
        return '😔';
      case DiaryMood.excited:
        return '🤩';
      case DiaryMood.grateful:
        return '🙏';
    }
  }

  String get label {
    switch (this) {
      case DiaryMood.happy:
        return 'Happy';
      case DiaryMood.calm:
        return 'Calm';
      case DiaryMood.thoughtful:
        return 'Thoughtful';
      case DiaryMood.sad:
        return 'Sad';
      case DiaryMood.excited:
        return 'Excited';
      case DiaryMood.grateful:
        return 'Grateful';
    }
  }
}
