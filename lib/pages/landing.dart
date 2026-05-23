import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/router.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> with TickerProviderStateMixin {
  late AnimationController _heroController;
  late AnimationController _floatController;
  late AnimationController _fadeController;

  late Animation<double> _heroFade;
  late Animation<Offset> _heroSlide;
  late Animation<double> _buttonFade;
  late Animation<Offset> _buttonSlide;

  @override
  void initState() {
    super.initState();

    _heroController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _floatController = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

    _heroFade = CurvedAnimation(parent: _heroController, curve: const Interval(0.0, 0.6, curve: Curves.easeOut));
    _heroSlide = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(CurvedAnimation(parent: _heroController, curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic)));
    _buttonFade = CurvedAnimation(parent: _heroController, curve: const Interval(0.5, 1.0, curve: Curves.easeOut));
    _buttonSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _heroController, curve: const Interval(0.5, 1.0, curve: Curves.easeOutCubic)));

    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        _heroController.forward();
        _fadeController.forward();
      }
    });
  }

  @override
  void dispose() {
    _heroController.dispose();
    _floatController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF09090B),
      body: Stack(
        children: [
          // ── Background gradient blobs ──────────────────────────────────────
          Positioned(
            top: -80,
            right: -60,
            child: _GlowBlob(color: const Color(0xFF00FFC2), size: 280),
          ),
          Positioned(
            bottom: 80,
            left: -80,
            child: _GlowBlob(color: const Color(0xFF7C3AED), size: 240),
          ),
          Positioned(
            top: size.height * 0.4,
            right: -40,
            child: _GlowBlob(color: const Color(0xFFFF6B6B), size: 160),
          ),

          // ── Floating book cards (background decoration) ────────────────────
          ..._buildFloatingCards(size),

          // ── Main content ───────────────────────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),

                  // Logo row
                  FadeTransition(
                    opacity: _heroFade,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00FFC2).withAlpha(26),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF00FFC2).withAlpha(60)),
                          ),
                          child: const Icon(Icons.auto_stories_rounded, color: Color(0xFF00FFC2), size: 22),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Readii',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(flex: 1),

                  // Hero text
                  SlideTransition(
                    position: _heroSlide,
                    child: FadeTransition(
                      opacity: _heroFade,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Main heading
                          Text(
                            'Read Wiser.\nLearn Faster.',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 52,
                              fontWeight: FontWeight.w800,
                              height: 1.05,
                              letterSpacing: -2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [Color(0xFF00FFC2), Color(0xFF7C3AED)],
                            ).createShader(bounds),
                            child: Text(
                              'Grow Every Day.',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 52,
                                fontWeight: FontWeight.w800,
                                height: 1.05,
                                letterSpacing: -2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Subtext
                          Text(
                            'Thousands of books across every genre — discover, read, and track your journey all in one place.',
                            style: GoogleFonts.poppins(
                              color: Colors.grey[400],
                              fontSize: 16,
                              height: 1.6,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(flex: 2),

                  // Stats row
                  SlideTransition(
                    position: _buttonSlide,
                    child: FadeTransition(
                      opacity: _buttonFade,
                      child: Row(
                        children: [
                          _StatBadge(value: '10K+', label: 'Books'),
                          const SizedBox(width: 24),
                          _StatBadge(value: '50+', label: 'Genres'),
                          const SizedBox(width: 24),
                          _StatBadge(value: 'Free', label: 'to Start'),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // CTA buttons
                  SlideTransition(
                    position: _buttonSlide,
                    child: FadeTransition(
                      opacity: _buttonFade,
                      child: Column(
                        children: [
                          // Primary CTA
                          SizedBox(
                            width: double.infinity,
                            height: 58,
                            child: ElevatedButton(
                              onPressed: () => context.go(Routes.register),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF00FFC2),
                                foregroundColor: Colors.black,
                                elevation: 0,
                                shadowColor: const Color(0xFF00FFC2).withAlpha(80),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                              ),
                              child: Text(
                                'Get Started — It\'s Free',
                                style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Secondary CTA
                          SizedBox(
                            width: double.infinity,
                            height: 58,
                            child: OutlinedButton(
                              onPressed: () => context.go(Routes.login),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: BorderSide(color: Colors.white.withAlpha(40)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                              ),
                              child: Text(
                                'Sign In',
                                style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildFloatingCards(Size size) {
    final cards = [
      _FloatingBookCard(
        controller: _floatController,
        phaseOffset: 0.0,
        color: const Color(0xFF7C3AED),
        top: size.height * 0.18,
        right: 20,
        rotationDeg: 12,
        width: 80,
        height: 110,
        title: 'Rich Dad',
      ),
      _FloatingBookCard(
        controller: _floatController,
        phaseOffset: 0.3,
        color: const Color(0xFF00FFC2),
        top: size.height * 0.28,
        right: 110,
        rotationDeg: -8,
        width: 68,
        height: 95,
        title: 'Atomic',
      ),
      _FloatingBookCard(
        controller: _floatController,
        phaseOffset: 0.6,
        color: const Color(0xFFFF6B6B),
        top: size.height * 0.12,
        right: 70,
        rotationDeg: 5,
        width: 60,
        height: 85,
        title: 'Sapiens',
      ),
    ];
    return cards;
  }
}

// ── Floating animated book card ──────────────────────────────────────────────

class _FloatingBookCard extends StatelessWidget {
  final AnimationController controller;
  final double phaseOffset;
  final Color color;
  final double top;
  final double right;
  final double rotationDeg;
  final double width;
  final double height;
  final String title;

  const _FloatingBookCard({
    required this.controller,
    required this.phaseOffset,
    required this.color,
    required this.top,
    required this.right,
    required this.rotationDeg,
    required this.width,
    required this.height,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      right: right,
      child: AnimatedBuilder(
        animation: controller,
        builder: (_, child) {
          final t = (controller.value + phaseOffset) % 1.0;
          final offset = math.sin(t * math.pi * 2) * 8;
          return Transform.translate(
            offset: Offset(0, offset),
            child: child,
          );
        },
        child: Transform.rotate(
          angle: rotationDeg * math.pi / 180,
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: color.withAlpha(30),
              border: Border.all(color: color.withAlpha(80), width: 1.5),
              boxShadow: [
                BoxShadow(color: color.withAlpha(40), blurRadius: 20, spreadRadius: 2),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.auto_stories_rounded, color: color, size: 24),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: GoogleFonts.poppins(color: color, fontSize: 9, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Glow blob background element ─────────────────────────────────────────────

class _GlowBlob extends StatelessWidget {
  final Color color;
  final double size;
  const _GlowBlob({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withAlpha(18),
        boxShadow: [BoxShadow(color: color.withAlpha(30), blurRadius: size * 0.8, spreadRadius: size * 0.1)],
      ),
    );
  }
}

// ── Stat badge ────────────────────────────────────────────────────────────────

class _StatBadge extends StatelessWidget {
  final String value;
  final String label;
  const _StatBadge({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
