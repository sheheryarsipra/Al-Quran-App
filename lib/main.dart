import 'dart:async';

import 'package:al_quran_app/screens/app_drawer.dart';
import 'package:al_quran_app/screens/hijb_detail_screen.dart';
import 'package:al_quran_app/screens/page_detail_screen.dart';
import 'package:al_quran_app/screens/para_detail_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:quran/quran.dart' as quran;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:math' as math;

void main() {
  runApp(const QuranApp());
}

class QuranApp extends StatefulWidget {
  const QuranApp({super.key});

  @override
  State<QuranApp> createState() => _QuranAppState();
}

class _QuranAppState extends State<QuranApp> {
  bool _darkMode = false;

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _darkMode = prefs.getBool('dark_mode') ?? false;
    });
  }

  void toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _darkMode = value;
    });
    await prefs.setBool('dark_mode', value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quran App',
      debugShowCheckedModeBanner: false,
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        primarySwatch: Colors.purple,
        fontFamily: GoogleFonts.inter().fontFamily,
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        brightness: Brightness.light,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: Color(0xFF6366F1)),
          titleTextStyle: TextStyle(
            color: Color(0xFF6366F1),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.purple,
        fontFamily: GoogleFonts.inter().fontFamily,
        scaffoldBackgroundColor: const Color(0xFF1F2937),
        brightness: Brightness.dark,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: Color(0xFF8B5CF6)),
          titleTextStyle: TextStyle(
            color: Color(0xFF8B5CF6),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        cardColor: const Color(0xFF374151),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white70),
        ),
      ),
      home: SplashScreen(onThemeToggle: toggleDarkMode),
    );
  }
}

