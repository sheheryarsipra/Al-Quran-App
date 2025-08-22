// lib/screens/page_detail_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ---------- Models ----------
class Verse {
  final int id;
  final String arabicText;
  final String translation;
  final String transliteration;
  final int verseNumber;
  final int surahNumber;
  final String surahName;

  Verse({
    required this.id,
    required this.arabicText,
    required this.translation,
    required this.transliteration,
    required this.verseNumber,
    required this.surahNumber,
    required this.surahName,
  });
}

class PageData {
  final int pageNumber;
  final int paraNumber;
  final int hizbNumber;
  final List<Verse> verses;

  PageData({
    required this.pageNumber,
    required this.paraNumber,
    required this.hizbNumber,
    required this.verses,
  });
}

class TranslationResource {
  final int id;
  final String name;
  final String languageCode;

  TranslationResource({
    required this.id,
    required this.name,
    required this.languageCode,
  });

  @override
  String toString() => '$name (#$id)';
}

/// ---------- Screen ----------
class PageDetailScreen extends StatefulWidget {
  final int pageNumber;

  const PageDetailScreen({super.key, required this.pageNumber});

  @override
  State<PageDetailScreen> createState() => _PageDetailScreenState();
}

class _PageDetailScreenState extends State<PageDetailScreen> {
  late PageController _pageController;
  int _currentPage = 0;
  bool _isDarkMode = false;
  double _fontSize = 22.0;
  bool _showTranslation = true;
  bool _showTransliteration = false;

  String _selectedLangLabel = 'English';
  String _selectedLangCode = 'en';
  int _activeTranslationId = 131;
  TranslationResource? _activeTranslationRes;
  List<TranslationResource> _availableTranslations = [];

  final Map<int, Future<PageData>> _pageDataCache = {};

  // Full Surah names 1–114
  final Map<int, String> _surahNames = const {
    1: 'Al-Fatihah', 2: 'Al-Baqarah', 3: 'Al-Imran', 4: 'An-Nisa',
    5: 'Al-Maidah', 6: 'Al-Anam', 7: 'Al-Araf', 8: 'Al-Anfal',
    9: 'At-Tawbah', 10: 'Yunus', 11: 'Hud', 12: 'Yusuf',
    13: 'Ar-Ra’d', 14: 'Ibrahim', 15: 'Al-Hijr', 16: 'An-Nahl',
    17: 'Al-Isra', 18: 'Al-Kahf', 19: 'Maryam', 20: 'Taha',
    21: 'Al-Anbiya', 22: 'Al-Hajj', 23: 'Al-Mu’minun', 24: 'An-Nur',
    25: 'Al-Furqan', 26: 'Ash-Shu’ara', 27: 'An-Naml', 28: 'Al-Qasas',
    29: 'Al-Ankabut', 30: 'Ar-Rum', 31: 'Luqman', 32: 'As-Sajdah',
    33: 'Al-Ahzab', 34: 'Saba', 35: 'Fatir', 36: 'Ya-Sin',
    37: 'As-Saffat', 38: 'Sad', 39: 'Az-Zumar', 40: 'Ghafir',
    41: 'Fussilat', 42: 'Ash-Shura', 43: 'Az-Zukhruf', 44: 'Ad-Dukhan',
    45: 'Al-Jathiyah', 46: 'Al-Ahqaf', 47: 'Muhammad', 48: 'Al-Fath',
    49: 'Al-Hujurat', 50: 'Qaf', 51: 'Adh-Dhariyat', 52: 'At-Tur',
    53: 'An-Najm', 54: 'Al-Qamar', 55: 'Ar-Rahman', 56: 'Al-Waqi’ah',
    57: 'Al-Hadid', 58: 'Al-Mujadilah', 59: 'Al-Hashr', 60: 'Al-Mumtahanah',
    61: 'As-Saff', 62: 'Al-Jumu’ah', 63: 'Al-Munafiqun', 64: 'At-Taghabun',
    65: 'At-Talaq', 66: 'At-Tahrim', 67: 'Al-Mulk', 68: 'Al-Qalam',
    69: 'Al-Haqqah', 70: 'Al-Ma’arij', 71: 'Nuh', 72: 'Al-Jinn',
    73: 'Al-Muzzammil', 74: 'Al-Muddaththir', 75: 'Al-Qiyamah', 76: 'Al-Insan',
    77: 'Al-Mursalat', 78: 'An-Naba', 79: 'An-Nazi’at', 80: 'Abasa',
    81: 'At-Takwir', 82: 'Al-Infitar', 83: 'Al-Mutaffifin', 84: 'Al-Inshiqaq',
    85: 'Al-Buruj', 86: 'At-Tariq', 87: 'Al-A’la', 88: 'Al-Ghashiyah',
    89: 'Al-Fajr', 90: 'Al-Balad', 91: 'Ash-Shams', 92: 'Al-Layl',
    93: 'Ad-Duha', 94: 'Ash-Sharh', 95: 'At-Tin', 96: 'Al-‘Alaq',
    97: 'Al-Qadr', 98: 'Al-Bayyinah', 99: 'Az-Zalzalah', 100: 'Al-‘Adiyat',
    101: 'Al-Qari’ah', 102: 'At-Takathur', 103: 'Al-‘Asr', 104: 'Al-Humazah',
    105: 'Al-Fil', 106: 'Quraysh', 107: 'Al-Ma’un', 108: 'Al-Kawthar',
    109: 'Al-Kafirun', 110: 'An-Nasr', 111: 'Al-Masad', 112: 'Al-Ikhlas',
    113: 'Al-Falaq', 114: 'An-Nas',
  };

