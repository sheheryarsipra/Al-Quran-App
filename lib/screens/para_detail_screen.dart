// lib/screens/para_detail_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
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

class Para {
  final int paraNumber;
  final String name;
  final String arabicName;
  final List<Verse> verses;

  Para({
    required this.paraNumber,
    required this.name,
    required this.arabicName,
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
  String toString() => name;
}

/// ---------- Screen ----------
class ParaDetailScreen extends StatefulWidget {
  final int paraNumber;

  const ParaDetailScreen({super.key, required this.paraNumber});

  @override
  State<ParaDetailScreen> createState() => _ParaDetailScreenState();
}

class _ParaDetailScreenState extends State<ParaDetailScreen> {
  late ScrollController _scrollController;
  bool _showScrollToTop = false;
  double _arabicFontSize = 24.0;
  double _translationFontSize = 16.0;
  bool _showTranslation = true;
  bool _showTransliteration = false;

  String _selectedLanguage = 'English';
  String _selectedLangCode = 'en';
  int _activeTranslationId = 131; // Default to Clear Quran
  TranslationResource? _activeTranslation;
  List<TranslationResource> _availableTranslations = [];

  late Future<Para> _paraFuture;
// Place this method inside your _ParaDetailScreenState class
  _savesetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is double) {
      await prefs.setDouble(key, value);
    } else if (value is int) {
      await prefs.setInt(key, value);
    } else if (value is String) {
      await prefs.setString(key, value);
    }
  }

  // Load saved settings method
  _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      // Load font sizes
      _arabicFontSize = prefs.getDouble('arabic_font_size') ?? 24.0;
      _translationFontSize = prefs.getDouble('translation_font_size') ?? 16.0;

      // Load display options
      _showTranslation = prefs.getBool('show_translation') ?? true;
      _showTransliteration = prefs.getBool('show_transliteration') ?? false;

