import 'dart:math';
import 'package:flutter/foundation.dart';
import 'quotes_service.dart';

class PuzzleService {
  static final PuzzleService _instance = PuzzleService._internal();
  factory PuzzleService() => _instance;
  PuzzleService._internal();

  // Letter frequencies in English (for more realistic puzzles)
  static const Map<String, double> _englishFrequencies = {
    'E': 12.7, 'T': 9.1, 'A': 8.2, 'O': 7.5, 'I': 7.0, 'N': 6.7,
    'S': 6.3, 'H': 6.1, 'R': 6.0, 'D': 4.3, 'L': 4.0, 'C': 2.8,
    'U': 2.8, 'M': 2.4, 'W': 2.4, 'F': 2.2, 'G': 2.0, 'Y': 2.0,
    'P': 1.9, 'B': 1.3, 'V': 1.0, 'K': 0.8, 'J': 0.15, 'X': 0.15,
    'Q': 0.10, 'Z': 0.07
  };

  // Common English patterns for better puzzle generation
  static const List<String> _commonWords = [
    'THE', 'AND', 'FOR', 'ARE', 'BUT', 'NOT', 'YOU', 'ALL', 'CAN', 'HER',
    'WAS', 'ONE', 'OUR', 'OUT', 'DAY', 'GET', 'HAS', 'HIM', 'HIS', 'HOW',
    'ITS', 'MAY', 'NEW', 'NOW', 'OLD', 'SEE', 'TWO', 'WHO', 'BOY', 'DID'
  ];

  // Categories of puzzles
  final Map<String, List<PuzzleData>> _puzzlesByCategory = {
    'Famous Quotes': [
      PuzzleData(
        id: '1',
        category: 'Famous Quotes',
        originalText: 'Education is the passport to the future',
        author: 'Malcolm X',
        difficulty: 'Easy',
        historicalContext: 'Malcolm X (1925-1965) was a prominent civil rights leader who advocated for Black empowerment and human rights globally.',
      ),
      // Add more quotes here
    ],
    'Inventions': [
      PuzzleData(
        id: '2', 
        category: 'Inventions',
        originalText: 'The traffic signal was invented by Garrett Morgan',
        author: 'Historical Fact',
        difficulty: 'Medium',
        historicalContext: 'Garrett Morgan invented the three-position traffic signal in 1923, helping to make roads safer.',
      ),
    ],
    'Historical Facts': [
      PuzzleData(
        id: '3',
        category: 'Historical Facts', 
        originalText: 'The first successful open heart surgery was performed by Daniel Hale Williams',
        author: 'Medical History',
        difficulty: 'Hard',
        historicalContext: 'Dr. Daniel Hale Williams performed the first successful open-heart surgery in 1893.',
      ),
    ],
    'Who Am I': [
      PuzzleData(
        id: '4',
        category: 'Who Am I',
        originalText: 'I invented the gas mask and traffic signal',
        author: 'Garrett Morgan',
        difficulty: 'Medium', 
        historicalContext: 'Garrett Morgan was an African American inventor and businessman.',
      ),
    ],
  };

  // Get puzzles by category
  List<PuzzleData> getPuzzlesByCategory(String category) {
    return _puzzlesByCategory[category] ?? [];
  }

  // Get random puzzle
  PuzzleData getRandomPuzzle() {
    final allPuzzles = _puzzlesByCategory.values.expand((list) => list).toList();
    final random = Random();
    return allPuzzles[random.nextInt(allPuzzles.length)];
  }

  // Get daily challenge puzzle
  PuzzleData getDailyChallenge() {
    // Use date as seed for consistent daily puzzle
    final today = DateTime.now();
    final seed = today.year * 1000 + today.month * 100 + today.day;
    final random = Random(seed);
    
    final allPuzzles = _puzzlesByCategory.values.expand((list) => list).toList();
    return allPuzzles[random.nextInt(allPuzzles.length)];
  }

