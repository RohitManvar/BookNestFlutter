import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'book_provider.dart';
import 'library_provider.dart';

class Recommendations {
  const Recommendations(this.reason, this.books);

  /// Shelf title that says why these were picked.
  final String reason;
  final List<Book> books;
}

/// Unread books in genres the reader has shown interest in, favourite first:
/// read books count most, then saved ones and genres picked at sign-up.
Recommendations recommend(List<Book> books, UserDataState user) {
  final known = {...user.library, ...user.completed};
  final weight = <String, int>{};
  for (final b in books) {
    if (known.contains(b.id)) {
      weight.update(b.category, (n) => n + 2, ifAbsent: () => 2);
    }
    if (user.favorites.contains(b.id)) {
      weight.update(b.category, (n) => n + 1, ifAbsent: () => 1);
    }
  }
  for (final g in user.genres) {
    weight.update(g, (n) => n + 1, ifAbsent: () => 1);
  }
  final fresh = books.where((b) => !known.contains(b.id)).toList();
  final genres =
      weight.keys.where((g) => fresh.any((b) => b.category == g)).toList()
        ..sort((a, b) => weight[b]!.compareTo(weight[a]!));
  if (genres.isEmpty) return Recommendations('Good places to start', fresh);

  final picks = [
    for (final g in genres.take(2)) ...fresh.where((b) => b.category == g),
  ];
  final reason = genres.length == 1
      ? 'Because you like ${genres.first}'
      : 'Because you like ${genres[0]} and ${genres[1]}';
  return Recommendations(reason, picks);
}

final recommendationProvider = Provider<Recommendations>((ref) {
  final books = ref.watch(booksProvider).value ?? const [];
  return recommend(books, ref.watch(userDataProvider));
});