      // Load language preference
      _selectedLanguage = prefs.getString('selected_language') ?? 'English';
      _selectedLangCode = prefs.getString('selected_lang_code') ?? 'en';
      _activeTranslationId = prefs.getInt('active_translation_id') ?? 131;
    });
  }
  // Para names mapping
  final Map<int, Map<String, String>> _paraNames = const {
    1: {'en': 'Alif Lam Mim', 'ar': 'الم'},
    2: {'en': 'Sayaqul', 'ar': 'سيقول'},
    3: {'en': 'Tilka al-Rusul', 'ar': 'تلك الرسل'},
    4: {'en': 'Lan Tanalu', 'ar': 'لن تنالوا'},
    5: {'en': 'Wal-Muhsanat', 'ar': 'والمحصنات'},
    6: {'en': 'La Yuhibbu Allah', 'ar': 'لا يحب الله'},
    7: {'en': 'Wa Idha Samiu', 'ar': 'وإذا سمعوا'},
    8: {'en': 'Wa Lau Anna', 'ar': 'ولو أننا'},
    9: {'en': 'Qal al-Malau', 'ar': 'قال الملأ'},
    10: {'en': 'Wa Alamu', 'ar': 'واعلموا'},
    11: {'en': 'Yatadhirun', 'ar': 'يعتذرون'},
    12: {'en': 'Wa Ma min Dabbah', 'ar': 'وما من دابة'},
    13: {'en': 'Wa Ma Ubarriu', 'ar': 'وما أبرئ'},
    14: {'en': 'Rubama', 'ar': 'ربما'},
    15: {'en': 'Subhan al-Ladhi', 'ar': 'سبحان الذي'},
    16: {'en': 'Qal Alam', 'ar': 'قال ألم'},
    17: {'en': 'Iqtaraba li\'n-Nas', 'ar': 'اقترب للناس'},
    18: {'en': 'Qad Aflaha', 'ar': 'قد أفلح'},
    19: {'en': 'Wa Qal al-Ladhina', 'ar': 'وقال الذين'},
    20: {'en': 'Amman Khalaqa', 'ar': 'أمن خلق'},
    21: {'en': 'Utlu Ma Uhiya', 'ar': 'اتل ما أوحي'},
    22: {'en': 'Wa Man Yaqnut', 'ar': 'ومن يقنت'},
    23: {'en': 'Wa Mali', 'ar': 'ومالي'},
    24: {'en': 'Faman Azlamu', 'ar': 'فمن أظلم'},
    25: {'en': 'Ilayhi Yuraddu', 'ar': 'إليه يرد'},
    26: {'en': 'Ha Mim', 'ar': 'حم'},
    27: {'en': 'Qala Fama Khatbukum', 'ar': 'قال فما خطبكم'},
    28: {'en': 'Qad Samia Allah', 'ar': 'قد سمع الله'},
    29: {'en': 'Tabarak al-Ladhi', 'ar': 'تبارك الذي'},
    30: {'en': 'Amma Yatasa\'alun', 'ar': 'عم يتساءلون'},
  };

  // Surah names
  final Map<int, String> _surahNames = const {
    1: 'Al-Fatihah', 2: 'Al-Baqarah', 3: 'Al-Imran', 4: 'An-Nisa',
    5: 'Al-Maidah', 6: 'Al-Anam', 7: 'Al-Araf', 8: 'Al-Anfal',
    9: 'At-Tawbah', 10: 'Yunus', 11: 'Hud', 12: 'Yusuf',
    13: 'Ar-Ra\'d', 14: 'Ibrahim', 15: 'Al-Hijr', 16: 'An-Nahl',
    17: 'Al-Isra', 18: 'Al-Kahf', 19: 'Maryam', 20: 'Taha',
    21: 'Al-Anbiya', 22: 'Al-Hajj', 23: 'Al-Mu\'minun', 24: 'An-Nur',
    25: 'Al-Furqan', 26: 'Ash-Shu\'ara', 27: 'An-Naml', 28: 'Al-Qasas',
    29: 'Al-Ankabut', 30: 'Ar-Rum', 31: 'Luqman', 32: 'As-Sajdah',
    33: 'Al-Ahzab', 34: 'Saba', 35: 'Fatir', 36: 'Ya-Sin',
    37: 'As-Saffat', 38: 'Sad', 39: 'Az-Zumar', 40: 'Ghafir',
    41: 'Fussilat', 42: 'Ash-Shura', 43: 'Az-Zukhruf', 44: 'Ad-Dukhan',
    45: 'Al-Jathiyah', 46: 'Al-Ahqaf', 47: 'Muhammad', 48: 'Al-Fath',
    49: 'Al-Hujurat', 50: 'Qaf', 51: 'Adh-Dhariyat', 52: 'At-Tur',
    53: 'An-Najm', 54: 'Al-Qamar', 55: 'Ar-Rahman', 56: 'Al-Waqi\'ah',
    57: 'Al-Hadid', 58: 'Al-Mujadilah', 59: 'Al-Hashr', 60: 'Al-Mumtahanah',
    61: 'As-Saff', 62: 'Al-Jumu\'ah', 63: 'Al-Munafiqun', 64: 'At-Taghabun',
    65: 'At-Talaq', 66: 'At-Tahrim', 67: 'Al-Mulk', 68: 'Al-Qalam',
    69: 'Al-Haqqah', 70: 'Al-Ma\'arij', 71: 'Nuh', 72: 'Al-Jinn',
    73: 'Al-Muzzammil', 74: 'Al-Muddaththir', 75: 'Al-Qiyamah', 76: 'Al-Insan',
    77: 'Al-Mursalat', 78: 'An-Naba', 79: 'An-Nazi\'at', 80: 'Abasa',
    81: 'At-Takwir', 82: 'Al-Infitar', 83: 'Al-Mutaffifin', 84: 'Al-Inshiqaq',
    85: 'Al-Buruj', 86: 'At-Tariq', 87: 'Al-A\'la', 88: 'Al-Ghashiyah',
    89: 'Al-Fajr', 90: 'Al-Balad', 91: 'Ash-Shams', 92: 'Al-Layl',
    93: 'Ad-Duha', 94: 'Ash-Sharh', 95: 'At-Tin', 96: 'Al-\'Alaq',
    97: 'Al-Qadr', 98: 'Al-Bayyinah', 99: 'Az-Zalzalah', 100: 'Al-\'Adiyat',
    101: 'Al-Qari\'ah', 102: 'At-Takathur', 103: 'Al-\'Asr', 104: 'Al-Humazah',
    105: 'Al-Fil', 106: 'Quraysh', 107: 'Al-Ma\'un', 108: 'Al-Kawthar',
    109: 'Al-Kafirun', 110: 'An-Nasr', 111: 'Al-Masad', 112: 'Al-Ikhlas',
    113: 'Al-Falaq', 114: 'An-Nas',
  };

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_scrollListener);
    _paraFuture = _loadPara(widget.paraNumber);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.hasClients) {
      final show = _scrollController.offset > 200;
      if (show != _showScrollToTop) {
        setState(() => _showScrollToTop = show);
      }
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
    );
  }

  /// Load Para data with error handling and caching
  Future<Para> _loadPara(int paraNumber) async {
    try {
      // Fetch available translations
      await _fetchAvailableTranslations();

      // Fetch verses
      final verses = await _fetchParaVerses(paraNumber);

      return Para(
        paraNumber: paraNumber,
        name: _paraNames[paraNumber]?['en'] ?? 'Para $paraNumber',
        arabicName: _paraNames[paraNumber]?['ar'] ?? 'الجزء $paraNumber',
        verses: verses,
      );
    } catch (e) {
      throw Exception('Failed to load Para $paraNumber: $e');
    }
  }

  Future<void> _fetchAvailableTranslations() async {
    try {
      final uri = Uri.parse('https://api.quran.com/api/v4/resources/translations?language=$_selectedLangCode');
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final translations = (data['translations'] as List?) ?? [];

        _availableTranslations = translations.map((t) => TranslationResource(
          id: t['id'] ?? 0,
          name: t['name'] ?? 'Unknown Translation',
          languageCode: t['language_name'] ?? _selectedLangCode,
        )).where((t) => t.id > 0).toList();

        // Set preferred translation
        _activeTranslation = _getPreferredTranslation();
        _activeTranslationId = _activeTranslation?.id ?? 131;
      }
    } catch (e) {
      // Fallback to default translation
      _activeTranslationId = 131;
      _activeTranslation = null;
    }
  }

  TranslationResource? _getPreferredTranslation() {
    if (_availableTranslations.isEmpty) return null;

    final preferences = {
      'en': ['Clear Quran', 'Sahih International'],
      'ur': ['Taqi Usmani', 'Jalandhry'],
      'hi': ['Hindi'],
      'fr': ['Muhammad Hamidullah'],
    };

    final prefs = preferences[_selectedLangCode] ?? [];

    for (final pref in prefs) {
      final found = _availableTranslations.firstWhere(
            (t) => t.name.toLowerCase().contains(pref.toLowerCase()),
        orElse: () => TranslationResource(id: 0, name: '', languageCode: ''),
      );
      if (found.id > 0) return found;
    }

    return _availableTranslations.first;
  }

  Future<List<Verse>> _fetchParaVerses(int paraNumber) async {
    final List<Verse> allVerses = [];
    int page = 1;
    bool hasMorePages = true;

    while (hasMorePages) {
      final uri = Uri.https('api.quran.com', '/api/v4/verses/by_juz/$paraNumber', {
        'language': _selectedLangCode,
        'words': 'true',
        'word_fields': 'text_uthmani,transliteration',
        'translations': _activeTranslationId.toString(),
        'translation_fields': 'text',
        'per_page': '50',
        'page': page.toString(),
      });

      final response = await http.get(uri);
      if (response.statusCode != 200) {
        throw Exception('API request failed');
      }

      final data = json.decode(response.body) as Map<String, dynamic>;
      final verses = (data['verses'] as List?) ?? [];
      final pagination = data['pagination'] as Map<String, dynamic>?;

      for (final verseData in verses) {
        allVerses.add(_parseVerse(verseData));
      }

      hasMorePages = pagination?['next_page'] != null;
      page++;
    }

    return allVerses;
  }

  Verse _parseVerse(Map<String, dynamic> verseData) {
    final int surahNumber = verseData['chapter_id'] ?? 0;
    final int verseNumber = verseData['verse_number'] ?? 0;

    // Arabic text
    String arabic = verseData['text_uthmani']?.toString() ?? '';
    if (arabic.isEmpty) {
      final words = (verseData['words'] as List?) ?? [];
      arabic = words.map((w) => w['text_uthmani']).where((t) => t != null).join(' ');
    }

    // Transliteration
    final words = (verseData['words'] as List?) ?? [];
    final transliteration = words
        .map((w) => w['transliteration']?['text'])
        .where((t) => t != null && t.toString().trim().isNotEmpty)
        .join(' ');

    // Translation
    String translation = '';
    final translations = (verseData['translations'] as List?) ?? [];
    if (translations.isNotEmpty) {
      translation = _cleanText(translations.first['text']?.toString() ?? '');
    }

    return Verse(
      id: verseData['id'] ?? 0,
      arabicText: arabic,
      translation: translation,
      transliteration: transliteration,
      verseNumber: verseNumber,
      surahNumber: surahNumber,
      surahName: _surahNames[surahNumber] ?? 'Surah $surahNumber',
    );
  }

  String _cleanText(String text) {
    return text
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&quot;', '"')
        .replaceAll('&apos;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .trim();
  }

  void _showSettingsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        // Pass the parent's _loadSettings method as a callback
        return _buildSettingsSheet(onSettingsChanged: _loadSettings);
      },
    );
  }

  Widget _buildSettingsSheet({required VoidCallback onSettingsChanged}){
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF374151) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(24),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Title
            Text(
              'Reading Settings',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 24),

            // Font Size
            _buildFontSizeSection(onSettingsChanged),
            const SizedBox(height: 16),

            // Display Options
            _buildDisplayOptionsSection(onSettingsChanged),
            const SizedBox(height: 16),

            // Language Selection
            _buildLanguageSection(),

            if (_activeTranslation != null) ...[
              const SizedBox(height: 16),
              _buildActiveTranslationInfo(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFontSizeSection(VoidCallback onSettingsChanged) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1F2937) : const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Font Size',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 12),

          // Arabic font size
          Text(
            'Arabic: ${_arabicFontSize.round()}pt',
            style: GoogleFonts.inter(
              color: isDark ? Colors.grey[300] : Colors.grey[600],
            ),
          ),
          Slider(
            value: _arabicFontSize,
            min: 18.0,
            max: 32.0,
            divisions: 14,
            activeColor: const Color(0xFF6366F1),
            inactiveColor: const Color(0xFF6366F1).withOpacity(0.3),
            onChanged: (value) {
              setState(() => _arabicFontSize = value);
              _savesetting('arabic_font_size', value); // Save the value
            },
          ),

          // Translation font size
          Text(
            'Translation: ${_translationFontSize.round()}pt',
            style: GoogleFonts.inter(
              color: isDark ? Colors.grey[300] : Colors.grey[600],
            ),
          ),
          Slider(
            value: _translationFontSize,
            min: 12.0,
            max: 20.0,
            divisions: 8,
            activeColor: const Color(0xFF6366F1),
            inactiveColor: const Color(0xFF6366F1).withOpacity(0.3),
            onChanged: (value) {
              setState(() => _translationFontSize = value);
              _savesetting('translation_font_size', value);
              onSettingsChanged(); // Call the callback
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDisplayOptionsSection(VoidCallback onSettingsChanged) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1F2937) : const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Display Options',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 12),

          SwitchListTile(
            title: Text(
              'Show Translation',
              style: GoogleFonts.inter(
                color: isDark ? Colors.white : const Color(0xFF1F2937),
              ),
            ),
            value: _showTranslation,
            activeColor: const Color(0xFF6366F1),
            onChanged: (value) {
              setState(() => _showTranslation = value);
              _savesetting('show_translation', value);
              onSettingsChanged(); // Call the callback
            },
            contentPadding: EdgeInsets.zero,
          ),

          SwitchListTile(
            title: Text(
              'Show Transliteration',
              style: GoogleFonts.inter(
                color: isDark ? Colors.white : const Color(0xFF1F2937),
              ),
            ),
            value: _showTransliteration,
            activeColor: const Color(0xFF6366F1),
            onChanged: (value) {
              setState(() => _showTransliteration = value);
              _savesetting('show_transliteration', value);
              onSettingsChanged(); // Call the callback
            },
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSection() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1F2937) : const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Translation Language',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            value: _selectedLanguage,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF6366F1)),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            dropdownColor: isDark ? const Color(0xFF374151) : Colors.white,
            items: const [
              DropdownMenuItem(value: 'English', child: Text('English')),
              DropdownMenuItem(value: 'Urdu', child: Text('Urdu')),
              DropdownMenuItem(value: 'Hindi', child: Text('Hindi')),
              DropdownMenuItem(value: 'French', child: Text('French')),
            ],
            onChanged: (value) {
              if (value != null) {
                final langCode = {
                  'English': 'en',
                  'Urdu': 'ur',
                  'Hindi': 'hi',
                  'French': 'fr',
                }[value]!;

                setState(() {
                  _selectedLanguage = value;
                  _selectedLangCode = langCode;
                  _paraFuture = _loadPara(widget.paraNumber);
                });

                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActiveTranslationInfo() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF6366F1).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF6366F1).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Active Translation',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: const Color(0xFF6366F1),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _activeTranslation!.name,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: isDark ? Colors.white : const Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1F2937) : const Color(0xFFF8F9FA),
      appBar: _buildAppBar(),
      body: FutureBuilder<Para>(
        future: _paraFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoadingState();
          } else if (snapshot.hasError) {
            return _buildErrorState(snapshot.error.toString());
          } else if (snapshot.hasData) {
            return _buildContentState(snapshot.data!);
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: _showScrollToTop
          ? FloatingActionButton(
        onPressed: _scrollToTop,
        backgroundColor: const Color(0xFF6366F1),
        child: const Icon(Icons.keyboard_arrow_up, color: Colors.white),
      )
          : null,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF6366F1)),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        'Para ${widget.paraNumber}',
        style: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF6366F1),
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.bookmark_outline, color: Color(0xFF6366F1)),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Bookmark added'),
                duration: Duration(seconds: 1),
              ),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.settings, color: Color(0xFF6366F1)),
          onPressed: _showSettingsSheet,
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Color(0xFF6366F1)),
          const SizedBox(height: 16),
          Text(
            'Loading Para...',
            style: GoogleFonts.inter(
              color: isDark ? Colors.white : const Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Failed to load Para ${widget.paraNumber}',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF1F2937),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _paraFuture = _loadPara(widget.paraNumber);
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentState(Para para) {
    final groupedVerses = <int, List<Verse>>{};
    for (final verse in para.verses) {
      groupedVerses.putIfAbsent(verse.surahNumber, () => []).add(verse);
    }

    return Stack(
      children: [
        ListView(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          children: [
            // Para Header
            _buildParaHeader(para),
            const SizedBox(height: 24),

            // Verses grouped by Surah
            ...groupedVerses.entries.map((entry) {
              return _buildSurahSection(entry.key, entry.value);
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildParaHeader(Para para) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            para.arabicName,
            style: GoogleFonts.amiri(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            para.name,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Para ${para.paraNumber} • ${para.verses.length} verses',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSurahSection(int surahNumber, List<Verse> verses) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Surah Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    surahNumber.toString(),
                    style: GoogleFonts.inter(
                      color: const Color(0xFF6366F1),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      verses.first.surahName,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                    Text(
                      '${verses.length} verses in this para',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Bismillah for new Surah (except At-Tawbah)
        if (surahNumber != 9 && verses.first.verseNumber == 1) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20),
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
            child: Text(
              'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
              style: GoogleFonts.amiri(
                fontSize: 22,
                color: isDark ? Colors.white : const Color(0xFF1F2937),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
            ),
          ),
        ],

        // Verses
        ...verses.map((verse) => _buildVerseCard(verse)),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildVerseCard(Verse verse) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Verse Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${verse.surahName} ${verse.verseNumber}',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    '${verse.verseNumber}',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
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
                fontSize: _arabicFontSize,
                height: 2.0,
                color: isDark ? Colors.white : const Color(0xFF1F2937),
              ),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
            ),
          ),

          if (_showTransliteration && verse.transliteration.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              verse.transliteration,
              style: GoogleFonts.inter(
                fontSize: _translationFontSize * 0.9,
                fontStyle: FontStyle.italic,
                color: isDark ? Colors.grey[300] : Colors.grey[700],
                height: 1.4,
              ),
            ),
          ],

          if (_showTranslation && verse.translation.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              verse.translation,
              style: GoogleFonts.inter(
                fontSize: _translationFontSize,
                color: isDark ? Colors.grey[300] : Colors.grey[700],
                height: 1.6,
              ),
            ),
          ],
        ],
      ),
    );
  }
}