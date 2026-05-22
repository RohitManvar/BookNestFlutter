/// Centralized constants for the BookNest application.
/// All Firebase paths, dimension values, and reusable strings live here.
library;

// ---------------------------------------------------------------------------
// Firebase Realtime Database Paths
// ---------------------------------------------------------------------------
const String kBooksPath = 'books';
const String kUsersPath = 'users';
const String kFavoritesSubpath = 'favorites';
const String kLibrarySubpath = 'library';
const String kCompletedSubpath = 'completed';

String userFavoritesPath(String userId) => '$kUsersPath/$userId/$kFavoritesSubpath';
String userLibraryPath(String userId) => '$kUsersPath/$userId/$kLibrarySubpath';
String userCompletedPath(String userId) => '$kUsersPath/$userId/$kCompletedSubpath';
String bookPath(String bookId) => '$kBooksPath/$bookId';
String userFavoriteBookPath(String userId, String bookId) =>
    '${userFavoritesPath(userId)}/$bookId';
String userLibraryBookPath(String userId, String bookId) =>
    '${userLibraryPath(userId)}/$bookId';

// ---------------------------------------------------------------------------
// UI Constants
// ---------------------------------------------------------------------------
const double kDefaultPadding = 16.0;
const double kBookCoverWidth = 140.0;
const double kBookCoverHeight = 200.0;
const double kBookListHeight = 220.0;

// ---------------------------------------------------------------------------
// App Info
// ---------------------------------------------------------------------------
const String kAppName = 'BookNest';
const String kAppVersion = '1.0.0';
const String kAppDescription = 'BookNest is your personal eBook reader application.';
