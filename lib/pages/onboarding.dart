import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../core/router.dart';

const _onboardingKey = 'booknest_onboarding_complete';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final List<String> _selectedGenres = [];

  final List<String> _genres = [
    'Fiction', 'Non-Fiction', 'Business', 'Self-Help',
    'Technology', 'Science', 'Fantasy', 'Romance',
    'Mystery', 'Biography', 'History', 'Philosophy',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    // Save onboarding flag
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);

    // Save genre preferences to Firebase
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null && _selectedGenres.isNotEmpty) {
      await FirebaseDatabase.instance.ref('users/$userId/preferences/genres').set(_selectedGenres);
    }

    if (mounted) {
      if (context.mounted) context.go(Routes.home);
    }
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOutCubic);
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).primaryColor;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtextColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextButton(
                  onPressed: _completeOnboarding,
                  child: Text('Skip', style: TextStyle(color: subtextColor, fontSize: 16)),
                ),
              ),
            ),

            // Page content
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                children: [
                  // Page 1: Welcome
                  _buildPage(
                    icon: LucideIcons.bookOpen,
                    iconColor: primaryColor,
                    title: 'Welcome to BookNest',
                    subtitle: 'Your personal e-book library.\nDiscover, read, and track your reading journey.',
                    textColor: textColor,
                    subtextColor: subtextColor,
                  ),

                  // Page 2: Genre Selection
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(LucideIcons.sparkles, size: 64, color: primaryColor),
                        const SizedBox(height: 32),
                        Text(
                          'What do you love reading?',
                          style: TextStyle(color: textColor, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -0.5),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Select your favorite genres for personalized recommendations.',
                          style: TextStyle(color: subtextColor, fontSize: 16, height: 1.5),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        Wrap(
                          spacing: 8, runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: _genres.map((genre) {
                            final isSelected = _selectedGenres.contains(genre);
                            return ChoiceChip(
                              label: Text(genre),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    _selectedGenres.add(genre);
                                  } else {
                                    _selectedGenres.remove(genre);
                                  }
                                });
                              },
                              backgroundColor: Theme.of(context).colorScheme.surface,
                              selectedColor: primaryColor.withAlpha(51),
                              labelStyle: TextStyle(
                                color: isSelected ? primaryColor : subtextColor,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                              side: BorderSide(color: isSelected ? primaryColor : Colors.grey.withAlpha(51)),
                              showCheckmark: false,
                              avatar: isSelected ? Icon(LucideIcons.check, size: 16, color: primaryColor) : null,
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  // Page 3: Ready
                  _buildPage(
                    icon: LucideIcons.rocket,
                    iconColor: Theme.of(context).colorScheme.secondary,
                    title: 'You\'re All Set!',
                    subtitle: 'Start exploring thousands of books.\nDownload for offline reading, track your progress, and more.',
                    textColor: textColor,
                    subtextColor: subtextColor,
                  ),
                ],
              ),
            ),

            // Bottom section: dots + button
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 0, 32, 48),
              child: Column(
                children: [
                  // Page dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8,
                      width: _currentPage == index ? 32 : 8,
                      decoration: BoxDecoration(
                        color: _currentPage == index ? primaryColor : subtextColor.withAlpha(80),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    )),
                  ),
                  const SizedBox(height: 32),

                  // Next / Get Started button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _nextPage,
                      child: Text(
                        _currentPage == 2 ? 'Get Started' : 'Continue',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required Color textColor,
    required Color subtextColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: iconColor.withAlpha(26),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 64, color: iconColor),
          ),
          const SizedBox(height: 48),
          Text(
            title,
            style: TextStyle(color: textColor, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -0.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            subtitle,
            style: TextStyle(color: subtextColor, fontSize: 16, height: 1.6),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Utility to check if onboarding has been completed
Future<bool> isOnboardingComplete() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(_onboardingKey) ?? false;
}
