import 'dart:ui' show ImageFilter;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../models/book.dart';

/// Muted colours for books that do not come with a tint. All are dark enough
/// for white text.
const _fallbackTints = [
  Color(0xFF1F4A41),
  Color(0xFF3D4757),
  Color(0xFF6B3420),
  Color(0xFF4B4152),
  Color(0xFF454A22),
  Color(0xFF2F4B66),
];

/// The colour a book lends to the screens about it.
Color bookTint(Book book) {
  final hex = int.tryParse(book.tint?.replaceFirst('#', '') ?? '', radix: 16);
  if (hex != null) return Color(0xFF000000 | hex);
  final sum = book.id.codeUnits.fold(0, (a, b) => a + b);
  return _fallbackTints[sum % _fallbackTints.length];
}

/// A 2:3 cover. Bundled books are set as a painting above a title panel, books
/// with a cover URL show that image, and anything else gets a plain title cover.
class BookCover extends StatelessWidget {
  const BookCover(
    this.book, {
    super.key,
    required this.width,
    this.saved = false,
    this.tag,
  });

  final Book book;
  final double width;

  /// Hangs a bookmark ribbon from the top edge.
  final bool saved;

  /// Lets the cover travel to the next screen showing the same tag.
  final String? tag;

  @override
  Widget build(BuildContext context) => tag == null
      ? _cover(context)
      : Hero(
          tag: tag!,
          child: Material(
            type: MaterialType.transparency,
            child: _cover(context),
          ),
        );

  Widget _cover(BuildContext context) {
    final height = width * 1.5;
    final hasUrl = book.coverAsset == null && book.coverUrl.isNotEmpty;
    return Semantics(
      label: '${book.title} by ${book.author}${saved ? ', saved' : ''}',
      image: true,
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(width * .03),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .22),
                      blurRadius: width * .09,
                      offset: Offset(0, width * .035),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(width * .03),
                  child: hasUrl
                      ? CachedNetworkImage(
                          imageUrl: book.coverUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, _) =>
                              ColoredBox(color: bookTint(book)),
                          errorWidget: (_, _, _) => _designed(),
                        )
                      : _designed(),
                ),
              ),
            ),
            // Separates the cover from panels in its own colour.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(width * .03),
                  border: Border.all(color: Colors.white.withValues(alpha: .2)),
                ),
              ),
            ),
            if (saved)
              Positioned(
                top: -width * .02,
                right: width * .1,
                child: Ribbon(width: width * .13),
              ),
          ],
        ),
      ),
    );
  }

  Widget _designed() {
    // Drawn at a fixed size, then scaled, so type keeps its proportions.
    return FittedBox(
      child: SizedBox(
        width: 200,
        height: 300,
        child: ColoredBox(
          color: bookTint(book),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (book.coverAsset != null)
                Expanded(
                  child: Image.asset(
                    book.coverAsset!,
                    fit: BoxFit.cover,
                    alignment: Alignment(0, book.coverAlign),
                  ),
                )
              else
                const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 11, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontFamily: AppTheme.serif,
                        fontWeight: FontWeight.w600,
                        fontSize: book.title.length > 28 ? 16 : 20,
                        height: 1.15,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontFamily: AppTheme.sans,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: .82),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The cover painting, blurred and tinted until only its light is left. Dark
/// enough for white text.
class CoverGlow extends StatelessWidget {
  const CoverGlow(this.book, {super.key});
  final Book book;

  @override
  Widget build(BuildContext context) {
    final tint = bookTint(book);
    return RepaintBoundary(
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: tint),
            if (book.coverAsset != null)
              ImageFiltered(
                imageFilter: ImageFilter.blur(
                  sigmaX: 36,
                  sigmaY: 36,
                  tileMode: TileMode.mirror,
                ),
                child: Image.asset(
                  book.coverAsset!,
                  // Detail is about to be blurred away.
                  cacheWidth: 64,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
            ColoredBox(color: tint.withValues(alpha: .74)),
          ],
        ),
      ),
    );
  }
}

/// A bookmark ribbon with a notched tail.
class Ribbon extends StatelessWidget {
  const Ribbon({super.key, required this.width, this.length = 2.1});
  final double width;

  /// Height as a multiple of the width.
  final double length;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, width * length),
    painter: _RibbonPainter(context.colors.ribbon),
  );
}

class _RibbonPainter extends CustomPainter {
  const _RibbonPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width / 2, size.height - size.width * .42)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_RibbonPainter old) => old.color != color;
}