  // Create a complete cryptogram puzzle from PuzzleData
  CryptogramPuzzle createCryptogramFromPuzzle(PuzzleData puzzleData) {
    // Debug output for puzzle generation - only in debug mode
    if (kDebugMode) {
      debugPrint('🎯 PUZZLE GENERATION STARTED');
      debugPrint('🎯 Author: ${puzzleData.author}');
      debugPrint('🎯 Category: ${puzzleData.category}');
      debugPrint('🎯 Original text: "${puzzleData.originalText}"');
      debugPrint('🎯 Text contains apostrophe: ${puzzleData.originalText.contains("'")}');
      
      // Debug output for Madam CJ Walker quotes  
      if (puzzleData.originalText.contains('America') || puzzleData.author == 'Historical Record') {
        debugPrint('🏛️ MADAM CJ WALKER QUOTE DETECTED!');
        debugPrint('🏛️ Author: ${puzzleData.author}');
        debugPrint('🏛️ Original text: "${puzzleData.originalText}"');
        debugPrint('🏛️ Text contains America apostrophe: ${puzzleData.originalText.contains("America'")}');
      }
      
      // Special debugging for Mae Jemison quote
      if (puzzleData.originalText.contains('limited imaginations') || puzzleData.author == 'Mae Jemison') {
        debugPrint('🚨 MAE JEMISON QUOTE DETECTED!');
        debugPrint('🚨 Author: ${puzzleData.author}');
        debugPrint('🚨 Original text: "${puzzleData.originalText}"');
        debugPrint('🚨 Text length: ${puzzleData.originalText.length}');
        debugPrint('🚨 Contains apostrophe: ${puzzleData.originalText.contains("'")}');
      }
    }
    
    // Validate apostrophe integrity
    _validateApostropheIntegrity(puzzleData.originalText);
    
    final basePuzzle = generateCryptogram(puzzleData.originalText, difficulty: puzzleData.difficulty);
    
    // Create new puzzle with metadata from puzzle data
    final puzzle = CryptogramPuzzle(
      originalText: basePuzzle.originalText,
      encryptedText: basePuzzle.encryptedText,
      cipher: basePuzzle.cipher,
      difficulty: basePuzzle.difficulty,
      revealedLetters: basePuzzle.revealedLetters,
      hints: basePuzzle.hints,
      userSolution: basePuzzle.userSolution,
      category: puzzleData.category,
      author: puzzleData.author,
      historicalContext: puzzleData.historicalContext,
    );
    
    if (kDebugMode) {
      debugPrint('🎯 Generated puzzle - Encrypted: "${puzzle.encryptedText}"');
      debugPrint('🎯 Generated puzzle - Category: "${puzzle.category}"');
      
      // Critical debug: Check if encryptedText has apostrophes at this point
      if (puzzle.encryptedText.contains('people') || puzzle.encryptedText.contains('America')) {
        debugPrint('🚨 PUZZLE CREATION DEBUG:');
        debugPrint('🚨 Original text: "${puzzle.originalText}"');
        debugPrint('🚨 Encrypted text: "${puzzle.encryptedText}"');
        debugPrint('🚨 Encrypted contains "people s": ${puzzle.encryptedText.contains("people s")}');
        debugPrint('🚨 Encrypted contains "people\'s": ${puzzle.encryptedText.contains("people's")}');
        debugPrint('🚨 basePuzzle.encryptedText: "${basePuzzle.encryptedText}"');
        debugPrint('🚨 basePuzzle contains "people s": ${basePuzzle.encryptedText.contains("people s")}');
        debugPrint('🚨 basePuzzle contains "people\'s": ${basePuzzle.encryptedText.contains("people's")}');
      }
      
      // 🔧 CHARACTER-BY-CHARACTER ANALYSIS of final puzzle
      debugPrint('🔧 FINAL PUZZLE ANALYSIS - Checking for apostrophes:');
      for (int i = 0; i < puzzle.encryptedText.length; i++) {
        final char = puzzle.encryptedText[i];
        if (char == "'" || char == "'" || char == "`" || char == "'") {
          debugPrint('🔧 APOSTROPHE FOUND in final puzzle at position $i: "$char" (Unicode: ${char.codeUnitAt(0)})');
        }
      }
    }
    
    return puzzle;
  }

  // Validate apostrophe integrity in text
  void _validateApostropheIntegrity(String text) {
    if (kDebugMode) {
      final apostropheCount = text.split("'").length - 1;
      final curlyApostropheCount = text.split("'").length - 1;
      final htmlEntityCount = text.split("&#39;").length - 1;
      
      debugPrint('🔍 APOSTROPHE VALIDATION:');
      debugPrint('🔍   Text: "$text"');
      debugPrint('🔍   Straight apostrophes: $apostropheCount');
      debugPrint('🔍   Curly apostrophes: $curlyApostropheCount');
      debugPrint('🔍   HTML entities: $htmlEntityCount');
      
      if (curlyApostropheCount > 0 || htmlEntityCount > 0) {
        debugPrint('⚠️  Warning: Found non-standard apostrophe encoding that will be normalized');
      }
    }
  }

  // Generate multiple variations of the same puzzle
  List<CryptogramPuzzle> generateVariations(String text, int count) {
    final variations = <CryptogramPuzzle>[];
    for (int i = 0; i < count; i++) {
      variations.add(generateCryptogram(text, difficulty: 'Medium'));
    }
    return variations;
  }

  // Generate puzzle from QuotesService with length validation
  CryptogramPuzzle generateQuotePuzzle({String? category, String? difficulty}) {
    if (kDebugMode) {
      debugPrint('🔥 generateQuotePuzzle() called with category: $category, difficulty: $difficulty');
    }
    
    final quotesService = QuotesService();
    Quote quote;
    
    // Try up to 10 times to find a quote that fits our constraints
    int attempts = 0;
    do {
      if (category != null && category.isNotEmpty) {
        quote = quotesService.getRandomQuoteByCategory(category);
      } else if (difficulty != null) {
        quote = quotesService.getQuoteByDifficulty(difficulty);
      } else {
        quote = quotesService.getRandomQuote();
      }
      attempts++;
      
      // Debug every quote we try - only in debug mode
      if (kDebugMode) {
        debugPrint('🔥 Attempt $attempts: Got quote from ${quote.author}: "${quote.text}"');
        if (quote.text.contains('people') || quote.author == 'Mae Jemison') {
          debugPrint('🚨🚨 MAE JEMISON QUOTE FOUND! 🚨🚨');
          debugPrint('🚨 Author: ${quote.author}');
          debugPrint('🚨 Text: "${quote.text}"');
          debugPrint('🚨 Contains apostrophe: ${quote.text.contains("'")}');
        }
      }
      
    } while (!_isValidQuoteLength(quote.text) && attempts < 10);
    
    // If we couldn't find a suitable quote, use a fallback
    if (!_isValidQuoteLength(quote.text)) {
      quote = _getFallbackQuote(difficulty ?? 'Medium');
    }
    
    final puzzle = generateCryptogram(
      quote.text,
      difficulty: difficulty ?? 'Medium',
    );
    
    // Add quote metadata to the puzzle
    return CryptogramPuzzle(
      originalText: puzzle.originalText,
      encryptedText: puzzle.encryptedText,
      cipher: puzzle.cipher,
      difficulty: puzzle.difficulty,
      revealedLetters: puzzle.revealedLetters,
      hints: puzzle.hints,
      userSolution: puzzle.userSolution,
      author: quote.author,
      category: quote.category,
      historicalContext: quote.biography,
      era: quote.era,
    );
  }

  // Generate daily puzzle from quotes with length validation
  CryptogramPuzzle generateDailyQuotePuzzle() {
    final quotesService = QuotesService();
    Quote quote = quotesService.getQuoteOfTheDay();
    
    // If daily quote is too long, use a fallback
    if (!_isValidQuoteLength(quote.text)) {
      quote = _getFallbackQuote('Medium');
    }
    
    final puzzle = generateCryptogram(
      quote.text,
      difficulty: 'Medium',
    );
    
    return CryptogramPuzzle(
      originalText: puzzle.originalText,
      encryptedText: puzzle.encryptedText,
      cipher: puzzle.cipher,
      difficulty: puzzle.difficulty,
      revealedLetters: puzzle.revealedLetters,
      hints: puzzle.hints,
      userSolution: puzzle.userSolution,
      author: quote.author,
      category: quote.category,
      historicalContext: quote.biography,
      era: quote.era,
    );
  }

  // Get all available quote categories
  List<String> getQuoteCategories() {
    final quotesService = QuotesService();
    return quotesService.getCategories();
  }

  // Get all quote authors
  List<String> getQuoteAuthors() {
    final quotesService = QuotesService();
    return quotesService.getAuthors();
  }
  bool isValidPuzzleText(String text) {
    // Remove non-alphabetic characters for analysis
    final letters = text.replaceAll(RegExp(r'[^A-Za-z]'), '');
    
    // Must have at least 10 letters
    if (letters.length < 10) return false;
    
    // Must have at least 3 different letters
    final uniqueLetters = letters.toUpperCase().split('').toSet();
    if (uniqueLetters.length < 3) return false;
    
    return true;
  }

  // Validate quote length for mobile display
  bool _isValidQuoteLength(String text) {
    final words = text.split(' ');
    final totalChars = text.length;
    final letterCount = text.replaceAll(RegExp(r'[^A-Za-z]'), '').length;
    
    // Limits based on mobile screen constraints
    // - Max 15 words to prevent horizontal overflow
    // - Max 120 total characters to prevent dialog overflow
    // - Max 80 letters to keep puzzle manageable
    // - Min 3 words for meaningful puzzle
    
    if (words.length > 15) {
      if (kDebugMode) {
        debugPrint('🚫 Quote too long: ${words.length} words (max 15)');
      }
      return false;
    }
    
    if (totalChars > 120) {
      if (kDebugMode) {
        debugPrint('🚫 Quote too long: $totalChars chars (max 120)');
      }
      return false;
    }
    
    if (letterCount > 80) {
      if (kDebugMode) {
        debugPrint('🚫 Quote too many letters: $letterCount letters (max 80)');
      }
      return false;
    }
    
    if (words.length < 3) {
      debugPrint('🚫 Quote too short: ${words.length} words (min 3)');
      return false;
    }
    
    debugPrint('✅ Quote length valid: ${words.length} words, $totalChars chars, $letterCount letters');
    return true;
  }

  // Get fallback quote when no suitable quote is found
  Quote _getFallbackQuote(String difficulty) {
    // Short, safe quotes that will always fit on mobile screens
    final fallbackQuotes = [
      Quote(
        text: "Education is the passport to the future.",
        author: "Malcolm X",
        category: "Famous Quotes",
        era: "1925-1965",
        biography: "Muslim minister and human rights activist.",
      ),
      Quote(
        text: "If you want to lift yourself up, lift up someone else.",
        author: "Booker T. Washington",
        category: "Famous Quotes",
        era: "1856-1915",
        biography: "Educator and author who founded Tuskegee Institute.",
      ),
      Quote(
        text: "Hold fast to dreams for if dreams die life is broken.",
        author: "Langston Hughes",
        category: "Famous Quotes",
        era: "1902-1967",
        biography: "Poet and leading figure in the Harlem Renaissance.",
      ),
    ];
    
    final random = Random();
    final quote = fallbackQuotes[random.nextInt(fallbackQuotes.length)];
    debugPrint('📝 Using fallback quote: "${quote.text}"');
    return quote;
  }

  // Get puzzle statistics
  PuzzleStats getPuzzleStats(CryptogramPuzzle puzzle) {
    final normalizedText = puzzle.originalText.toUpperCase();
    final originalLetters = normalizedText.replaceAll(RegExp(r'[^A-Z]'), '');
    final uniqueLetters = originalLetters.split('').toSet();
    final wordCount = puzzle.originalText.split(' ').length;
    
    // Debug: Check what's in the original text
    debugPrint('📊 Stats Debug - Original text: "${puzzle.originalText}"');
    debugPrint('📊 Stats Debug - Normalized text: "$normalizedText"');
    debugPrint('📊 Stats Debug - Letters only: "$originalLetters"');
    debugPrint('📊 Stats Debug - Total letters: ${originalLetters.length}');
    debugPrint('📊 Stats Debug - Word count: $wordCount');
    
    return PuzzleStats(
      totalLetters: originalLetters.length,
      uniqueLetters: uniqueLetters.length,
      wordCount: wordCount,
      difficulty: puzzle.difficulty,
      estimatedTime: _estimateSolutionTime(puzzle),
    );
  }

  // Estimate solution time based on puzzle complexity
  int _estimateSolutionTime(CryptogramPuzzle puzzle) {
    final normalizedText = puzzle.originalText.toUpperCase();
    final letterCount = normalizedText.replaceAll(RegExp(r'[^A-Z]'), '').length;
    final uniqueLetters = normalizedText.split('').toSet().length;
    
    int baseTime = letterCount * 30; // 30 seconds per letter
    
    switch (puzzle.difficulty.toLowerCase()) {
      case 'easy':
        baseTime = (baseTime * 0.5).round();
        break;
      case 'hard':
        baseTime = (baseTime * 1.5).round();
        break;
    }
    
    return baseTime + (uniqueLetters * 15); // Additional time for unique letters
  }

  // Generate cryptogram from text with multiple algorithms
  CryptogramPuzzle generateCryptogram(String text, {String difficulty = 'Medium'}) {
    // Debug output for Mae Jemison quote tracking - only in debug mode
    if (kDebugMode && (text.contains('people') || text.contains('limited imaginations'))) {
      debugPrint('🎯 generateCryptogram() - MAE JEMISON QUOTE PROCESSING!');
      debugPrint('🎯 Input text: "$text"');
      debugPrint('🎯 Text contains apostrophe: ${text.contains("'")}');
      debugPrint('🎯 Difficulty: $difficulty');
    }
    
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return _generateEasyCryptogram(text);
      case 'medium':
        return _generateMediumCryptogram(text);
      case 'hard':
        return _generateHardCryptogram(text);
      default:
        return _generateMediumCryptogram(text);
    }
  }

  // Easy: Some letters revealed, simple substitution
  CryptogramPuzzle _generateEasyCryptogram(String text) {
    final cipher = _generateSimpleSubstitution();
    final revealedLetters = _selectLettersToReveal(text, 3); // Reveal 3 common letters
    
    // Automatically reveal apostrophes and other punctuation
    if (text.contains("'")) {
      revealedLetters.add("'");
    }
    // Also reveal other common punctuation automatically
    if (text.contains(",")) {
      revealedLetters.add(",");
    }
    if (text.contains(".")) {
      revealedLetters.add(".");
    }
    if (text.contains("!")) {
      revealedLetters.add("!");
    }
    if (text.contains("?")) {
      revealedLetters.add("?");
    }
    
    final encryptedText = _applyCipher(text, cipher);
    
    // Pre-populate user solution with revealed letters at their correct positions
    final userSolution = <String, String>{};
    
    // For each character in the encrypted text
    for (String encryptedChar in encryptedText.split('')) {
      if (RegExp(r'[A-Z]').hasMatch(encryptedChar)) {
        // Find what original letter this encrypted char represents
        String? originalChar;
        for (String original in cipher.keys) {
          if (cipher[original] == encryptedChar) {
            originalChar = original;
            break;
          }
        }
        
        // If the original letter is one that should be revealed, pre-fill it
        if (originalChar != null && revealedLetters.contains(originalChar)) {
          userSolution[encryptedChar] = originalChar;
        }
      }
    }
    
    return CryptogramPuzzle(
      originalText: text, // Keep original text with punctuation
      encryptedText: encryptedText,
      cipher: cipher,
      difficulty: 'Easy',
      revealedLetters: revealedLetters,
      hints: _generateHints(text, revealedLetters),
      userSolution: userSolution,
    );
  }

  // Medium: Standard substitution cipher
  CryptogramPuzzle _generateMediumCryptogram(String text) {
    final cipher = _generateFrequencyAwareSubstitution(text);
    final encryptedText = _applyCipher(text, cipher);
    
    // Debug output for Mae Jemison quote final result - only in debug mode
    if (kDebugMode && (text.contains('people') || text.contains('limited imaginations'))) {
      debugPrint('🎯 MEDIUM CRYPTOGRAM FINAL RESULT:');
      debugPrint('🎯 Original: "$text"');
      debugPrint('🎯 Encrypted: "$encryptedText"');
      debugPrint('🎯 Encrypted contains "PEOPLE S": ${encryptedText.contains("PEOPLE S")}');
      debugPrint('🎯 Encrypted contains "PEOPLE\'S": ${encryptedText.contains("PEOPLE'S")}');
    }
    
    // Automatically reveal apostrophes and other punctuation
    final revealedLetters = <String>[];
    if (text.contains("'")) {
      revealedLetters.add("'");
    }
    // Also reveal other common punctuation automatically
    if (text.contains(",")) {
      revealedLetters.add(",");
    }
    if (text.contains(".")) {
      revealedLetters.add(".");
    }
    if (text.contains("!")) {
      revealedLetters.add("!");
    }
    if (text.contains("?")) {
      revealedLetters.add("?");
    }
    
    final puzzle = CryptogramPuzzle(
      originalText: text, // Keep original text with punctuation
      encryptedText: encryptedText,
      cipher: cipher,
      difficulty: 'Medium',
      revealedLetters: revealedLetters,
      hints: _generateHints(text, revealedLetters),
    );
    
    // Final puzzle debug output - only in debug mode
    if (kDebugMode && (text.contains('people') || text.contains('limited imaginations'))) {
      debugPrint('🎯 FINAL PUZZLE OBJECT:');
      debugPrint('🎯 puzzle.originalText: "${puzzle.originalText}"');
      debugPrint('🎯 puzzle.encryptedText: "${puzzle.encryptedText}"');
    }
    
    return puzzle;
  }

  // Hard: Complex substitution with word boundary obfuscation
  CryptogramPuzzle _generateHardCryptogram(String text) {
    final cipher = _generateComplexSubstitution();
    
    // Automatically reveal apostrophes and other punctuation
    final revealedLetters = <String>[];
    if (text.contains("'")) {
      revealedLetters.add("'");
    }
    // Also reveal other common punctuation automatically
    if (text.contains(",")) {
      revealedLetters.add(",");
    }
    if (text.contains(".")) {
      revealedLetters.add(".");
    }
    if (text.contains("!")) {
      revealedLetters.add("!");
    }
    if (text.contains("?")) {
      revealedLetters.add("?");
    }
    
    return CryptogramPuzzle(
      originalText: text, // Keep original text with punctuation
      encryptedText: _applyCipher(text, cipher),
      cipher: cipher,
      difficulty: 'Hard',
      revealedLetters: revealedLetters,
      hints: [], // No hints for hard mode
    );
  }

  // Generate simple substitution cipher
  Map<String, String> _generateSimpleSubstitution() {
    final alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');
    List<String> shuffled;
    bool hasSelfMapping;
    final rand = Random();
    do {
      shuffled = List<String>.from(alphabet)..shuffle(rand);
      hasSelfMapping = false;
      for (int i = 0; i < alphabet.length; i++) {
        if (alphabet[i] == shuffled[i]) {
          hasSelfMapping = true;
          break;
        }
      }
    } while (hasSelfMapping);

    final cipher = <String, String>{};
    for (int i = 0; i < alphabet.length; i++) {
      cipher[alphabet[i]] = shuffled[i];
    }
    return cipher;
  }

  // Generate frequency-aware substitution (more realistic)
  Map<String, String> _generateFrequencyAwareSubstitution(String text) {
    // Sort letters by frequency in English (most common first)
    final englishLetters = _englishFrequencies.keys.toList()
      ..sort((a, b) => _englishFrequencies[b]!.compareTo(_englishFrequencies[a]!));
    
    // Create cipher by mapping letters to avoid obvious frequency patterns
    final cipher = <String, String>{};
    final usedLetters = <String>{};
    final random = Random();
    
    for (String letter in 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('')) {
      if (!cipher.containsKey(letter)) {
        // Find an unused letter, preferring different frequency ranges
        String substitution;
        do {
          substitution = englishLetters[random.nextInt(englishLetters.length)];
        } while (usedLetters.contains(substitution));
        
        cipher[letter] = substitution;
        usedLetters.add(substitution);
      }
    }
    
    return cipher;
  }

  // Generate complex substitution for hard puzzles
  Map<String, String> _generateComplexSubstitution() {
    final cipher = _generateSimpleSubstitution();
    
    // Add additional complexity by avoiding obvious patterns
    final vowels = ['A', 'E', 'I', 'O', 'U'];
    final consonants = 'BCDFGHJKLMNPQRSTVWXYZ'.split('');
    
    // Ensure vowels don't map to vowels (makes it harder)
    for (String vowel in vowels) {
      if (vowels.contains(cipher[vowel])) {
        // Swap with a consonant
        final consonant = consonants[Random().nextInt(consonants.length)];
        final temp = cipher[vowel]!;
        cipher[vowel] = cipher[consonant]!;
        cipher[consonant] = temp;
      }
    }
    
    return cipher;
  }

  // Analyze letter frequency in text
  Map<String, int> _analyzeLetterFrequency(String text) {
    final frequency = <String, int>{};
    for (String char in text.toUpperCase().split('')) {
      if (RegExp(r'[A-Z]').hasMatch(char)) {
        frequency[char] = (frequency[char] ?? 0) + 1;
      }
    }
    return frequency;
  }

  // Select letters to reveal for easy mode
  List<String> _selectLettersToReveal(String text, int count) {
    final frequency = _analyzeLetterFrequency(text);
    final sortedLetters = frequency.keys.toList()
      ..sort((a, b) => frequency[b]!.compareTo(frequency[a]!));
    
    // Return most frequent letters, but also include some vowels
    final revealed = <String>[];
    final vowels = ['A', 'E', 'I', 'O', 'U'];
    
    // Add most common vowel first
    for (String vowel in vowels) {
      if (frequency.containsKey(vowel) && revealed.length < count) {
        revealed.add(vowel);
        break;
      }
    }
    
    // Add other frequent letters
    for (String letter in sortedLetters) {
      if (!revealed.contains(letter) && revealed.length < count) {
        revealed.add(letter);
      }
    }
    
    return revealed;
  }

  // Generate hints for the puzzle
  List<String> _generateHints(String text, List<String> revealedLetters) {
    final hints = <String>[];
    
    // Hint about word lengths
    final words = text.split(' ');
    final wordLengths = words.map((w) => w.length).toList();
    hints.add('Word lengths: ${wordLengths.join(', ')}');
    
    // Hint about common words
    for (String commonWord in _commonWords) {
      if (text.toUpperCase().contains(commonWord)) {
        hints.add('Contains the word "${commonWord.toLowerCase()}"');
        break;
      }
    }
    
    // Hint about revealed letters
    if (revealedLetters.isNotEmpty) {
      hints.add('Revealed letters: ${revealedLetters.join(', ')}');
    }
    
    return hints;
  }

  // Apply cipher to text (enhanced version with robust apostrophe handling)
  String _applyCipher(String text, Map<String, String> cipher) {
    // Create number-to-letter mapping for digits 0-9
    final numberToLetter = {
      '0': 'A', '1': 'B', '2': 'C', '3': 'D', '4': 'E',
      '5': 'F', '6': 'G', '7': 'H', '8': 'I', '9': 'J'
    };
    
    // Normalize text and handle potential encoding issues
    String normalizedText = text;
    
    // Fix common apostrophe encoding issues
    normalizedText = normalizedText
        .replaceAll(''', "'")      // Replace curly apostrophe with straight
        .replaceAll(''', "'")      // Replace left curly apostrophe
        .replaceAll('&#39;', "'")  // Replace HTML entity
        .replaceAll('&apos;', "'") // Replace XML entity
        .replaceAll('&rsquo;', "'"); // Replace right single quotation mark entity
    
    if (kDebugMode) {
      debugPrint('🔧 APOSTROPHE FIX - Original: "$text"');
      debugPrint('🔧 APOSTROPHE FIX - Normalized: "$normalizedText"');
    }
    
    final result = normalizedText.toUpperCase().split('').map((char) {
      if (RegExp(r'[A-Z]').hasMatch(char)) {
        return cipher[char] ?? char;
      } else if (RegExp(r'[0-9]').hasMatch(char)) {
        // Convert numbers to letters first, then apply cipher
        final letterEquivalent = numberToLetter[char]!;
        return cipher[letterEquivalent] ?? letterEquivalent;
      }
      // Preserve ALL punctuation including apostrophes, spaces, etc.
      return char;
    }).join('');
    
    // Debug final result to see if apostrophes are preserved - only in debug mode
    if (kDebugMode && (result.contains('PEOPLE') || result.contains('AMERICA'))) {
      debugPrint('🔧 FINAL ENCRYPTED TEXT: "$result"');
      debugPrint('🔧 Final contains "PEOPLE S": ${result.contains("PEOPLE S")}');
      debugPrint('🔧 Final contains "PEOPLE\'S": ${result.contains("PEOPLE'S")}');
    }
    
    return result;
  }
}

class PuzzleData {
  final String id;
  final String category;
  final String originalText;
  final String author;
  final String difficulty;
  final String historicalContext;

  PuzzleData({
    required this.id,
    required this.category,
    required this.originalText,
    required this.author,
    required this.difficulty,
    required this.historicalContext,
  });
}

class CryptogramPuzzle {
  final String originalText;
  final String encryptedText;
  final Map<String, String> cipher;
  final String difficulty;
  final List<String> revealedLetters;
  final List<String> hints;
  final Map<String, String> userSolution;
  final String? author;
  final String? category;
  final String? historicalContext;
  final String? era;

  CryptogramPuzzle({
    required this.originalText,
    required this.encryptedText,
    required this.cipher,
    required this.difficulty,
    required this.revealedLetters,
    required this.hints,
    Map<String, String>? userSolution,
    this.author,
    this.category,
    this.historicalContext,
    this.era,
  }) : userSolution = userSolution ?? {};

  // Check if the puzzle is solved
  bool get isSolved {
    // Check if all letters in the encrypted text have been solved
    for (String char in encryptedText.split('')) {
      if (RegExp(r'[A-Z]').hasMatch(char)) {
        if (!userSolution.containsKey(char) && !revealedLetters.contains(char)) {
          return false;
        }
      }
    }
    return true;
  }

  // Get the current solution text based on user input
  String get currentSolutionText {
    return encryptedText.split('').map((char) {
      if (RegExp(r'[A-Z]').hasMatch(char)) {
        // Check if it's a revealed letter first
        if (revealedLetters.contains(_getOriginalLetter(char))) {
          return _getOriginalLetter(char);
        }
        // Otherwise use user solution or show as underscore
        return userSolution[char] ?? '_';
      }
      return char; // Keep punctuation, spaces, etc.
    }).join('');
  }

  // Get the original letter for a cipher letter
  String _getOriginalLetter(String cipherLetter) {
    for (String original in cipher.keys) {
      if (cipher[original] == cipherLetter) {
        return original;
      }
    }
    return cipherLetter;
  }

  // Check if user's current solution is correct
  bool isCorrectSolution() {
    final userText = currentSolutionText.replaceAll('_', '').toUpperCase();
    
    // First, get clean user input (remove all non-letters)
    final cleanUserText = userText.replaceAll(RegExp(r'[^A-Z]'), '');
    
    // Clean the original text (convert to uppercase first, then remove non-letters)
    final cleanOriginalText = originalText.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');
    
    debugPrint('🔍 Solution Validation:');
    debugPrint('   Original text: "$originalText"');
    debugPrint('   Clean original: "$cleanOriginalText" (length: ${cleanOriginalText.length})');
    debugPrint('   Current solution: "$currentSolutionText"');
    debugPrint('   User text (clean): "$cleanUserText" (length: ${cleanUserText.length})');
    debugPrint('   Are equal? ${cleanUserText == cleanOriginalText}');
    
    // Compare the cleaned versions
    return cleanUserText == cleanOriginalText;
  }

  // Get accuracy percentage
  double getAccuracy() {
    final originalLetters = originalText.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');
    final currentLetters = currentSolutionText.replaceAll(RegExp(r'[^A-Z_]'), '');
    
    if (originalLetters.isEmpty) return 0.0;
    
    int correct = 0;
    int total = 0;
    
    for (int i = 0; i < originalLetters.length && i < currentLetters.length; i++) {
      if (currentLetters[i] != '_') {
        total++;
        if (originalLetters[i] == currentLetters[i]) {
          correct++;
        }
      }
    }
    
    return total > 0 ? (correct / total) * 100 : 0.0;
  }

  // Copy with new user solution
  CryptogramPuzzle copyWith({Map<String, String>? userSolution}) {
    return CryptogramPuzzle(
      originalText: originalText,
      encryptedText: encryptedText,
      cipher: cipher,
      difficulty: difficulty,
      revealedLetters: revealedLetters,
      hints: hints,
      userSolution: userSolution ?? this.userSolution,
    );
  }
}

class PuzzleStats {
  final int totalLetters;
  final int uniqueLetters;
  final int wordCount;
  final String difficulty;
  final int estimatedTime; // in seconds

  PuzzleStats({
    required this.totalLetters,
    required this.uniqueLetters,
    required this.wordCount,
    required this.difficulty,
    required this.estimatedTime,
  });

  // Get estimated time as a formatted string
  String get formattedTime {
    final minutes = estimatedTime ~/ 60;
    final seconds = estimatedTime % 60;
    if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    }
    return '${seconds}s';
  }

  // Get difficulty color for UI
  String get difficultyColor {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return '#4CAF50'; // Green
      case 'medium':
        return '#FF9800'; // Orange
      case 'hard':
        return '#F44336'; // Red
      default:
        return '#2196F3'; // Blue
    }
  }
}