// lib/screens/hijb_detail_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quran/quran.dart' as quran;

/// ---------- Models ----------
class HizbVerse {
  final int id;
  final String arabicText;
  final String translation;
  final String transliteration;
  final int verseNumber;
  final int surahNumber;
  final String surahName;
  final int juzNumber;

  HizbVerse({
    required this.id,
    required this.arabicText,
    required this.translation,
    required this.transliteration,
    required this.verseNumber,
    required this.surahNumber,
    required this.surahName,
    required this.juzNumber,
  });
}

class HizbData {
  final int hizbNumber;
  final int juzNumber;
  final int startPage;
  final int endPage;
  final List<HizbVerse> verses;
  final String hizbName;

  HizbData({
    required this.hizbNumber,
    required this.juzNumber,
    required this.startPage,
    required this.endPage,
    required this.verses,
    required this.hizbName,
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
class HizbDetailScreen extends StatefulWidget {
  final int number;

  const HizbDetailScreen({super.key, required this.number});

  @override
  State<HizbDetailScreen> createState() => _HizbDetailScreenState();
}

class _HizbDetailScreenState extends State<HizbDetailScreen> {
  bool _isDarkMode = false;
  double _fontSize = 22.0;
  bool _showTranslation = true;
  bool _showTransliteration = false;
  bool _isLoading = true;
  String _error = '';

  String _selectedLangLabel = 'English';
  String _selectedLangCode = 'en';
  int _activeTranslationId = 131;
  TranslationResource? _activeTranslationRes;
  List<TranslationResource> _availableTranslations = [];

  HizbData? _hizbData;

  // Hizb names in Arabic
  final Map<int, String> _hizbNames = const {
    1: 'الحزب الأول', 2: 'الحزب الثاني', 3: 'الحزب الثالث', 4: 'الحزب الرابع',
    5: 'الحزب الخامس', 6: 'الحزب السادس', 7: 'الحزب السابع', 8: 'الحزب الثامن',
    9: 'الحزب التاسع', 10: 'الحزب العاشر', 11: 'الحزب الحادي عشر', 12: 'الحزب الثاني عشر',
    13: 'الحزب الثالث عشر', 14: 'الحزب الرابع عشر', 15: 'الحزب الخامس عشر', 16: 'الحزب السادس عشر',
    17: 'الحزب السابع عشر', 18: 'الحزب الثامن عشر', 19: 'الحزب التاسع عشر', 20: 'الحزب العشرون',
    21: 'الحزب الحادي والعشرون', 22: 'الحزب الثاني والعشرون', 23: 'الحزب الثالث والعشرون', 24: 'الحزب الرابع والعشرون',
    25: 'الحزب الخامس والعشرون', 26: 'الحزب السادس والعشرون', 27: 'الحزب السابع والعشرون', 28: 'الحزب الثامن والعشرون',
    29: 'الحزب التاسع والعشرون', 30: 'الحزب الثلاثون', 31: 'الحزب الحادي والثلاثون', 32: 'الحزب الثاني والثلاثون',
    33: 'الحزب الثالث والثلاثون', 34: 'الحزب الرابع والثلاثون', 35: 'الحزب الخامس والثلاثون', 36: 'الحزب السادس والثلاثون',
    37: 'الحزب السابع والثلاثون', 38: 'الحزب الثامن والثلاثون', 39: 'الحزب التاسع والثلاثون', 40: 'الحزب الأربعون',
    41: 'الحزب الحادي والأربعون', 42: 'الحزب الثاني والأربعون', 43: 'الحزب الثالث والأربعون', 44: 'الحزب الرابع والأربعون',
    45: 'الحزب الخامس والأربعون', 46: 'الحزب السادس والأربعون', 47: 'الحزب السابع والأربعون', 48: 'الحزب الثامن والأربعون',
    49: 'الحزب التاسع والأربعون', 50: 'الحزب الخمسون', 51: 'الحزب الحادي والخمسون', 52: 'الحزب الثاني والخمسون',
    53: 'الحزب الثالث والخمسون', 54: 'الحزب الرابع والخمسون', 55: 'الحزب الخامس والخمسون', 56: 'الحزب السادس والخمسون',
    57: 'الحزب السابع والخمسون', 58: 'الحزب الثامن والخمسون', 59: 'الحزب التاسع والخمسون', 60: 'الحزب الستون',
  };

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
    _loadSettings();
    _loadHizbData();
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

  /// Loads Hizb data with improved logic
  Future<void> _loadHizbData() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      // Load translations first
      if (_availableTranslations.isEmpty) {
        _availableTranslations = await _fetchTranslationsForLanguage(_selectedLangCode);
        if (_availableTranslations.isNotEmpty) {
          _activeTranslationRes = _pickPreferredTranslation(_availableTranslations, _selectedLangCode);
          _activeTranslationId = _activeTranslationRes!.id;
        }
      }

      // Calculate which pages this hizb covers
      final hizbPages = _getHizbPages(widget.number);
      final startPage = hizbPages['start']!;
      final endPage = hizbPages['end']!;

      // Fetch verses from multiple pages if needed
      final List<HizbVerse> allVerses = [];

      for (int page = startPage; page <= endPage; page++) {
        final pageVerses = await _loadPageVerses(page);
        allVerses.addAll(pageVerses);
      }

      // Filter verses that actually belong to this hizb
      final hizbVerses = _filterVersesForHizb(allVerses, widget.number);

      final hizbData = HizbData(
        hizbNumber: widget.number,
        juzNumber: ((widget.number - 1) ~/ 2) + 1, // Each Juz has 2 Hizbs
        startPage: startPage,
        endPage: endPage,
        verses: hizbVerses,
        hizbName: _hizbNames[widget.number] ?? 'الحزب ${widget.number}',
      );

      setState(() {
        _hizbData = hizbData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  /// Get page range for a given hizb
  Map<String, int> _getHizbPages(int hizbNumber) {
    // Approximate calculation - each hizb is roughly 10 pages
    // This is a simplified mapping, in reality it varies
    final startPage = ((hizbNumber - 1) * 10) + 1;
    final endPage = (startPage + 9).clamp(1, 604);

    return {
      'start': startPage.clamp(1, 604),
      'end': endPage,
    };
  }

  /// Load verses for a specific page using Quran.com API
  Future<List<HizbVerse>> _loadPageVerses(int page) async {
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

    final List<HizbVerse> results = [];
    for (final v in versesJson) {
      final int id = v['id'] ?? 0;
      final int surahNumber = v['chapter_id'] ?? 0;
      final int verseNumber = v['verse_number'] ?? 0;
      final int juzNumber = v['juz_number'] ?? 0;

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

      results.add(HizbVerse(
        id: id,
        arabicText: arabic,
        translation: translation,
        transliteration: transliteration,
        verseNumber: verseNumber,
        surahNumber: surahNumber,
        surahName: surahName,
        juzNumber: juzNumber,
      ));
    }

    return results;
  }

  /// Filter verses that belong to the specific hizb
  List<HizbVerse> _filterVersesForHizb(List<HizbVerse> verses, int hizbNumber) {
    // For now, return all verses from the pages
    // In a more accurate implementation, you would filter based on actual hizb boundaries
    return verses;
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
                      _availableTranslations.clear();
                      _loadHizbData();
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
          title: Text('Hizb ${widget.number}'),
          actions: [
            IconButton(
              icon: const Icon(Icons.bookmark_outline),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Hizb ${widget.number} bookmarked!'),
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
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: _isDarkMode ? const Color(0xFF8B5CF6) : const Color(0xFF6366F1),
            ),
            const SizedBox(height: 16),
            Text(
              'Loading Hizb ${widget.number}...',
              style: GoogleFonts.inter(
                color: _isDarkMode ? Colors.white : const Color(0xFF1F2937),
              ),
            ),
          ],
        ),
      );
    }

    if (_error.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red[400],
              ),
              const SizedBox(height: 16),
              Text(
                'Failed to load Hizb ${widget.number}',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: _isDarkMode ? Colors.white : const Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _error,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loadHizbData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Retry',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_hizbData == null || _hizbData!.verses.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.menu_book_outlined,
              size: 64,
              color: _isDarkMode ? Colors.grey[400] : Colors.grey[500],
            ),
            const SizedBox(height: 16),
            Text(
              'No verses found for Hizb ${widget.number}',
              style: GoogleFonts.inter(
                color: _isDarkMode ? Colors.white : const Color(0xFF1F2937),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Hizb Header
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
                'Hizb ${_hizbData!.hizbNumber}',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _hizbData!.hizbName,
                style: GoogleFonts.amiri(
                  fontSize: 20,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildInfoChip('Juz ${_hizbData!.juzNumber}'),
                  _buildInfoChip('Pages ${_hizbData!.startPage}-${_hizbData!.endPage}'),
                  _buildInfoChip('${_hizbData!.verses.length} Verses'),
                ],
              ),
            ],
          ),
        ),

        // Verses List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _hizbData!.verses.length,
            itemBuilder: (context, index) {
              return _buildVerseWidget(_hizbData!.verses[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 12,
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildVerseWidget(HizbVerse verse) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _isDarkMode ? const Color(0xFF374151) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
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
                  IconButton(
                    icon: Icon(
                      Icons.copy,
                      size: 18,
                      color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                    ),
                    onPressed: () => _copyVerse(verse),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.share,
                      size: 18,
                      color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                    ),
                    onPressed: () => _shareVerse(verse),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.volume_up,
                      size: 18,
                      color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                    ),
                    onPressed: () => _playAudio(verse),
                  ),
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

  void _copyVerse(HizbVerse verse) {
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

  void _shareVerse(HizbVerse verse) {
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

  void _playAudio(HizbVerse verse) {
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