// Splash Screen (Onboarding)
class SplashScreen extends StatefulWidget {
  final Function(bool) onThemeToggle;
  const SplashScreen({super.key, required this.onThemeToggle});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF8B5CF6),
              Color(0xFF6366F1),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const Spacer(),
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      children: [
                        Text(
                          'Quran App',
                          style: GoogleFonts.inter(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Learn Quran and\nRecite once everyday',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            color: Colors.white,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Container(
                    width: double.infinity,
                    height: 300,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: CustomPaint(
                      painter: QuranBookPainter(),
                    ),
                  ),
                ),
                const Spacer(),
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pushReplacement(
                            PageRouteBuilder(
                              pageBuilder: (context, animation, _) => MainScreen(onThemeToggle: widget.onThemeToggle),
                              transitionDuration: const Duration(milliseconds: 500),
                              transitionsBuilder: (context, animation, _, child) {
                                return FadeTransition(opacity: animation, child: child);
                              },
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF8A65),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: Text(
                          'Get Started',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Custom Painter for Quran Book Illustration
class QuranBookPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Book stand
    paint.color = const Color(0xFF4C1D95);
    final standPath = Path();
    standPath.moveTo(size.width * 0.3, size.height * 0.85);
    standPath.lineTo(size.width * 0.7, size.height * 0.85);
    standPath.lineTo(size.width * 0.6, size.height * 0.95);
    standPath.lineTo(size.width * 0.4, size.height * 0.95);
    standPath.close();
    canvas.drawPath(standPath, paint);

    // Book pages
    paint.color = Colors.white;
    final bookRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.6),
        width: size.width * 0.6,
        height: size.height * 0.4,
      ),
      const Radius.circular(8),
    );
    canvas.drawRRect(bookRect, paint);

    // Book spine
    paint.color = const Color(0xFFFF8A65);
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.6),
        width: 8,
        height: size.height * 0.4,
      ),
      paint,
    );

    // Add some sparkles
    paint.color = Colors.white;
    final sparkles = [
      Offset(size.width * 0.2, size.height * 0.2),
      Offset(size.width * 0.8, size.height * 0.15),
      Offset(size.width * 0.15, size.height * 0.4),
      Offset(size.width * 0.85, size.height * 0.35),
      Offset(size.width * 0.3, size.height * 0.8),
    ];

    for (final sparkle in sparkles) {
      canvas.drawCircle(sparkle, 3, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Main Screen with Bottom Navigation
class MainScreen extends StatefulWidget {
  final Function(bool) onThemeToggle;
  const MainScreen({super.key, required this.onThemeToggle});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  List<Widget> get _screens => [
    const HomeScreen(),
    const BookmarksScreen(),
    const SearchScreen(),
    SettingsScreen(onThemeToggle: widget.onThemeToggle),
    const BookmarksScreen(), // Placeholder for last tab
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: PageView(
        controller: _pageController,
        children: _screens,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF374151) : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.menu_book_outlined, Icons.menu_book),
                // _buildNavItem(1, Icons.lightbulb_outline, Icons.lightbulb),
                _buildNavItem(2, Icons.mosque_outlined, Icons.mosque),
                _buildNavItem(3, Icons.favorite_outline, Icons.favorite),
                _buildNavItem(4, Icons.bookmark_outline, Icons.bookmark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData iconOutlined, IconData iconFilled) {
    final isActive = _currentIndex == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
        _pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF6366F1).withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          isActive ? iconFilled : iconOutlined,
          color: isActive ? const Color(0xFF6366F1) : (isDark ? Colors.grey[400] : Colors.grey),
          size: 24,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}

// Home Screen
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // ... rest of your state variables
  String _userName = 'Tanvir Ahassan'; // Default name
  void _updateUserName(String newName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', newName);

    setState(() {
      _userName = newName;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  void _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    final storedName = prefs.getString('userName');

    if (storedName != null) {
      setState(() {
        _userName = storedName;
      });
    }
  }
  int _selectedTab = 0;
  final List<String> _tabs = ['Surah', 'Para', 'Page', 'Hijb'];
  Map<String, int>? _lastRead;



  _loadLastRead() async {
    final lastRead = await BookmarkManager.getLastRead();
    setState(() {
      _lastRead = lastRead;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme
        .of(context)
        .brightness == Brightness.dark;

    return Scaffold(
      key: _scaffoldKey, // Ensure you still have the GlobalKey
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: const Text('Quran App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Asslamualaikum',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _userName,
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
          ),

          // Last Read Card
          GestureDetector(
            onTap: () {
              final surahNumber = _lastRead?['surah'] ?? 1;
              final surahName = quran.getSurahName(surahNumber);
              final surahNameAr = quran.getSurahNameArabic(surahNumber);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      SurahDetailScreen(
                        surahNumber: surahNumber,
                        surahName: surahName,
                        surahNameAr: surahNameAr,
                      ),
                ),
              ).then((_) => _loadLastRead());
            },
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.menu_book,
                                color: Colors.white,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Last Read',
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _lastRead != null ? quran.getSurahName(
                                _lastRead!['surah']!) : 'Al-Fatiah',
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Ayah No.${_lastRead?['verse'] ?? 1}',
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 80,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.menu_book_outlined,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Tabs
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: _tabs
                  .asMap()
                  .entries
                  .map((entry) {
                final index = entry.key;
                final tab = entry.value;
                final isSelected = _selectedTab == index;

                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedTab = index;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: isSelected ? const Color(0xFF6366F1) : Colors
                                .transparent,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Text(
                        tab,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight
                              .normal,
                          color: isSelected ? const Color(0xFF6366F1) : (isDark
                              ? Colors.grey[400]
                              : Colors.grey),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Surah List
          Expanded(
            child: _buildTabContent(_selectedTab),
          ),
        ],
      ),
      drawer: AppDrawer(
        currentName: _userName,
        onNameUpdated: _updateUserName,
      ),
    );
  }

  Widget _buildTabContent(int tabIndex) {
    switch (tabIndex) {
      case 0: // Surah
        return _buildSurahList();
      case 1: // Para
        return _buildParaList();
      case 2: // Page
        return _buildPageList();
      case 3: // Hijb
        return _buildHijbList();
      default:
        return _buildSurahList();
    }
  }

  Widget _buildSurahList() {
    final isDark = Theme
        .of(context)
        .brightness == Brightness.dark;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 114, // Total number of surahs
      itemBuilder: (context, index) {
        final surahNumber = index + 1;
        final surahName = quran.getSurahName(surahNumber);
        final surahNameAr = quran.getSurahNameArabic(surahNumber);
        final versesCount = quran.getVerseCount(surahNumber);
        final revelationType = quran.getPlaceOfRevelation(surahNumber);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF374151) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      SurahDetailScreen(
                        surahNumber: surahNumber,
                        surahName: surahName,
                        surahNameAr: surahNameAr,
                      ),
                ),
              ).then((_) => _loadLastRead());
            },
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '$surahNumber',
                  style: GoogleFonts.inter(
                    color: const Color(0xFF6366F1),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            title: Text(
              surahName,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF1F2937),
              ),
            ),
            subtitle: Text(
              '${revelationType.toUpperCase()} • $versesCount VERSES',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            trailing: Text(
              surahNameAr,
              style: GoogleFonts.amiri(
                fontSize: 18,
                color: const Color(0xFF6366F1),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildParaList() {
    final isDark = Theme
        .of(context)
        .brightness == Brightness.dark;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 30, // Total number of paras/juz
      itemBuilder: (context, index) {
        final paraNumber = index + 1;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF374151) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            onTap: () {
              // Updated navigation
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ParaDetailScreen(paraNumber: paraNumber),
                ),
              );
            },
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '$paraNumber',
                  style: GoogleFonts.inter(
                    color: const Color(0xFF6366F1),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            title: Text(
              'Para $paraNumber',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF1F2937),
              ),
            ),
            subtitle: Text(
              'Juz $paraNumber',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            trailing: Text(
              'الجزء $paraNumber',
              style: GoogleFonts.amiri(
                fontSize: 18,
                color: const Color(0xFF6366F1),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPageList() {
    final isDark = Theme
        .of(context)
        .brightness == Brightness.dark;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 604, // Total number of pages
      itemBuilder: (context, index) {
        final pageNumber = index + 1;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF374151) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            onTap: () {
              // Updated navigation
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      PageDetailScreen(pageNumber: pageNumber),
                ),
              );
            },
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '$pageNumber',
                  style: GoogleFonts.inter(
                    color: const Color(0xFF6366F1),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            title: Text(
              'Page $pageNumber',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF1F2937),
              ),
            ),
            subtitle: Text(
              'Mushaf Page',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHijbList() {
    final isDark = Theme
        .of(context)
        .brightness == Brightness.dark;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 60, // Total number of hizbs
      itemBuilder: (context, index) {
        final hizbNumber = index + 1;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF374151) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            onTap: () {
              // Updated navigation
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) =>
                        HizbDetailScreen(number: hizbNumber)
                ),
              );
            },
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '$hizbNumber',
                  style: GoogleFonts.inter(
                    color: const Color(0xFF6366F1),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            title: Text(
              'Hizb $hizbNumber',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF1F2937),
              ),
            ),
            subtitle: Text(
              'Hizb Quarter',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            trailing: Text(
              'حزب $hizbNumber',
              style: GoogleFonts.amiri(
                fontSize: 18,
                color: const Color(0xFF6366F1),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }
}

class SurahDetailScreen extends StatefulWidget {
  final int surahNumber;
  final String surahName;
  final String surahNameAr;

  const SurahDetailScreen({
    super.key,
    required this.surahNumber,
    required this.surahName,
    required this.surahNameAr,
  });

  @override
  State<SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends State<SurahDetailScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  bool _isLoading = false;
  int _currentVerse = 1;
  Set<int> _bookmarkedVerses = <int>{};

  final ScrollController _scrollController = ScrollController();
  double _verseFontSize = 18.0;

  StreamSubscription<void>? _playerCompleteSubscription;
  bool _autoScrollEnabled = false;

  // Add GlobalKeys for better scroll positioning
  final Map<int, GlobalKey> _verseKeys = {};

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadBookmarks();
    _setupAudioListeners();
    _initializeVerseKeys();
    BookmarkManager.saveLastRead(widget.surahNumber, 1);
  }

  void _initializeVerseKeys() {
    final versesCount = quran.getVerseCount(widget.surahNumber);
    for (int i = 1; i <= versesCount; i++) {
      _verseKeys[i] = GlobalKey();
    }
  }


  void _setupAudioListeners() {
    _playerCompleteSubscription = _audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
        });

        if (_autoScrollEnabled && _currentVerse < quran.getVerseCount(widget.surahNumber)) {
          Future.delayed(const Duration(milliseconds: 800), () {
            if (mounted) {
              _playVerse(_currentVerse + 1);
            }
          });
        }
      }
    });
  }

  _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _verseFontSize = prefs.getDouble('font_size') ?? 18.0;
      _autoScrollEnabled = prefs.getBool('auto_scroll') ?? false;
    });
  }

  _loadBookmarks() async {
    final bookmarks = await BookmarkManager.getBookmarks();
    setState(() {
      _bookmarkedVerses = bookmarks
          .where((bookmark) => bookmark['surah'] == widget.surahNumber)
          .map((bookmark) => bookmark['verse']!)
          .toSet();
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _scrollController.dispose();
    _playerCompleteSubscription?.cancel();
    super.dispose();
  }

  void _toggleBookmark(int verseNumber) async {
    setState(() {
      if (_bookmarkedVerses.contains(verseNumber)) {
        _bookmarkedVerses.remove(verseNumber);
      } else {
        _bookmarkedVerses.add(verseNumber);
      }
    });

    if (_bookmarkedVerses.contains(verseNumber)) {
      await BookmarkManager.addBookmark(widget.surahNumber, verseNumber);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Verse bookmarked!'), duration: Duration(seconds: 1)),
        );
      }
    } else {
      await BookmarkManager.removeBookmark(widget.surahNumber, verseNumber);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bookmark removed!'), duration: Duration(seconds: 1)),
        );
      }
    }
  }

  void _playVerse(int verseNumber) async {
    final prefs = await SharedPreferences.getInstance();
    _autoScrollEnabled = prefs.getBool('auto_scroll') ?? false;

    if (_isPlaying && _currentVerse == verseNumber) {
      await _audioPlayer.pause();
      setState(() {
        _isPlaying = false;
      });
    } else {
      try {
        setState(() {
          _isLoading = true;
          _currentVerse = verseNumber;
          _isPlaying = false;
        });

        await _audioPlayer.stop();

        // Use the quran package audio URLs (most reliable)
        final audioUrl = quran.getAudioURLByVerse(widget.surahNumber, verseNumber);

        // Set source with timeout
        await _audioPlayer.setSource(UrlSource(audioUrl))
            .timeout(const Duration(seconds: 15));

        await _audioPlayer.resume();

        setState(() {
          _isPlaying = true;
          _isLoading = false;
        });

        // Scroll to verse after a short delay to ensure the UI has updated
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) {
            _scrollToVerse(verseNumber);
          }
        });

      } catch (e) {
        setState(() {
          _isPlaying = false;
          _isLoading = false;
        });

        if (mounted) {
          String errorMessage = 'Audio loading failed';
          if (e.toString().contains('TimeoutException')) {
            errorMessage = 'Connection timeout. Check your internet.';
          } else if (e.toString().contains('AndroidAudioError')) {
            errorMessage = 'Audio playback error. Try again.';
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              duration: const Duration(seconds: 3),
              action: SnackBarAction(
                label: 'Retry',
                onPressed: () => _playVerse(verseNumber),
              ),
            ),
          );
        }
      }
    }
  }

  // Enhanced scroll method using GlobalKeys for accurate positioning
  void _scrollToVerse(int verseNumber) {
    if (_scrollController.hasClients && _verseKeys.containsKey(verseNumber)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          final RenderObject? renderObject = _verseKeys[verseNumber]?.currentContext?.findRenderObject();
          if (renderObject is RenderBox && renderObject.hasSize) {
            // Get the position of the verse widget
            final position = renderObject.localToGlobal(Offset.zero);
            final currentScrollOffset = _scrollController.offset;
            final viewportHeight = _scrollController.position.viewportDimension;

            // Calculate the target scroll position to center the verse in the viewport
            final targetScrollOffset = currentScrollOffset + position.dy - (viewportHeight * 0.25);

            // Ensure we stay within scroll bounds
            final maxScrollExtent = _scrollController.position.maxScrollExtent;
            final minScrollExtent = _scrollController.position.minScrollExtent;

            final finalOffset = math.max(
                minScrollExtent,
                math.min(targetScrollOffset, maxScrollExtent)
            );

            _scrollController.animateTo(
              finalOffset,
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeInOutCubic,
            );
          } else {
            // Fallback to estimation method if RenderBox method fails
            _scrollToVerseEstimated(verseNumber);
          }
        } catch (e) {
          // Fallback to estimation method if there's any error
          _scrollToVerseEstimated(verseNumber);
        }
      });
    }
  }

  // Fallback estimation method (improved version of the previous method)
  void _scrollToVerseEstimated(int verseNumber) {
    if (_scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          // More accurate calculation based on actual verse positioning
          final double estimatedCardHeight = 200.0;
          final double headerHeight = 200.0; // Surah header height
          final double cardMargin = 20.0; // Bottom margin for each card
          final double topPadding = 16.0; // ListView padding

          // Calculate target position - scroll so verse is visible in the upper portion of screen
          final double targetPosition = headerHeight +
              topPadding +
              ((estimatedCardHeight + cardMargin) * (verseNumber - 1)) -
              (MediaQuery.of(context).size.height * 0.2); // Show verse in upper portion

          // Ensure we don't scroll past the beginning or end
          final double maxScrollExtent = _scrollController.position.maxScrollExtent;
          final double minScrollExtent = _scrollController.position.minScrollExtent;

          final double finalPosition = math.max(
              minScrollExtent,
              math.min(targetPosition, maxScrollExtent)
          );

          _scrollController.animateTo(
            finalPosition,
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeInOut,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final versesCount = quran.getVerseCount(widget.surahNumber);
    final revelationType = quran.getPlaceOfRevelation(widget.surahNumber);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(widget.surahName),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Surah Header Card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  widget.surahName,
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _getSurahTranslation(widget.surahNumber),
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${revelationType.toUpperCase()} • $versesCount VERSES',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  widget.surahNumber == 1
                      ? 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'
                      : widget.surahNameAr,
                  style: GoogleFonts.amiri(
                    fontSize: 28,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          // Verses List
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: versesCount,
              itemBuilder: (context, index) {
                final verseNumber = index + 1;
                final verseText = quran.getVerse(widget.surahNumber, verseNumber);
                final isBookmarked = _bookmarkedVerses.contains(verseNumber);
                final isCurrentPlaying = _isPlaying && _currentVerse == verseNumber;

                return Container(
                  key: _verseKeys[verseNumber], // Use GlobalKey instead of ValueKey
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isCurrentPlaying
                        ? (isDark ? const Color(0xFF4F46E5).withOpacity(0.1) : const Color(0xFF6366F1).withOpacity(0.05))
                        : (isDark ? const Color(0xFF374151) : Colors.white),
                    borderRadius: BorderRadius.circular(12),
                    border: isCurrentPlaying
                        ? Border.all(color: const Color(0xFF6366F1), width: 2)
                        : null,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Verse number and actions
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: isCurrentPlaying
                                  ? const Color(0xFF4F46E5)
                                  : const Color(0xFF6366F1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Center(
                              child: Text(
                                '$verseNumber',
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.share, size: 20),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Share functionality would be implemented here')),
                              );
                            },
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                          IconButton(
                            icon: _isLoading && _currentVerse == verseNumber
                                ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF6366F1),
                              ),
                            )
                                : Icon(
                              isCurrentPlaying
                                  ? Icons.pause
                                  : Icons.play_arrow,
                              size: 20,
                            ),
                            onPressed: () => _playVerse(verseNumber),
                            color: isCurrentPlaying
                                ? const Color(0xFF6366F1)
                                : (isDark ? Colors.grey[400] : Colors.grey[600]),
                          ),
                          IconButton(
                            icon: Icon(
                              isBookmarked ? Icons.bookmark : Icons.bookmark_outline,
                              size: 20,
                            ),
                            onPressed: () => _toggleBookmark(verseNumber),
                            color: isBookmarked ? const Color(0xFF6366F1) : (isDark ? Colors.grey[400] : Colors.grey[600]),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Arabic text
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          verseText,
                          style: GoogleFonts.amiri(
                            fontSize: _verseFontSize + 4,
                            height: 2.0,
                            color: isDark ? Colors.white : const Color(0xFF1F2937),
                          ),
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Translation
                      Text(
                        _getVerseTranslation(widget.surahNumber, verseNumber),
                        style: GoogleFonts.inter(
                          fontSize: _verseFontSize,
                          height: 1.6,
                          color: isDark ? Colors.grey[300] : Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getSurahTranslation(int surahNumber) {
    final translations = {
      1: 'The Opening',
      2: 'The Cow',
      3: 'Family of Imran',
      4: 'The Women',
      5: 'The Table Spread',
      6: 'The Cattle',
      7: 'The Heights',
      8: 'The Spoils of War',
      9: 'The Repentance',
      10: 'Jonah',
      11: 'Hud',
      12: 'Joseph',
      13: 'The Thunder',
      14: 'Abraham',
      15: 'The Rocky Tract',
      16: 'The Bee',
      17: 'The Night Journey',
      18: 'The Cave',
      19: 'Mary',
      20: 'Ta-Ha',
    };
    return translations[surahNumber] ?? 'Translation';
  }

  String _getVerseTranslation(int surahNumber, int verseNumber) {
    return quran.getVerseTranslation(surahNumber, verseNumber);
  }
}

// Bookmarks Screen
class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  List<Map<String, dynamic>> _collections = [
    {
      'name': 'My Favorite',
      'count': 0,
      'icon': Icons.folder,
    },
    {
      'name': 'Daily',
      'count': 0,
      'icon': Icons.folder,
    },
  ];

  List<Map<String, int>> _bookmarks = [];

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  _loadBookmarks() async {
    final bookmarks = await BookmarkManager.getBookmarks();
    setState(() {
      _bookmarks = bookmarks;
      // Update collection counts
      _collections[0]['count'] = bookmarks.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {},
        ),
        title: const Text('Bookmarks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Add new collection
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF374151) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListTile(
              onTap: () {
                _showAddCollectionDialog();
              },
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.add,
                  color: Color(0xFF6366F1),
                ),
              ),
              title: Text(
                'Add new collection',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF6366F1),
                ),
              ),
              trailing: const Icon(
                Icons.chevron_right,
                color: Colors.grey,
              ),
            ),
          ),

          // Collections list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _collections.length,
              itemBuilder: (context, index) {
                final collection = _collections[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF374151) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BookmarkDetailScreen(
                            collectionName: collection['name'],
                            bookmarks: _bookmarks,
                          ),
                        ),
                      );
                    },
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        collection['icon'],
                        color: const Color(0xFF6366F1),
                      ),
                    ),
                    title: Text(
                      collection['name'],
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                    subtitle: Text(
                      '${collection['count']} items',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.more_vert),
                      onPressed: () {
                        _showCollectionOptions(collection['name'], index);
                      },
                      color: Colors.grey,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showAddCollectionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        String collectionName = '';
        return AlertDialog(
          title: Text(
            'Add New Collection',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
            ),
          ),
          content: TextField(
            onChanged: (value) {
              collectionName = value;
            },
            decoration: const InputDecoration(
              hintText: 'Collection name',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (collectionName.isNotEmpty) {
                  setState(() {
                    _collections.add({
                      'name': collectionName,
                      'count': 0,
                      'icon': Icons.folder,
                    });
                  });
                }
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _showCollectionOptions(String collectionName, int index) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Rename'),
                onTap: () {
                  Navigator.pop(context);
                  _showRenameDialog(index);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Delete', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _deleteCollection(index);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showRenameDialog(int index) {
    String newName = _collections[index]['name'];
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Rename Collection'),
          content: TextField(
            onChanged: (value) {
              newName = value;
            },
            controller: TextEditingController(text: newName),
            decoration: const InputDecoration(
              hintText: 'Collection name',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (newName.isNotEmpty) {
                  setState(() {
                    _collections[index]['name'] = newName;
                  });
                }
                Navigator.pop(context);
              },
              child: const Text('Rename'),
            ),
          ],
        );
      },
    );
  }

  void _deleteCollection(int index) {
    setState(() {
      _collections.removeAt(index);
    });
  }
}