  @override
  void initState() {
    super.initState();
    _currentPage = widget.pageNumber - 1; // Convert to 0-based index
    _pageController = PageController(initialPage: _currentPage);
    _loadSettings();
    _preloadPages();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('dark_mode') ?? false;
      _fontSize = prefs.getDouble('font_size') ?? 22.0;
      _showTranslation = prefs.getBool('show_translation') ?? true;
      _showTransliteration = prefs.getBool('show_transliteration') ?? false;
      _selectedLangLabel = prefs.getString('selected_lang_label') ?? 'English';
      _selectedLangCode = prefs.getString('selected_lang_code') ?? 'en';
    });
  }

  _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', _isDarkMode);
    await prefs.setDouble('font_size', _fontSize);
    await prefs.setBool('show_translation', _showTranslation);
    await prefs.setBool('show_transliteration', _showTransliteration);
    await prefs.setString('selected_lang_label', _selectedLangLabel);
    await prefs.setString('selected_lang_code', _selectedLangCode);
  }

  void _preloadPages() {
    // Preload current page and adjacent pages
    for (int i = -2; i <= 2; i++) {
      final pageNum = _currentPage + 1 + i; // Convert back to 1-based
      if (pageNum >= 1 && pageNum <= 604) {
        _pageDataCache[pageNum] = _loadPage(pageNum);
      }
    }
  }

  /// Loads translations list, then loads the full Page.
  Future<PageData> _loadPage(int page) async {
    try {
      if (_availableTranslations.isEmpty) {
        _availableTranslations = await _fetchTranslationsForLanguage(_selectedLangCode);
        if (_availableTranslations.isNotEmpty) {
          _activeTranslationRes = _pickPreferredTranslation(_availableTranslations, _selectedLangCode);
          _activeTranslationId = _activeTranslationRes!.id;
        }
      }
    } catch (_) {
      _availableTranslations = [];
      _activeTranslationRes = null;
      _activeTranslationId = 131;
    }

    final uri = Uri.https(
      'api.quran.com',
      '/api/v4/verses/by_page/$page',
      {
        'language': _selectedLangCode,
        'words': 'true',
        'word_fields': 'text_uthmani,transliteration',
        'translations': '$_activeTranslationId',
        'translation_fields': 'text',
        'per_page': '200',
      },
    );

    final resp = await http.get(uri);
    if (resp.statusCode != 200) {
      throw Exception('Failed to load Page $page: ${resp.statusCode}');
    }

    final body = json.decode(resp.body) as Map<String, dynamic>;
    final versesJson = (body['verses'] as List?) ?? [];
    final meta = (body['meta'] as Map<String, dynamic>?) ?? {};

    final List<Verse> results = [];
    for (final v in versesJson) {
      final int id = v['id'] ?? 0;
      final int surahNumber = v['chapter_id'] ?? 0;
      final int verseNumber = v['verse_number'] ?? 0;
      String arabic = (v['text_uthmani'] ?? '') as String;
      if (arabic.trim().isEmpty) {
        final words = (v['words'] as List?) ?? [];
        arabic = words
            .map((w) => w['text_uthmani'])
            .where((s) => s != null)
            .join(' ');
      }
      final words = (v['words'] as List?) ?? [];
      final transliteration = words
          .map((w) => (w['transliteration']?['text']) as String?)
          .where((s) => s != null && s!.trim().isNotEmpty)
          .join(' ')
          .trim();
      String translation = '';
      final translations = (v['translations'] as List?) ?? [];
      if (translations.isNotEmpty) {
        translation = _stripHtml((translations.first['text'] ?? '').toString());
      }
      final surahName = _surahNames[surahNumber] ?? 'Surah $surahNumber';

      results.add(Verse(
        id: id,
        arabicText: arabic,
        translation: translation,
        transliteration: transliteration,
        verseNumber: verseNumber,
        surahNumber: surahNumber,
        surahName: surahName,
      ));
    }

    return PageData(
      pageNumber: page,
      paraNumber: meta['juz_number'] ?? 0,
      hizbNumber: meta['hizb_number'] ?? 0,
      verses: results,
    );
  }

  Future<List<TranslationResource>> _fetchTranslationsForLanguage(String langCode) async {
    final uri = Uri.parse('https://api.quran.com/api/v4/resources/translations?language=$langCode');
    final resp = await http.get(uri);
    if (resp.statusCode != 200) throw Exception('Failed to list translations');
    final data = json.decode(resp.body) as Map<String, dynamic>;
    final list = (data['translations'] as List?) ?? [];
    return list.map((e) {
      return TranslationResource(
        id: e['id'] ?? e['resource_id'] ?? 0,
        name: (e['name'] ?? e['resource_name'] ?? 'Translation').toString(),
        languageCode: (e['language'] ?? e['language_name'] ?? langCode).toString(),
      );
    }).where((t) => t.id != 0).toList();
  }

  TranslationResource _pickPreferredTranslation(List<TranslationResource> list, String langCode) {
    final preferences = <String, List<String>>{
      'en': ['The Clear Quran', 'Sahih International', 'Dr. Mustafa Khattab'],
      'ur': ['Taqi Usmani', 'Jalandhry', 'Ahmed Raza Khan'],
      'hi': ['Hindi'],
      'fr': ['Muhammad Hamidullah', 'French'],
    };
    final prefs = preferences[langCode] ?? [];
    for (final p in prefs) {
      final found = list.firstWhere(
            (t) => t.name.toLowerCase().contains(p.toLowerCase()),
        orElse: () => TranslationResource(id: 0, name: '', languageCode: langCode),
      );
      if (found.id != 0) return found;
    }
    return list.first;
  }

  String _stripHtml(String html) {
    final noTags = html.replaceAll(RegExp(r'<[^>]*>'), '');
    return noTags
        .replaceAll('&quot;', '"')
        .replaceAll('&apos;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .trim();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });

    // Preload adjacent pages
    for (int i = -1; i <= 1; i++) {
      final pageNum = index + 1 + i; // Convert to 1-based
      if (pageNum >= 1 && pageNum <= 604 && !_pageDataCache.containsKey(pageNum)) {
        _pageDataCache[pageNum] = _loadPage(pageNum);
      }
    }
  }

  void _showSettingsBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: BoxDecoration(
            color: _isDarkMode ? const Color(0xFF374151) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reading Settings',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _isDarkMode ? Colors.white : const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 20),

                // Dark Mode Toggle
                Container(
                  decoration: BoxDecoration(
                    color: _isDarkMode ? const Color(0xFF4B5563) : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SwitchListTile(
                    title: Text(
                      'Dark Mode',
                      style: GoogleFonts.inter(
                        color: _isDarkMode ? Colors.white : const Color(0xFF1F2937),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    value: _isDarkMode,
                    activeColor: const Color(0xFF6366F1),
                    onChanged: (value) {
                      setState(() {
                        _isDarkMode = value;
                      });
                      setModalState(() {});
                      _saveSettings();
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Font Size
                Text(
                  'Font Size: ${_fontSize.toInt()}',
                  style: GoogleFonts.inter(
                    color: _isDarkMode ? Colors.white : const Color(0xFF1F2937),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Slider(
                  value: _fontSize,
                  min: 16.0,
                  max: 32.0,
                  divisions: 16,
                  activeColor: const Color(0xFF6366F1),
                  onChanged: (value) {
                    setState(() {
                      _fontSize = value;
                    });
                    setModalState(() {});
                    _saveSettings();
                  },
                ),

                const SizedBox(height: 16),

                // Translation Toggle
                Container(
                  decoration: BoxDecoration(
                    color: _isDarkMode ? const Color(0xFF4B5563) : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SwitchListTile(
                    title: Text(
                      'Show Translation',
                      style: GoogleFonts.inter(
                        color: _isDarkMode ? Colors.white : const Color(0xFF1F2937),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    value: _showTranslation,
                    activeColor: const Color(0xFF6366F1),
                    onChanged: (value) {
                      setState(() {
                        _showTranslation = value;
                      });
                      setModalState(() {});
                      _saveSettings();
                    },
                  ),
                ),

                const SizedBox(height: 8),

                // Transliteration Toggle
                Container(
                  decoration: BoxDecoration(
                    color: _isDarkMode ? const Color(0xFF4B5563) : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SwitchListTile(
                    title: Text(
                      'Show Transliteration',
                      style: GoogleFonts.inter(
                        color: _isDarkMode ? Colors.white : const Color(0xFF1F2937),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    value: _showTransliteration,
                    activeColor: const Color(0xFF6366F1),
                    onChanged: (value) {
                      setState(() {
                        _showTransliteration = value;
                      });
                      setModalState(() {});
                      _saveSettings();
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Language Selection
                Text(
                  'Translation Language:',
                  style: GoogleFonts.inter(
                    color: _isDarkMode ? Colors.white : const Color(0xFF1F2937),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _isDarkMode ? const Color(0xFF4B5563) : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _isDarkMode ? const Color(0xFF6B7280) : const Color(0xFFD1D5DB),
                    ),
                  ),
                  child: DropdownButton<String>(
                    value: _selectedLangLabel,
                    isExpanded: true,
                    underline: const SizedBox(),
                    dropdownColor: _isDarkMode ? const Color(0xFF374151) : Colors.white,
                    style: GoogleFonts.inter(
                      color: _isDarkMode ? Colors.white : const Color(0xFF1F2937),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'English', child: Text('English')),
                      DropdownMenuItem(value: 'Urdu', child: Text('Urdu')),
                      DropdownMenuItem(value: 'Hindi', child: Text('Hindi')),
                      DropdownMenuItem(value: 'French', child: Text('French')),
                    ],
                    onChanged: (val) async {
                      if (val == null) return;
                      final lc = {
                        'English': 'en',
                        'Urdu': 'ur',
                        'Hindi': 'hi',
                        'French': 'fr',
                      }[val]!;

                      setState(() {
                        _selectedLangLabel = val;
                        _selectedLangCode = lc;
                      });
                      setModalState(() {});
                      _saveSettings();

                      // Clear cache and reload
                      _pageDataCache.clear();
                      _availableTranslations.clear();
                      _preloadPages();
                    },
                  ),
                ),

                const SizedBox(height: 16),
                if (_activeTranslationRes != null) ...[
                  Text(
                    'Using translation:',
                    style: GoogleFonts.inter(
                      color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_activeTranslationRes!.name} (#${_activeTranslationRes!.id})',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF6366F1),
                      fontSize: 14,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _isDarkMode
          ? ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1F2937),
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
      )
          : ThemeData.light().copyWith(
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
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
      child: Scaffold(
        appBar: AppBar(
          title: Text('Page ${_currentPage + 1}'),
          actions: [
            IconButton(
              icon: const Icon(Icons.bookmark_outline),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Page ${_currentPage + 1} bookmarked!'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: _showSettingsBottomSheet,
            ),
          ],
        ),
        body: PageView.builder(
          controller: _pageController,
          onPageChanged: _onPageChanged,
          itemCount: 604,
          itemBuilder: (context, index) {
            final pageNumber = index + 1;
            return FutureBuilder<PageData>(
              future: _pageDataCache[pageNumber],
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: _isDarkMode ? const Color(0xFF8B5CF6) : const Color(0xFF6366F1),
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Failed to load page $pageNumber\n${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          color: _isDarkMode ? Colors.white : const Color(0xFF1F2937),
                        ),
                      ),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return Center(
                    child: Text(
                      'No data found for page $pageNumber',
                      style: GoogleFonts.inter(
                        color: _isDarkMode ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                  );
                }

                return _buildPageContent(snapshot.data!);
              },
            );
          },
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: _isDarkMode ? const Color(0xFF374151) : Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Page ${_currentPage + 1} of 604',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF6366F1),
                      fontSize: 14,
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

  Widget _buildPageContent(PageData pageData) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Page Header
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 20),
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
                  'Para ${pageData.paraNumber} • Hizb ${pageData.hizbNumber}',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Page ${pageData.pageNumber}',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${pageData.verses.length} verses',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          // Verses Content
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: pageData.verses.map((verse) => _buildVerseWidget(verse)).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerseWidget(Verse verse) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Verse number and surah info
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${verse.surahName} ${verse.verseNumber}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF6366F1),
                  ),
                ),
              ),
              const Spacer(),
              // Action buttons
              Row(
                children: [
                  // IconButton(
                  //   icon: Icon(
                  //     Icons.copy,
                  //     size: 18,
                  //     color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  //   ),
                  //   onPressed: () => _copyVerse(verse),
                  // ),
                  // IconButton(
                  //   icon: Icon(
                  //     Icons.share,
                  //     size: 18,
                  //     color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  //   ),
                  //   onPressed: () => _shareVerse(verse),
                  // ),
                  // IconButton(
                  //   icon: Icon(
                  //     Icons.volume_up,
                  //     size: 18,
                  //     color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  //   ),
                  //   onPressed: () => _playAudio(verse),
                  // ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Arabic Text
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              verse.arabicText,
              style: GoogleFonts.amiri(
                fontSize: _fontSize + 4,
                height: 2.0,
                color: _isDarkMode ? Colors.white : const Color(0xFF1F2937),
              ),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
            ),
          ),

          if (_showTransliteration && verse.transliteration.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              verse.transliteration,
              style: GoogleFonts.inter(
                fontSize: _fontSize - 2,
                fontStyle: FontStyle.italic,
                color: const Color(0xFF6366F1),
                height: 1.4,
              ),
            ),
          ],

          if (_showTranslation && verse.translation.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              verse.translation,
              style: GoogleFonts.inter(
                fontSize: _fontSize - 2,
                height: 1.6,
                color: _isDarkMode ? Colors.grey[300] : Colors.grey[700],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _copyVerse(Verse verse) {
    final text = '${verse.arabicText}\n\n${verse.translation}\n\n(${verse.surahName} ${verse.verseNumber})';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Verse copied to clipboard',
          style: GoogleFonts.inter(),
        ),
        duration: const Duration(seconds: 1),
        backgroundColor: const Color(0xFF6366F1),
      ),
    );
  }

  void _shareVerse(Verse verse) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Share functionality coming soon',
          style: GoogleFonts.inter(),
        ),
        duration: const Duration(seconds: 1),
        backgroundColor: const Color(0xFF6366F1),
      ),
    );
  }

  void _playAudio(Verse verse) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Audio playback coming soon',
          style: GoogleFonts.inter(),
        ),
        duration: const Duration(seconds: 1),
        backgroundColor: const Color(0xFF6366F1),
      ),
    );
  }
}