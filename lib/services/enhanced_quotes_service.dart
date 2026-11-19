import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

class Quote {
  final String text;
  final String author;
  final String category;
  final String era;
  final String biography;
  final String difficulty;

  const Quote({
    required this.text,
    required this.author,
    required this.category,
    required this.era,
    required this.biography,
    this.difficulty = 'Medium',
  });

  factory Quote.fromJson(Map<String, dynamic> json, String category) {
    // Normalize text to handle apostrophe encoding issues
    String normalizedText = json['text'] ?? '';
    normalizedText = _normalizeApostrophes(normalizedText);
    
    return Quote(
      text: normalizedText,
      author: json['author'] ?? '',
      category: category,
      era: json['era'] ?? '',
      biography: json['biography'] ?? '',
      difficulty: json['difficulty'] ?? 'Medium',
    );
  }

  // Normalize apostrophes to handle various encoding formats
  static String _normalizeApostrophes(String text) {
    return text
        .replaceAll(''', "'")      // Replace curly apostrophe with straight
        .replaceAll(''', "'")      // Replace left curly apostrophe
        .replaceAll('&#39;', "'")  // Replace HTML entity
        .replaceAll('&apos;', "'") // Replace XML entity
        .replaceAll('&rsquo;', "'"); // Replace right single quotation mark entity
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'author': author,
      'category': category,
      'era': era,
      'biography': biography,
      'difficulty': difficulty,
    };
  }
}

class PuzzleCategory {
  final String name;
  final List<Quote> puzzles;

  const PuzzleCategory({
    required this.name,
    required this.puzzles,
  });

  factory PuzzleCategory.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] ?? '';
    final puzzlesJson = json['puzzles'] as List<dynamic>? ?? [];
    
    final puzzles = puzzlesJson
        .map((puzzleJson) => Quote.fromJson(puzzleJson, categoryName))
        .toList();
    
    return PuzzleCategory(
      name: categoryName,
      puzzles: puzzles,
    );
  }
}

class EnhancedQuotesService {
  static final EnhancedQuotesService _instance = EnhancedQuotesService._internal();
  factory EnhancedQuotesService() => _instance;
  EnhancedQuotesService._internal();

  final Random _random = Random();
  final Map<String, List<Quote>> _categorizedQuotes = {};
  final List<Quote> _allQuotes = [];
  bool _isInitialized = false;

  // JSON file paths for different categories
  final List<String> _puzzleFiles = [
    'lib/data/puzzles/famous_quotes.json',
    'lib/data/puzzles/famous_quotes_additional.json',
    'lib/data/puzzles/who_am_i.json',
    'lib/data/puzzles/inventions.json',
    'lib/data/puzzles/historical_facts.json',
    'lib/data/puzzles/science_medicine.json',
    'lib/data/puzzles/arts_entertainment.json',
    'lib/data/puzzles/sports_legends.json',
    'lib/data/puzzles/literature_poetry.json',
    // Add more files as you create them - but ensure they focus on Foundational Black Americans
    // 'lib/data/puzzles/civil_rights.json',
    // 'lib/data/puzzles/business_leaders.json',
    // 'lib/data/puzzles/education_pioneers.json',
    // 'lib/data/puzzles/military_heroes.json',
  ];

  /// Initialize the service by loading all puzzle data
  Future<void> initialize() async {
    if (_isInitialized) return;

    debugPrint('🔄 Loading puzzle data...');
    
    try {
      for (final filePath in _puzzleFiles) {
        await _loadPuzzleFile(filePath);
      }
      
      _isInitialized = true;
      debugPrint('✅ Loaded ${_allQuotes.length} puzzles from ${_puzzleFiles.length} categories');
      debugPrint('📊 Categories: ${_categorizedQuotes.keys.join(', ')}');
      
    } catch (e) {
      debugPrint('❌ Error loading puzzle data: $e');
      // Fallback to hardcoded quotes if file loading fails
      await _loadFallbackQuotes();
    }
  }

  /// Load puzzles from a specific JSON file
  Future<void> _loadPuzzleFile(String filePath) async {
    try {
      final jsonString = await rootBundle.loadString(filePath);
      final jsonData = json.decode(jsonString) as Map<String, dynamic>;
      final category = PuzzleCategory.fromJson(jsonData);
      
      _categorizedQuotes[category.name] = category.puzzles;
      _allQuotes.addAll(category.puzzles);
      
      debugPrint('📝 Loaded ${category.puzzles.length} puzzles from ${category.name}');
      
    } catch (e) {
      debugPrint('⚠️  Warning: Could not load $filePath - $e');
    }
  }

  /// Fallback to hardcoded quotes if JSON loading fails
  Future<void> _loadFallbackQuotes() async {
    // Use the existing hardcoded quotes as fallback
    final fallbackQuotes = [
      Quote(
        text: "I have a dream that one day this nation will rise up and live out the true meaning of its creed.",
        author: "Martin Luther King Jr.",
        category: "Famous Quotes",
        era: "1929-1968",
        biography: "Baptist minister and civil rights activist who led the American civil rights movement through nonviolent resistance.",
      ),
      Quote(
        text: "I am the scientist who found hundreds of uses for peanuts.",
        author: "George Washington Carver",
        category: "Who Am I",
        era: "1864-1943",
        biography: "George Washington Carver was an agricultural scientist who revolutionized Southern agriculture through his research on peanuts and other crops.",
      ),
      // Add more fallback quotes as needed
    ];

    for (final quote in fallbackQuotes) {
      _categorizedQuotes.putIfAbsent(quote.category, () => []).add(quote);
      _allQuotes.add(quote);
    }

    _isInitialized = true;
    debugPrint('📦 Loaded ${_allQuotes.length} fallback puzzles');
  }