// Bookmark Detail Screen
class BookmarkDetailScreen extends StatelessWidget {
  final String collectionName;
  final List<Map<String, int>> bookmarks;

  const BookmarkDetailScreen({
    super.key,
    required this.collectionName,
    required this.bookmarks,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(collectionName),
      ),
      body: bookmarks.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bookmark_outline,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No bookmarks yet',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: bookmarks.length,
        itemBuilder: (context, index) {
          final bookmark = bookmarks[index];
          final surahName = quran.getSurahName(bookmark['surah']!);
          final surahNameAr = quran.getSurahNameArabic(bookmark['surah']!);
          final verseText = quran.getVerse(bookmark['surah']!, bookmark['verse']!);

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF374151) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SurahDetailScreen(
                      surahNumber: bookmark['surah']!,
                      surahName: surahName,
                      surahNameAr: surahNameAr,
                    ),
                  ),
                );
              },
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    '${bookmark['surah']}:${bookmark['verse']}',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              title: Text(
                '$surahName - Verse ${bookmark['verse']}',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : const Color(0xFF1F2937),
                ),
              ),
              subtitle: Text(
                verseText.length > 50 ? '${verseText.substring(0, 50)}...' : verseText,
                style: GoogleFonts.amiri(
                  fontSize: 14,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
              trailing: Text(
                surahNameAr,
                style: GoogleFonts.amiri(
                  fontSize: 16,
                  color: const Color(0xFF6366F1),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// Search Screen
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;

  void _performSearch(String query) {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _searchResults = [];
    });

    // Simulate search delay
    Future.delayed(const Duration(milliseconds: 500), () {
      final results = <Map<String, dynamic>>[];

      // Simple search implementation
      for (int surah = 1; surah <= 114; surah++) {
        final surahName = quran.getSurahName(surah);
        if (surahName.toLowerCase().contains(query.toLowerCase())) {
          results.add({
            'type': 'surah',
            'surahNumber': surah,
            'surahName': surahName,
            'surahNameAr': quran.getSurahNameArabic(surah),
            'versesCount': quran.getVerseCount(surah),
          });
        }
      }

      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF374151) : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _performSearch,
              decoration: InputDecoration(
                hintText: 'Search Surah, verses...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                hintStyle: GoogleFonts.inter(
                  color: Colors.grey[600],
                ),
              ),
              style: GoogleFonts.inter(
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          ),

          // Search results
          Expanded(
            child: _isSearching
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF6366F1)))
                : _searchResults.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _searchController.text.isEmpty
                        ? 'Start typing to search'
                        : 'No results found',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _searchResults.length,
              itemBuilder: (context, index) {
                final result = _searchResults[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF374151) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SurahDetailScreen(
                            surahNumber: result['surahNumber'],
                            surahName: result['surahName'],
                            surahNameAr: result['surahNameAr'],
                          ),
                        ),
                      );
                    },
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '${result['surahNumber']}',
                          style: GoogleFonts.inter(
                            color: const Color(0xFF6366F1),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    title: Text(
                      result['surahName'],
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                    subtitle: Text(
                      '${result['versesCount']} verses',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                    trailing: Text(
                      result['surahNameAr'],
                      style: GoogleFonts.amiri(
                        fontSize: 18,
                        color: const Color(0xFF6366F1),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

// Settings Screen
class SettingsScreen extends StatefulWidget {
  final Function(bool) onThemeToggle;
  const SettingsScreen({super.key, required this.onThemeToggle});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkMode = false;
  double _fontSize = 18.0;
  bool _showTranslation = true;
  bool _autoScroll = false;
  bool _notifications = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _darkMode = prefs.getBool('dark_mode') ?? false;
      _fontSize = prefs.getDouble('font_size') ?? 18.0;
      _showTranslation = prefs.getBool('show_translation') ?? true;
      _autoScroll = prefs.getBool('auto_scroll') ?? false;
      _notifications = prefs.getBool('notifications') ?? true;
    });
  }

  _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is double) {
      await prefs.setDouble(key, value);
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Display Settings
          _buildSectionHeader('Display'),
          _buildSettingsTile(
            title: 'Dark Mode',
            subtitle: 'Switch to dark theme',
            trailing: Switch(
              value: _darkMode,
              onChanged: (value) {
                setState(() {
                  _darkMode = value;
                });
                widget.onThemeToggle(value);
                _saveSetting('dark_mode', value);
              },
              activeColor: const Color(0xFF6366F1),
            ),
          ),
          _buildSettingsTile(
            title: 'Font Size',
            subtitle: 'Adjust text size: ${_fontSize.toInt()}',
            trailing: SizedBox(
              width: 120,
              child: Slider(
                value: _fontSize,
                min: 14.0,
                max: 24.0,
                divisions: 5,
                onChanged: (value) {
                  setState(() {
                    _fontSize = value;
                  });
                  _saveSetting('font_size', value);
                },
                activeColor: const Color(0xFF6366F1),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Reading Settings
          _buildSectionHeader('Reading'),
          _buildSettingsTile(
            title: 'Show Translation',
            subtitle: 'Display verse translation',
            trailing: Switch(
              value: _showTranslation,
              onChanged: (value) {
                setState(() {
                  _showTranslation = value;
                });
                _saveSetting('show_translation', value);
              },
              activeColor: const Color(0xFF6366F1),
            ),
          ),
          _buildSettingsTile(
            title: 'Auto Scroll',
            subtitle: 'Automatically scroll during audio',
            trailing: Switch(
              value: _autoScroll,
              onChanged: (value) {
                setState(() {
                  _autoScroll = value;
                });
                _saveSetting('auto_scroll', value);
              },
              activeColor: const Color(0xFF6366F1),
            ),
          ),
          _buildSettingsTile(
            title: 'Notifications',
            subtitle: 'Enable prayer and reading reminders',
            trailing: Switch(
              value: _notifications,
              onChanged: (value) {
                setState(() {
                  _notifications = value;
                });
                _saveSetting('notifications', value);
              },
              activeColor: const Color(0xFF6366F1),
            ),
          ),

          const SizedBox(height: 24),

          // App Settings
          _buildSectionHeader('App'),
          _buildSettingsTile(
            title: 'About',
            subtitle: 'App version and information',
            onTap: () {
              _showAboutDialog();
            },
          ),
          _buildSettingsTile(
            title: 'Feedback',
            subtitle: 'Send feedback or report issues',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Feedback functionality would be implemented here')),
              );
            },
          ),
          _buildSettingsTile(
            title: 'Privacy Policy',
            subtitle: 'Read our privacy policy',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Privacy Policy would be shown here')),
              );
            },
          ),
          _buildSettingsTile(
            title: 'Rate App',
            subtitle: 'Rate us on the app store',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('App store rating would open here')),
              );
            },
          ),
          _buildSettingsTile(
            title: 'Share App',
            subtitle: 'Share with friends and family',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('App sharing functionality would be implemented here')),
              );
            },
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 8),
      child: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.white : const Color(0xFF1F2937),
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF374151) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        onTap: onTap,
        title: Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : const Color(0xFF1F2937),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.inter(
            fontSize: 14,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
        trailing: trailing ?? Icon(
          Icons.chevron_right,
          color: isDark ? Colors.grey[400] : Colors.grey,
        ),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'About Quran App',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Version 1.0.0',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'A beautiful and feature-rich Quran reading app built with Flutter.',
                style: GoogleFonts.inter(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Features:',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '• Complete Quran with Arabic text\n• English translations\n• Audio recitation support\n• Bookmarks and collections\n• Search functionality\n• Beautiful UI design\n• Dark mode support',
                style: GoogleFonts.inter(
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}

// Audio Manager (for future audio functionality)
class AudioManager {
  static final AudioPlayer _audioPlayer = AudioPlayer();
  static bool _isPlaying = false;
  static int _currentSurah = 1;
  static int _currentVerse = 1;

  static bool get isPlaying => _isPlaying;
  static int get currentSurah => _currentSurah;
  static int get currentVerse => _currentVerse;

  static Future<void> playVerse(int surah, int verse) async {
    try {
      // In a real app, you would load audio from assets or network
      // For now, this is a placeholder
      _currentSurah = surah;
      _currentVerse = verse;
      _isPlaying = true;

      // Simulate audio playback for 5 seconds
      await Future.delayed(const Duration(seconds: 5));
      _isPlaying = false;
    } catch (e) {
      _isPlaying = false;
      if (kDebugMode) {
        print('Error playing audio: $e');
      }
    }
  }

  static Future<void> pause() async {
    try {
      await _audioPlayer.pause();
      _isPlaying = false;
    } catch (e) {
      if (kDebugMode) {
        print('Error pausing audio: $e');
      }
    }
  }

  static Future<void> stop() async {
    try {
      await _audioPlayer.stop();
      _isPlaying = false;
    } catch (e) {
      if (kDebugMode) {
        print('Error stopping audio: $e');
      }
    }
  }

  static void dispose() {
    _audioPlayer.dispose();
  }
}

// Bookmark Manager (for managing bookmarks)
class BookmarkManager {
  static const String _bookmarkKey = 'quran_bookmarks';
  static const String _lastReadKey = 'last_read';

  static Future<void> addBookmark(int surah, int verse) async {
    final prefs = await SharedPreferences.getInstance();
    final bookmarks = prefs.getStringList(_bookmarkKey) ?? [];
    final bookmarkString = '$surah:$verse';

    if (!bookmarks.contains(bookmarkString)) {
      bookmarks.add(bookmarkString);
      await prefs.setStringList(_bookmarkKey, bookmarks);
    }
  }

  static Future<void> removeBookmark(int surah, int verse) async {
    final prefs = await SharedPreferences.getInstance();
    final bookmarks = prefs.getStringList(_bookmarkKey) ?? [];
    bookmarks.remove('$surah:$verse');
    await prefs.setStringList(_bookmarkKey, bookmarks);
  }

  static Future<List<Map<String, int>>> getBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final bookmarks = prefs.getStringList(_bookmarkKey) ?? [];

    return bookmarks.map((bookmark) {
      final parts = bookmark.split(':');
      return {
        'surah': int.parse(parts[0]),
        'verse': int.parse(parts[1]),
      };
    }).toList();
  }

  static Future<void> saveLastRead(int surah, int verse) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastReadKey, '$surah:$verse');
  }

  static Future<Map<String, int>?> getLastRead() async {
    final prefs = await SharedPreferences.getInstance();
    final lastRead = prefs.getString(_lastReadKey);

    if (lastRead != null) {
      final parts = lastRead.split(':');
      return {
        'surah': int.parse(parts[0]),
        'verse': int.parse(parts[1]),
      };
    }

    return null;
  }
}
