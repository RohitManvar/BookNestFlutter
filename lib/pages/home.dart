import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'explore.dart';
import 'favorite.dart';
import 'library.dart';
import 'profile.dart';
import 'diary_list_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0;

  final pages = const [
    ExplorePage(),
    FavoritePage(),
    LibraryPage(),
    DiaryListPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Needed for floating glass nav bar
      body: pages[currentIndex],
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(left: 24, right: 24, bottom: 24),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withOpacity(0.6),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: BottomNavigationBar(
              currentIndex: currentIndex,
              onTap: (index) => setState(() => currentIndex = index),
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              elevation: 0,
              selectedItemColor: Theme.of(context).primaryColor,
              unselectedItemColor: Colors.grey.shade500,
              showSelectedLabels: false,
              showUnselectedLabels: false,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(LucideIcons.compass),
                  activeIcon: Icon(LucideIcons.compass, size: 28),
                  label: "Explore",
                ),
                BottomNavigationBarItem(
                  icon: Icon(LucideIcons.heart),
                  activeIcon: Icon(LucideIcons.heart, size: 28),
                  label: "Wishlist",
                ),
                BottomNavigationBarItem(
                  icon: Icon(LucideIcons.library),
                  activeIcon: Icon(LucideIcons.library, size: 28),
                  label: "Library",
                ),
                BottomNavigationBarItem(
                  icon: Icon(LucideIcons.bookOpen),
                  activeIcon: Icon(LucideIcons.bookOpen, size: 28),
                  label: "Diary",
                ),
                BottomNavigationBarItem(
                  icon: Icon(LucideIcons.user),
                  activeIcon: Icon(LucideIcons.user, size: 28),
                  label: "Profile",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