  /// Ensure service is initialized before use
  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await initialize();
    }
  }

  // Get all quotes
  Future<List<Quote>> getAllQuotes() async {
    await _ensureInitialized();
    return List.from(_allQuotes);
  }

  // Get random quote
  Future<Quote> getRandomQuote() async {
    await _ensureInitialized();
    if (_allQuotes.isEmpty) {
      throw Exception('No quotes available');
    }
    return _allQuotes[_random.nextInt(_allQuotes.length)];
  }

  // Get quote by category
  Future<List<Quote>> getQuotesByCategory(String category) async {
    await _ensureInitialized();
    final quotes = _categorizedQuotes[category] ?? [];
    return List.from(quotes);
  }

  // Get quotes by author
  Future<List<Quote>> getQuotesByAuthor(String author) async {
    await _ensureInitialized();
    return _allQuotes.where((quote) => 
      quote.author.toLowerCase().contains(author.toLowerCase())
    ).toList();
  }

  // Get random quote by category
  Future<Quote> getRandomQuoteByCategory(String category) async {
    await _ensureInitialized();
    final categoryQuotes = _categorizedQuotes[category] ?? [];
    if (categoryQuotes.isEmpty) return await getRandomQuote();
    return categoryQuotes[_random.nextInt(categoryQuotes.length)];
  }

  // Get all categories
  Future<List<String>> getCategories() async {
    await _ensureInitialized();
    final categories = _categorizedQuotes.keys.toList();
    categories.sort();
    return categories;
  }

  // Get all authors
  Future<List<String>> getAuthors() async {
    await _ensureInitialized();
    final authors = _allQuotes.map((quote) => quote.author).toSet().toList();
    authors.sort();
    return authors;
  }

  // Get quote suitable for difficulty level
  Future<Quote> getQuoteByDifficulty(String difficulty) async {
    await _ensureInitialized();
    final filteredQuotes = _allQuotes.where((quote) => 
      quote.difficulty.toLowerCase() == difficulty.toLowerCase()
    ).toList();
    
    if (filteredQuotes.isEmpty) {
      // Fallback to length-based difficulty if no difficulty tags
      return await _getQuoteByLength(difficulty);
    }
    
    return filteredQuotes[_random.nextInt(filteredQuotes.length)];
  }

  // Get quote by text length (fallback difficulty method)
  Future<Quote> _getQuoteByLength(String difficulty) async {
    List<Quote> filteredQuotes;
    
    switch (difficulty.toLowerCase()) {
      case 'easy':
        filteredQuotes = _allQuotes.where((quote) => quote.text.length < 50).toList();
        break;
      case 'medium':
        filteredQuotes = _allQuotes.where((quote) => 
          quote.text.length >= 50 && quote.text.length <= 100
        ).toList();
        break;
      case 'hard':
        filteredQuotes = _allQuotes.where((quote) => quote.text.length > 100).toList();
        break;
      default:
        filteredQuotes = _allQuotes;
    }
    
    if (filteredQuotes.isEmpty) filteredQuotes = _allQuotes;
    return filteredQuotes[_random.nextInt(filteredQuotes.length)];
  }

  // Search quotes by text content
  Future<List<Quote>> searchQuotes(String searchTerm) async {
    await _ensureInitialized();
    return _allQuotes.where((quote) =>
      quote.text.toLowerCase().contains(searchTerm.toLowerCase()) ||
      quote.author.toLowerCase().contains(searchTerm.toLowerCase()) ||
      quote.category.toLowerCase().contains(searchTerm.toLowerCase())
    ).toList();
  }

  // Get featured quote of the day (changes daily)
  Future<Quote> getQuoteOfTheDay() async {
    await _ensureInitialized();
    if (_allQuotes.isEmpty) {
      throw Exception('No quotes available');
    }
    final daysSinceEpoch = DateTime.now().millisecondsSinceEpoch ~/ (1000 * 60 * 60 * 24);
    final index = daysSinceEpoch % _allQuotes.length;
    return _allQuotes[index];
  }

  // Get statistics about loaded puzzles
  Future<Map<String, dynamic>> getStatistics() async {
    await _ensureInitialized();
    
    final stats = <String, dynamic>{
      'totalPuzzles': _allQuotes.length,
      'totalCategories': _categorizedQuotes.length,
      'categoriesBreakdown': <String, int>{},
      'difficultyBreakdown': <String, int>{},
      'averageTextLength': 0.0,
    };

    // Category breakdown
    for (final entry in _categorizedQuotes.entries) {
      stats['categoriesBreakdown'][entry.key] = entry.value.length;
    }

    // Difficulty breakdown
    final difficultyCount = <String, int>{};
    var totalLength = 0;
    
    for (final quote in _allQuotes) {
      difficultyCount[quote.difficulty] = (difficultyCount[quote.difficulty] ?? 0) + 1;
      totalLength += quote.text.length;
    }
    
    stats['difficultyBreakdown'] = difficultyCount;
    stats['averageTextLength'] = _allQuotes.isEmpty ? 0.0 : totalLength / _allQuotes.length;

    return stats;
  }

  // Method to add new puzzles at runtime (for future expansion)
  Future<void> addCustomPuzzle(Quote quote) async {
    await _ensureInitialized();
    _categorizedQuotes.putIfAbsent(quote.category, () => []).add(quote);
    _allQuotes.add(quote);
  }

  // Get puzzles by difficulty and category
  Future<List<Quote>> getPuzzlesByDifficultyAndCategory(String difficulty, String category) async {
    await _ensureInitialized();
    final categoryQuotes = _categorizedQuotes[category] ?? [];
    return categoryQuotes.where((quote) => 
      quote.difficulty.toLowerCase() == difficulty.toLowerCase()
    ).toList();
  }
}
