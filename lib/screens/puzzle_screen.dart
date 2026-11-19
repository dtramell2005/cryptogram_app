import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import 'package:cryptogram_app/services/puzzle_service.dart';
import 'package:cryptogram_app/services/challenge_service.dart';
import 'package:cryptogram_app/core/provider/user_provider.dart';
import 'package:cryptogram_app/screens/hint_coin_store_screen.dart';
import 'package:cryptogram_app/screens/achievements_page.dart';
import 'package:cryptogram_app/utils/responsive_utils.dart';


class PuzzleScreen extends StatefulWidget {
  final PuzzleData? puzzleData;
  final String? difficulty;
  final String? category;
  final bool isChallenge;

  const PuzzleScreen({
    super.key, 
    this.puzzleData, 
    this.difficulty = 'Medium',
    this.category,
    this.isChallenge = false,
  });

  @override
  State<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends State<PuzzleScreen> with TickerProviderStateMixin {
  late final PuzzleService _puzzleService;
  late CryptogramPuzzle _currentPuzzle;
  bool _isPuzzleSolved = false;
  bool _hasShownReveal = false; // Track if we've shown the Who Am I reveal dialog
  late ConfettiController _confettiController;

  late AnimationController _hintController;
  late AnimationController _successController;
  final Map<String, TextEditingController> _letterControllers = {};
  final Map<String, FocusNode> _focusNodes = {};

  @override
  void initState() {
    super.initState();
    debugPrint('🏁 PuzzleScreen initState() called! Category: ${widget.category}, Difficulty: ${widget.difficulty}');
    debugPrint('🏁 PuzzleData: ${widget.puzzleData}');
    debugPrint('🏁 isChallenge: ${widget.isChallenge}');
    debugPrint('🏁 Widget type: ${widget.runtimeType}');
    _puzzleService = PuzzleService();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _hintController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _successController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _initializePuzzle();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _hintController.dispose();
    _successController.dispose();
    for (final controller in _letterControllers.values) {
      controller.dispose();
    }
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _initializePuzzle() {
    debugPrint('� _initializePuzzle() called!');
    
    if (widget.puzzleData != null) {
      _currentPuzzle = _puzzleService.createCryptogramFromPuzzle(widget.puzzleData!);
    } else {
      // Generate puzzle from famous Black American quotes
      if (widget.category == null) {
        // Use daily quote if no category specified
        _currentPuzzle = _puzzleService.generateDailyQuotePuzzle();
      } else {
        _currentPuzzle = _puzzleService.generateQuotePuzzle(
          category: widget.category,
          difficulty: widget.difficulty ?? 'Medium',
        );
        debugPrint('� Generated puzzle: ${_currentPuzzle.originalText}');
        debugPrint('� Category: ${_currentPuzzle.category}, Author: ${_currentPuzzle.author}');
      }
    }
    
    // Debug: Always print puzzle info to check for truncation
    debugPrint('🔍 PUZZLE DEBUG:');
    debugPrint('🔍 Original text: "${_currentPuzzle.originalText}"');
    debugPrint('🔍 Original length: ${_currentPuzzle.originalText.length}');
    debugPrint('🔍 Encrypted text: "${_currentPuzzle.encryptedText}"');
    debugPrint('🔍 Encrypted length: ${_currentPuzzle.encryptedText.length}');
    debugPrint('🔍 Category: ${_currentPuzzle.category}');
    debugPrint('🔍 Difficulty: ${_currentPuzzle.difficulty}');
    debugPrint('🔍 Author: ${_currentPuzzle.author}');
    
    // Special debug for apostrophe and missing letters in Madam CJ Walker puzzle
    if (_currentPuzzle.originalText.contains('Madam CJ Walker')) {
      debugPrint('🔍 ===== MADAM CJ WALKER PUZZLE DEBUG =====');
      debugPrint('🔍 Original text: "${_currentPuzzle.originalText}"');
      debugPrint('🔍 Encrypted text: "${_currentPuzzle.encryptedText}"');
      
      // Check for "America's" vs "America s"
      debugPrint('🔍 Looking for "America\'s" in original: ${_currentPuzzle.originalText.contains("America's")}');
      debugPrint('🔍 Looking for "America s" in original: ${_currentPuzzle.originalText.contains("America s")}');
      debugPrint('🔍 Looking for "America\'s" in encrypted: ${_currentPuzzle.encryptedText.contains("America's")}');
      debugPrint('🔍 Looking for "America s" in encrypted: ${_currentPuzzle.encryptedText.contains("America s")}');
      
      // Check for "millionaire" vs "millionair"
      debugPrint('🔍 Looking for "millionaire" in original: ${_currentPuzzle.originalText.contains("millionaire")}');
      debugPrint('🔍 Looking for "millionair" in original: ${_currentPuzzle.originalText.contains("millionair")}');
      debugPrint('🔍 Looking for "millionaire" in encrypted: ${_currentPuzzle.encryptedText.contains("millionaire")}');
      debugPrint('🔍 Looking for "millionair" in encrypted: ${_currentPuzzle.encryptedText.contains("millionair")}');
      
      // Check specific position where apostrophe should be
      final americaIndex = _currentPuzzle.originalText.indexOf('America');
      if (americaIndex >= 0 && americaIndex + 7 < _currentPuzzle.originalText.length) {
        final charAfterAmerica = _currentPuzzle.originalText[americaIndex + 7];
        debugPrint('🔍 Character after "America": "$charAfterAmerica" (code: ${charAfterAmerica.codeUnitAt(0)})');
      }
      
      // Check the end of "millionaire"
      final millIndex = _currentPuzzle.originalText.indexOf('millionair');
      if (millIndex >= 0) {
        final endPart = _currentPuzzle.originalText.substring(millIndex, millIndex + 11);
        debugPrint('🔍 "millionair" portion: "$endPart" (length: ${endPart.length})');
        if (endPart.length >= 11) {
          debugPrint('🔍 Last char of millionaire: "${endPart[10]}" (code: ${endPart[10].codeUnitAt(0)})');
        }
      }
      
      debugPrint('🔍 =========================================');
    }
    
    // Special debug for Katherine Johnson puzzle word truncation
    if (_currentPuzzle.originalText.contains('Katherine Johnson')) {
      debugPrint('🔍 ===== KATHERINE JOHNSON PUZZLE DEBUG =====');
      debugPrint('🔍 Original text: "${_currentPuzzle.originalText}"');
      debugPrint('🔍 Encrypted text: "${_currentPuzzle.encryptedText}"');
      
      // Check for "calculated" vs "calculate"
      debugPrint('🔍 Looking for "calculated" in original: ${_currentPuzzle.originalText.contains("calculated")}');
      debugPrint('🔍 Looking for "calculate" in original: ${_currentPuzzle.originalText.contains("calculate")}');
      debugPrint('🔍 Looking for "calculated" in encrypted: ${_currentPuzzle.encryptedText.contains("calculated")}');
      debugPrint('🔍 Looking for "calculate" in encrypted: ${_currentPuzzle.encryptedText.contains("calculate")}');
      
      // Check for "trajectories" vs "trajector"
      debugPrint('🔍 Looking for "trajectories" in original: ${_currentPuzzle.originalText.contains("trajectories")}');
      debugPrint('🔍 Looking for "trajector" in original: ${_currentPuzzle.originalText.contains("trajector")}');
      debugPrint('🔍 Looking for "trajectories" in encrypted: ${_currentPuzzle.encryptedText.contains("trajectories")}');
      debugPrint('🔍 Looking for "trajector" in encrypted: ${_currentPuzzle.encryptedText.contains("trajector")}');
      
      // Check the end of "calculated"
      final calcIndex = _currentPuzzle.originalText.indexOf('calculat');
      if (calcIndex >= 0) {
        final endPart = _currentPuzzle.originalText.substring(calcIndex, calcIndex + 10);
        debugPrint('🔍 "calculat" portion: "$endPart" (length: ${endPart.length})');
        if (endPart.length >= 10) {
          debugPrint('🔍 Last chars of calculated: "${endPart.substring(8)}"');
        }
      }
      
      // Check the end of "trajectories"
      final trajIndex = _currentPuzzle.originalText.indexOf('trajector');
      if (trajIndex >= 0) {
        final endPart = _currentPuzzle.originalText.substring(trajIndex, trajIndex + 12);
        debugPrint('🔍 "trajector" portion: "$endPart" (length: ${endPart.length})');
        if (endPart.length >= 12) {
          debugPrint('🔍 Last chars of trajectories: "${endPart.substring(9)}"');
        }
      }
      
      debugPrint('🔍 ==========================================');
    }
    
    // Special debug for "university" word truncation
    if (_currentPuzzle.originalText.contains('university')) {
      debugPrint('🔍 ===== UNIVERSITY WORD TRUNCATION DEBUG =====');
      debugPrint('🔍 Original text: "${_currentPuzzle.originalText}"');
      debugPrint('🔍 Encrypted text: "${_currentPuzzle.encryptedText}"');
      
      // Check for "university" vs "universit"
      debugPrint('🔍 Looking for "university" in original: ${_currentPuzzle.originalText.contains("university")}');
      debugPrint('🔍 Looking for "universit" in original: ${_currentPuzzle.originalText.contains("universit")}');
      debugPrint('🔍 Looking for "university" in encrypted: ${_currentPuzzle.encryptedText.contains("university")}');
      debugPrint('🔍 Looking for "universit" in encrypted: ${_currentPuzzle.encryptedText.contains("universit")}');
      
      // Check the end of "university"
      final univIndex = _currentPuzzle.originalText.indexOf('universit');
      if (univIndex >= 0) {
        final endPart = _currentPuzzle.originalText.substring(univIndex, univIndex + 10);
        debugPrint('🔍 "universit" portion: "$endPart" (length: ${endPart.length})');
        if (endPart.length >= 10) {
          debugPrint('🔍 Last char of university: "${endPart[9]}" (code: ${endPart[9].codeUnitAt(0)})');
        }
      }
      
      debugPrint('🔍 ============================================');
    }
    
    // Special debug for "Montgomery" word truncation
    if (_currentPuzzle.originalText.contains('Montgomery')) {
      debugPrint('🔍 ===== MONTGOMERY WORD TRUNCATION DEBUG =====');
      debugPrint('🔍 Original text: "${_currentPuzzle.originalText}"');
      debugPrint('🔍 Encrypted text: "${_currentPuzzle.encryptedText}"');
      
      // Check for "Montgomery" vs "Montgomer"
      debugPrint('🔍 Looking for "Montgomery" in original: ${_currentPuzzle.originalText.contains("Montgomery")}');
      debugPrint('🔍 Looking for "Montgomer" in original: ${_currentPuzzle.originalText.contains("Montgomer")}');
      debugPrint('🔍 Looking for "Montgomery" in encrypted: ${_currentPuzzle.encryptedText.contains("Montgomery")}');
      debugPrint('🔍 Looking for "Montgomer" in encrypted: ${_currentPuzzle.encryptedText.contains("Montgomer")}');
      
      // Check the end of "Montgomery"
      final montIndex = _currentPuzzle.originalText.indexOf('Montgomer');
      if (montIndex >= 0) {
        final endPart = _currentPuzzle.originalText.substring(montIndex, montIndex + 10);
        debugPrint('🔍 "Montgomer" portion: "$endPart" (length: ${endPart.length})');
        if (endPart.length >= 10) {
          debugPrint('🔍 Last char of Montgomery: "${endPart[9]}" (code: ${endPart[9].codeUnitAt(0)})');
        }
      }
      
      debugPrint('🔍 ============================================');
    }
    
    // Special debug for question mark/number display issues
    if (_currentPuzzle.originalText.contains('?') || _currentPuzzle.originalText.contains('7')) {
      debugPrint('🔍 ===== QUESTION MARK / NUMBER 7 DISPLAY DEBUG =====');
      debugPrint('🔍 Original text: "${_currentPuzzle.originalText}"');
      debugPrint('🔍 Encrypted text: "${_currentPuzzle.encryptedText}"');
      
      // Check each character for '?' and '7'
      for (int i = 0; i < _currentPuzzle.originalText.length; i++) {
        final char = _currentPuzzle.originalText[i];
        if (char == '?' || char == '7') {
          debugPrint('🔍 Found "$char" at position $i (code: ${char.codeUnitAt(0)})');
          if (i < _currentPuzzle.encryptedText.length) {
            final encryptedChar = _currentPuzzle.encryptedText[i];
            debugPrint('🔍   Encrypted as: "$encryptedChar" (code: ${encryptedChar.codeUnitAt(0)})');
          }
        }
      }
      
      debugPrint('🔍 ============================================');
    }
    
    // GENERAL DEBUG: Check for common word truncation patterns
    debugPrint('🔍 ===== GENERAL TRUNCATION CHECK =====');
    debugPrint('🔍 Original vs Encrypted length: ${_currentPuzzle.originalText.length} vs ${_currentPuzzle.encryptedText.length}');
    
    // Check for common word endings that might be truncated
    // final commonEndings = ['ed', 'er', 'es', 'ies', 'ion', 'tion', 'ing', 'ly', 're', 's\''];
    final commonWords = ['America\'s', 'millionaire', 'calculated', 'trajectories', 'trajectory', 'university', 'Montgomery'];
    
    for (String word in commonWords) {
      if (_currentPuzzle.originalText.contains(word)) {
        debugPrint('🔍 Found "$word" in original');
        // Check if it appears complete in encrypted text
        if (!_currentPuzzle.encryptedText.contains(word)) {
          debugPrint('🔍 ❌ "$word" NOT found in encrypted text - TRUNCATION DETECTED!');
          // Look for partial matches
          for (int i = word.length - 1; i >= 3; i--) {
            final partial = word.substring(0, i);
            if (_currentPuzzle.encryptedText.contains(partial)) {
              debugPrint('🔍 Found partial: "$partial" (missing: "${word.substring(i)}")');
              break;
            }
          }
        } else {
          debugPrint('🔍 ✅ "$word" found complete in encrypted text');
        }
      }
    }
    
    // Check character by character if lengths differ
    if (_currentPuzzle.originalText.length != _currentPuzzle.encryptedText.length) {
      debugPrint('🔍 ❌ LENGTH MISMATCH DETECTED!');
      debugPrint('🔍 Original: ${_currentPuzzle.originalText.length} chars');
      debugPrint('🔍 Encrypted: ${_currentPuzzle.encryptedText.length} chars');
      final minLength = _currentPuzzle.originalText.length < _currentPuzzle.encryptedText.length 
          ? _currentPuzzle.originalText.length 
          : _currentPuzzle.encryptedText.length;
      
      // Show first difference
      for (int i = 0; i < minLength; i++) {
        if (_currentPuzzle.originalText[i] != _currentPuzzle.encryptedText[i]) {
          debugPrint('🔍 First difference at position $i:');
          debugPrint('🔍   Original: "${_currentPuzzle.originalText[i]}" (${_currentPuzzle.originalText[i].codeUnitAt(0)})');
          debugPrint('🔍   Encrypted: "${_currentPuzzle.encryptedText[i]}" (${_currentPuzzle.encryptedText[i].codeUnitAt(0)})');
          break;
        }
      }
    }
    debugPrint('🔍 =====================================');
    
    // Special debug for "Who Am I" and "Inventor/Inventions" puzzles
    if (_currentPuzzle.category == 'Who Am I' || 
        _currentPuzzle.category == 'Inventor' || 
        _currentPuzzle.category == 'Inventions') {
      debugPrint('🎭 ${_currentPuzzle.category?.toUpperCase()} PUZZLE DETECTED');
      debugPrint('🎭 Expected answer: ${_currentPuzzle.author}');
      debugPrint('🎭 Checking for text truncation...');
      
      // Show cipher mapping to debug issues
      debugPrint('🎭 CIPHER MAPPING:');
      _currentPuzzle.cipher.forEach((original, encrypted) {
        debugPrint('🎭   $original -> $encrypted');
      });
      
      // Check specific words in puzzles (like "railroad" for Harriet Tubman)
      if (_currentPuzzle.originalText.contains('railroad')) {
        debugPrint('🎭 ✅ "railroad" found in original text');
      } else if (_currentPuzzle.originalText.contains('railroa')) {
        debugPrint('🎭 ❌ "railroad" is truncated to "railroa"');
      } else {
        debugPrint('🎭 ❓ "railroad" not found at all');
      }
    }
    
    // Debug: Print revealed letters info for easy puzzles
    if (_currentPuzzle.difficulty == 'Easy') {
      debugPrint('🔤 Easy puzzle revealed letters: ${_currentPuzzle.revealedLetters}');
      debugPrint('🔤 Pre-populated user solution: ${_currentPuzzle.userSolution}');
      debugPrint('🔤 Encrypted text: ${_currentPuzzle.encryptedText}');
      debugPrint('🔤 Original text: ${_currentPuzzle.originalText}');
      
      // Show cipher mapping for revealed letters
      for (String revealedLetter in _currentPuzzle.revealedLetters) {
        final encryptedLetter = _currentPuzzle.cipher[revealedLetter];
        debugPrint('🔤 Revealed: "$revealedLetter" appears as "$encryptedLetter" in encrypted text');
      }
      
      // Show what should be pre-filled
      debugPrint('🔤 Should be pre-filled:');
      for (String encryptedChar in _currentPuzzle.encryptedText.split('')) {
        if (RegExp(r'[A-Z]').hasMatch(encryptedChar)) {
          final original = _getOriginalLetter(encryptedChar);
          final isRevealed = _currentPuzzle.revealedLetters.contains(original);
          final userSolution = _currentPuzzle.userSolution[encryptedChar] ?? '';
          debugPrint('🔤   $encryptedChar -> $original (revealed: $isRevealed, solution: $userSolution)');
        }
      }
    }
    
    _setupControllers();
  }

  void _setupControllers() {
    // Create controllers for each unique encrypted letter
    final encryptedLetters = _currentPuzzle.encryptedText
        .replaceAll(RegExp(r'[^A-Z]'), '')
        .split('')
        .toSet();

    // First, pre-fill the user solution with revealed letters
    for (String revealedLetter in _currentPuzzle.revealedLetters) {
      final encryptedLetter = _currentPuzzle.cipher[revealedLetter];
      if (encryptedLetter != null) {
        _currentPuzzle.userSolution[encryptedLetter] = revealedLetter;
        debugPrint('🔤 Pre-filled revealed letter: $encryptedLetter -> $revealedLetter');
      }
    }

    // Only create controllers for letters that are NOT revealed
    for (String letter in encryptedLetters) {
      final originalLetter = _getOriginalLetter(letter);
      if (!_currentPuzzle.revealedLetters.contains(originalLetter)) {
        _letterControllers[letter] = TextEditingController();
        _focusNodes[letter] = FocusNode();
        
        _letterControllers[letter]!.addListener(() {
          _onLetterChanged(letter, _letterControllers[letter]!.text);
        });
        debugPrint('🔤 Created controller for non-revealed letter: $letter (original: $originalLetter)');
      } else {
        debugPrint('🔤 Skipped controller for revealed letter: $letter (original: $originalLetter)');
      }
    }
  }

  String _getOriginalLetter(String cipherLetter) {
    for (String original in _currentPuzzle.cipher.keys) {
      if (_currentPuzzle.cipher[original] == cipherLetter) {
        return original;
      }
    }
    // Debug: This should rarely happen - cipher letter not found in mapping
    debugPrint('🔤 ❌ WARNING: Cipher letter "$cipherLetter" not found in cipher mapping, returning as-is');
    return cipherLetter;
  }

  void _onLetterChanged(String cipherLetter, String userInput) {
    if (userInput.isEmpty) {
      setState(() {
        _currentPuzzle.userSolution.remove(cipherLetter);
      });
      debugPrint('🔤 Letter cleared: $cipherLetter');
      _checkSolution();
      return;
    }

    final input = userInput.toUpperCase();
    // Accept letters (A-Z), numbers (0-9), and apostrophes (')
    if (RegExp(r"[A-Z0-9']").hasMatch(input)) {
      // If user entered a number, convert it to corresponding letter for internal storage
      String letterForStorage = input;
      if (RegExp(r'[0-9]').hasMatch(input)) {
        final numberToLetter = {
          '0': 'A', '1': 'B', '2': 'C', '3': 'D', '4': 'E',
          '5': 'F', '6': 'G', '7': 'H', '8': 'I', '9': 'J'
        };
        letterForStorage = numberToLetter[input]!;
      }
      
      setState(() {
        _currentPuzzle.userSolution[cipherLetter] = letterForStorage;
      });
      
      final originalLetter = _getOriginalLetter(cipherLetter);
      final isCorrect = letterForStorage == originalLetter;
      debugPrint('🔤 Input entered: $cipherLetter -> $input (stored as: $letterForStorage, original: $originalLetter, correct: $isCorrect)');
      
      // Special debug for Who Am I and Inventor/Inventions puzzles
      if (_currentPuzzle.category == 'Who Am I' || 
          _currentPuzzle.category == 'Inventor' || 
          _currentPuzzle.category == 'Inventions') {
        final filledCount = _currentPuzzle.userSolution.length;
        final totalLetters = _currentPuzzle.encryptedText.replaceAll(RegExp(r'[^A-Z]'), '').split('').toSet().length;
        debugPrint('🎭 ${_currentPuzzle.category} progress: $filledCount/$totalLetters unique letters filled');
      }
      
      _checkSolution();
    }
  }

  void _checkSolution() {
    final solvedLetters = _calculateSolvedLetters();
    final totalLetters = _calculateTotalLetters();
    debugPrint('🔍 Progress check: $solvedLetters/$totalLetters letters solved');
    
    // ALWAYS show category info to debug detection issues
    debugPrint('🔍 CATEGORY DEBUG: "${_currentPuzzle.category}" (type: ${_currentPuzzle.category.runtimeType})');
    debugPrint('🔍 Author: "${_currentPuzzle.author}"');
    debugPrint('🔍 Original text: "${_currentPuzzle.originalText}"');
    
    // SPECIAL CHECK: Debug inventor puzzle detection (including "Inventions")
    final isInventorCategory = _currentPuzzle.category == 'Inventor' || 
                              _currentPuzzle.category == 'Inventions' ||
                              _currentPuzzle.category?.toLowerCase().contains('inventor') == true ||
                              _currentPuzzle.category?.toLowerCase().contains('invention') == true;
    if (isInventorCategory) {
      debugPrint('🔧 INVENTOR/INVENTIONS PUZZLE DETECTED!');
      debugPrint('🔧 Category: "${_currentPuzzle.category}"');
      debugPrint('🔧 hasShownReveal = $_hasShownReveal');
      debugPrint('🔧 Should show reveal dialog = ${!_hasShownReveal}');
    } else {
      debugPrint('❌ NOT detected as Inventor/Inventions - exact category: "${_currentPuzzle.category}"');
      debugPrint('❌ Category length: ${_currentPuzzle.category?.length}');
      debugPrint('❌ Category contains "Inventor": ${_currentPuzzle.category?.contains("Inventor")}');
      debugPrint('❌ Category contains "Inventions": ${_currentPuzzle.category?.contains("Inventions")}');
    }
    
    // Enhanced check for "Who Am I" and "Inventor"/"Inventions" puzzles (with flexible matching)
    final isWhoAmI = _currentPuzzle.category == 'Who Am I';
    final isInventor = _currentPuzzle.category == 'Inventor' || 
                      _currentPuzzle.category == 'Inventions' ||
                      _currentPuzzle.category?.toLowerCase().contains('inventor') == true ||
                      _currentPuzzle.category?.toLowerCase().contains('invention') == true;
    final isFamousQuotes = _currentPuzzle.category == 'Famous Quotes' ||
                          _currentPuzzle.category?.toLowerCase().contains('famous quote') == true;

    if (isWhoAmI || isInventor || isFamousQuotes) {
      String categoryType = 'FAMOUS QUOTES';
      if (isInventor) categoryType = 'INVENTOR/INVENTIONS';
      if (isWhoAmI) categoryType = 'WHO AM I';
      debugPrint('🎭 $categoryType puzzle detected via flexible matching!');
      debugPrint('🎭 Exact category: "${_currentPuzzle.category}"');
      
      // For these puzzles, check completion percentage for reveal dialog
      final allLettersFilled = _areAllLettersFilled();
      final completionPercentage = totalLetters > 0 ? (solvedLetters / totalLetters) : 0.0;
      final filledCount = _currentPuzzle.userSolution.length;
      final uniqueLettersInPuzzle = _currentPuzzle.encryptedText.replaceAll(RegExp(r'[^A-Z]'), '').split('').toSet().length;
      
      debugPrint('🎭 $categoryType puzzle check:');
      debugPrint('🎭   allLettersFilled=$allLettersFilled');
      debugPrint('🎭   completionPercentage=${(completionPercentage * 100).toStringAsFixed(1)}%');
      debugPrint('🎭   filledCount=$filledCount, uniqueLetters=$uniqueLettersInPuzzle');
      debugPrint('🎭   isCorrect=${_currentPuzzle.isCorrectSolution()}');
      debugPrint('🎭   alreadySolved=$_isPuzzleSolved');
      debugPrint('🎭   hasShownReveal=$_hasShownReveal');
      
      // First priority: Show reveal dialog at 50% completion (but only once)
      if (!_hasShownReveal && completionPercentage >= 0.5) {
        debugPrint('🎭 $categoryType - 50% reached! Showing reveal dialog for: ${_currentPuzzle.author}');
        setState(() {
          _hasShownReveal = true;
        });
        _showRevealDialog();
        debugPrint('🎭 Reveal dialog triggered at ${completionPercentage * 100}% completion.');
        return; // Don't check for completion yet, let them see the reveal first
      }
      
      // Second priority: If puzzle is completely solved, start celebration
      if (_currentPuzzle.isCorrectSolution() && !_isPuzzleSolved) {
        debugPrint('🎭 $categoryType PUZZLE COMPLETELY SOLVED! Starting celebration...');
        _handleSpecialPuzzleCompletion();
        return;
      }
    } else {
      debugPrint('🔍 NOT a special reveal puzzle - category is: "${_currentPuzzle.category}"');
    }
    
    // Check if puzzle is correctly solved (for regular puzzles)
    if (_currentPuzzle.isCorrectSolution() && !_isPuzzleSolved) {
      debugPrint('✅ SOLUTION COMPLETE! Triggering confetti...');
      _handlePuzzleCompletion();
    } else {
      debugPrint('❌ Solution not complete yet. isCorrect: ${_currentPuzzle.isCorrectSolution()}, alreadySolved: $_isPuzzleSolved');
    }
  }

  // Check if all letters are filled (for Who Am I puzzles)
  bool _areAllLettersFilled() {
    int totalLetters = 0;
    int filledLetters = 0;
    
    for (String char in _currentPuzzle.encryptedText.split('')) {
      if (RegExp(r'[A-Z]').hasMatch(char)) {
        totalLetters++;
        
        // Check if this letter has been filled by user or is revealed
        final originalLetter = _getOriginalLetter(char);
        final isRevealed = _currentPuzzle.revealedLetters.contains(originalLetter);
        final hasUserInput = _currentPuzzle.userSolution.containsKey(char);
        
        if (isRevealed || hasUserInput) {
          filledLetters++;
        } else {
          debugPrint('🎭 Unfilled letter found: $char (original: $originalLetter)');
        }
      }
    }
    
    debugPrint('🎭 Letter status: $filledLetters/$totalLetters filled');
    return filledLetters == totalLetters && totalLetters > 0;
  }

  void _handlePuzzleCompletion() {
    debugPrint('🎉 PUZZLE COMPLETED! Starting completion sequence...');
    setState(() {
      _isPuzzleSolved = true;
    });

    // Handle challenge completion if this is a challenge puzzle
    if (widget.isChallenge) {
      _handleChallengeCompletion();
    }

    // IMMEDIATE confetti launch - no delay
    debugPrint('🎊 IMMEDIATE confetti launch!');
    _confettiController.play();
    _successController.forward();

    // Add delay only for hiding success overlay
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        debugPrint('🎊 Hiding success overlay...');
        setState(() => _isPuzzleSolved = false);
      }
    });

    // Check for achievements
    _checkForAchievements();

    // Show completion dialog after confetti and congratulations have had time to be enjoyed
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) {
        debugPrint('🎊 Showing completion dialog...');
        _showCompletionDialog();
      }
    });
  }

  void _handleSpecialPuzzleCompletion() {
    debugPrint('🎭 SPECIAL PUZZLE SOLVED! Starting celebration...');
    setState(() {
      _isPuzzleSolved = true;
    });

    // Handle challenge completion if this is a challenge puzzle
    if (widget.isChallenge) {
      _handleChallengeCompletion();
    }

    // IMMEDIATE confetti launch for special puzzles too
    debugPrint('🎊 IMMEDIATE special puzzle confetti launch!');
    _confettiController.play();
    _successController.forward();

    // Add delay only for hiding success overlay
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        debugPrint('🎊 Hiding special puzzle success overlay...');
        setState(() => _isPuzzleSolved = false);
      }
    });

    // Check for achievements
    _checkForAchievements();

    // Show completion dialog after celebration
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) {
        debugPrint('🎊 Showing special puzzle completion dialog...');
        _showCompletionDialog();
      }
    });
  }

  Future<void> _handleChallengeCompletion() async {
    debugPrint('🏆 CHALLENGE COMPLETED! Awarding rewards...');
    
    if (!mounted) return;
    
    try {
      final challengeService = ChallengeService();
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      
      // Mark challenge as completed
      await challengeService.completeChallenge();
      
      // Award 5 hint coins
      await userProvider.addHintCoins(5);
      
      debugPrint('🎉 Challenge rewards awarded! 5 hint coins added. Total: ${userProvider.currentUser?.hintCoins ?? 0}');
    } catch (e) {
      debugPrint('❌ Error awarding challenge rewards: $e');
    }
  }

  void _checkForAchievements() {
    // Increment solved puzzles count in achievement service
    final achievementService = Provider.of<AchievementService>(context, listen: false);
    achievementService.incrementSolvedPuzzles();
  }

  void _showCompletionDialog() {
    final stats = _puzzleService.getPuzzleStats(_currentPuzzle);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        contentPadding: EdgeInsets.all(ResponsiveUtils.padding16),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              widget.isChallenge ? Icons.emoji_events : Icons.celebration, 
              color: widget.isChallenge ? Colors.amber : Colors.green, 
              size: ResponsiveUtils.scale(24) // Responsive icon size
            ),
            SizedBox(width: ResponsiveUtils.spacing4 * 2), // Responsive spacing
            Flexible(
              child: Text(
                widget.isChallenge ? 'Challenge Complete!' : 'Puzzle Solved!',
                style: TextStyle(
                  fontSize: ResponsiveUtils.fontSize18, // Responsive font size
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.isChallenge) ...[
              Container(
                padding: EdgeInsets.all(ResponsiveUtils.padding12),
                margin: EdgeInsets.only(bottom: ResponsiveUtils.padding12),
                decoration: BoxDecoration(
                  color: Colors.amber[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber[300]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.emoji_events, color: Colors.amber[600], size: ResponsiveUtils.scale(18)),
                    SizedBox(width: ResponsiveUtils.spacing4 * 2),
                    Expanded(
                      child: Text(
                        'Congratulations! You earned 5 hint coins!',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: ResponsiveUtils.fontSize14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            Text(
              'Difficulty: ${_currentPuzzle.difficulty}',
              style: TextStyle(fontSize: ResponsiveUtils.fontSize14),
            ),
            Text(
              'Accuracy: ${_currentPuzzle.getAccuracy().toStringAsFixed(1)}%',
              style: TextStyle(fontSize: ResponsiveUtils.fontSize14),
            ),
            Text(
              'Letters: ${stats.totalLetters}',
              style: TextStyle(fontSize: ResponsiveUtils.fontSize14),
            ),
            Text(
              'Words: ${stats.wordCount}',
              style: TextStyle(fontSize: ResponsiveUtils.fontSize14),
            ),
            SizedBox(height: ResponsiveUtils.padding12),
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.padding12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green[300]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.monetization_on, color: Colors.green[600], size: ResponsiveUtils.scale(18)),
                  SizedBox(width: ResponsiveUtils.spacing4 * 2),
                  Flexible(
                    child: Text(
                      'Hint Coins: ${userProvider.currentUser?.hintCoins ?? 0}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                        fontSize: ResponsiveUtils.fontSize14,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.puzzleData != null) ...[
              SizedBox(height: ResponsiveUtils.padding12),
              Text(
                'Historical Context:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: ResponsiveUtils.fontSize14,
                ),
              ),
              Text(
                widget.puzzleData!.historicalContext,
                style: TextStyle(fontSize: ResponsiveUtils.fontSize12),
              ),
            ],
          ],
        ),
        actions: [
          // Row for better button layout on smaller screens
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              if (!widget.isChallenge) ...[
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _generateNewPuzzle();
                    },
                    child: Text(
                      'New Puzzle',
                      style: TextStyle(fontSize: ResponsiveUtils.fontSize12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                SizedBox(width: ResponsiveUtils.spacing4 * 2),
              ],
              Expanded(
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    widget.isChallenge ? 'Back to Challenges' : 'Back to Menu',
                    style: TextStyle(fontSize: ResponsiveUtils.fontSize12),
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
          if (!widget.isChallenge) ...[
            SizedBox(height: ResponsiveUtils.spacing4 * 2),
            // Full-width logout button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  try {
                    await userProvider.logout();
                    if (context.mounted) {
                      // Navigate to root and clear all routes
                      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Logout failed: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[400],
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: ResponsiveUtils.padding8),
                ),
                child: Text(
                  'Logout',
                  style: TextStyle(fontSize: ResponsiveUtils.fontSize14),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showRevealDialog() {
    debugPrint('🎭 _showRevealDialog called! Author: ${_currentPuzzle.author}');
    debugPrint('🎭 Historical context: ${_currentPuzzle.historicalContext}');
    
    // Determine the appropriate title based on category (with flexible matching)
    String dialogTitle = 'Who Am I?';
    String dialogQuestion = 'The answer is...';
    bool isInventorPuzzle = _currentPuzzle.category == 'Inventor' || 
                           _currentPuzzle.category == 'Inventions' ||
                           _currentPuzzle.category?.toLowerCase().contains('inventor') == true ||
                           _currentPuzzle.category?.toLowerCase().contains('invention') == true;
    
    if (isInventorPuzzle) {
      dialogTitle = 'Which Inventor?';
      dialogQuestion = 'The inventor is...';
    }
    
    // Use post-frame callback to ensure the dialog shows after current frame renders
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            debugPrint('🎭 Building reveal dialog...');
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Icon(
                    isInventorPuzzle ? Icons.engineering : Icons.lightbulb, 
                    color: Colors.amber[600], 
                    size: 28
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      dialogTitle,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              content: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.45,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.purple[100]!, Colors.purple[200]!],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.purple[300]!, width: 2),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              isInventorPuzzle ? Icons.lightbulb_outline : Icons.star,
                              color: Colors.purple[700],
                              size: 28,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              dialogQuestion,
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.purple[800],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _currentPuzzle.author ?? 'Unknown',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.purple[900],
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            if (_currentPuzzle.historicalContext != null) ...[
                              Text(
                                _currentPuzzle.historicalContext!,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.purple[700],
                                  fontStyle: FontStyle.italic,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      debugPrint('🎭 User pressed "Amazing!" button, closing reveal dialog');
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple[600],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text(
                      'Amazing! 🎉',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      }
    });
  }

  void _generateNewPuzzle() {
    setState(() {
      _isPuzzleSolved = false;
      _hasShownReveal = false; // Reset reveal flag for new puzzle
    });

    _letterControllers.clear();
    _focusNodes.clear();

    // Generate puzzle from famous Black American quotes
    if (widget.category == null) {
      // Use daily quote if no category specified
      _currentPuzzle = _puzzleService.generateDailyQuotePuzzle();
    } else {
      _currentPuzzle = _puzzleService.generateQuotePuzzle(
        category: widget.category,
        difficulty: widget.difficulty ?? 'Medium',
      );
    }
    
    _setupControllers();
    _successController.reset();
  }

  void _useHintCoin() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    if (userProvider.currentUser!.hintCoins <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Not enough hint coins! Get more coins by watching ads or purchasing them in the store.'),
          backgroundColor: Colors.green,
        ),
      );
      return;
    }

    // Find an unsolved letter to reveal
    final unsolvedLetters = _currentPuzzle.encryptedText
        .replaceAll(RegExp(r'[^A-Z]'), '')
        .split('')
        .where((letter) => 
          !_currentPuzzle.userSolution.containsKey(letter) &&
          !_currentPuzzle.revealedLetters.contains(_getOriginalLetter(letter)))
        .toSet()
        .toList();

    if (unsolvedLetters.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All letters are already solved!'),
          backgroundColor: Colors.green,
        ),
      );
      return;
    }

    // Reveal a random unsolved letter
    final randomLetter = unsolvedLetters[DateTime.now().millisecond % unsolvedLetters.length];
    final originalLetter = _getOriginalLetter(randomLetter);

    setState(() {
      _currentPuzzle.userSolution[randomLetter] = originalLetter;
    });

    if (_letterControllers.containsKey(randomLetter)) {
      _letterControllers[randomLetter]!.text = originalLetter;
    }

    userProvider.spendHintCoins(1);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Revealed: $randomLetter → $originalLetter'),
        backgroundColor: Colors.green,
      ),
    );

    _checkSolution();
  }
  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context); // Initialize responsive utils
    final userProvider = Provider.of<UserProvider>(context);
    final solvedLetters = _calculateSolvedLetters();
    final totalLetters = _calculateTotalLetters();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Hint coins display
          GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => const HintCoinStoreScreen(),
              );
            },
            onLongPress: () async {
              // DEBUG: Add 100 hint coins for testing
              if (!mounted) return;

              final userProvider = Provider.of<UserProvider>(context, listen: false);
              await userProvider.addHintCoins(100);

              if (!mounted) return;
              // Re-obtain userProvider to ensure up-to-date state
              // ignore: use_build_context_synchronously
              final updatedUserProvider = Provider.of<UserProvider>(context, listen: false);
              // ignore: use_build_context_synchronously
              final messenger = ScaffoldMessenger.of(context);
              messenger.showSnackBar(
                SnackBar(
                  content: Text('🎉 Added 100 hint coins! Total: ${updatedUserProvider.currentUser?.hintCoins ?? 0}'),
                  backgroundColor: Colors.green,
                  duration: const Duration(seconds: 2),
                ),
              );
              debugPrint('🪙 DEBUG: Added 100 hint coins. New total: ${updatedUserProvider.currentUser?.hintCoins ?? 0}');
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade600, Colors.green.shade800],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.monetization_on, color: Colors.white, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    '${userProvider.currentUser?.hintCoins ?? 0}',
                    style: const TextStyle(
                      color: Colors.white, 
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Title Section
                _buildTitleSection(),
                
                const SizedBox(height: 20),
                
                // Progress Bar Section
                _buildProgressSection(solvedLetters, totalLetters),
                
                const SizedBox(height: 20),
                
                // Puzzle Display
                _buildPuzzleDisplay(),
                
                const SizedBox(height: 20),
                
                // Actions Section
                _buildActionsSection(userProvider),
                
                const SizedBox(height: 100), // Extra space for success overlay
              ],
            ),
          ),

          // Success overlay with new confetti
          if (_isPuzzleSolved)
            IgnorePointer(
              child: Container(
                color: Colors.black.withValues(alpha: 0.1),
                child: Stack(
                  children: [
                    // New confetti widget
                    Align(
                      alignment: Alignment.topCenter,
                      child: ConfettiWidget(
                        confettiController: _confettiController,
                        blastDirectionality: BlastDirectionality.explosive,
                        shouldLoop: false,
                        colors: const [
                          Colors.green,
                          Colors.blue,
                          Colors.pink,
                          Colors.orange,
                          Colors.purple,
                          Colors.yellow,
                          Colors.red,
                          Colors.cyan,
                          Colors.amber,
                          Colors.lime,
                        ],
                        numberOfParticles: 100,
                        gravity: 0.6,
                      ),
                    ),
                    // Success dialog
                    Center(
                      child: ScaleTransition(
                        scale: _successController,
                        child: Card(
                          elevation: 8,
                          margin: EdgeInsets.all(ResponsiveUtils.padding16 * 2), // Responsive margin
                          child: Container(
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.of(context).size.width * 0.8,
                              maxHeight: MediaQuery.of(context).size.height * 0.6,
                            ),
                            padding: EdgeInsets.all(ResponsiveUtils.padding16),
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Enhanced celebration animation
                                  SizedBox(
                                    width: ResponsiveUtils.spacing4 * 20, // ~68px scaled
                                    height: ResponsiveUtils.spacing4 * 20, // ~68px scaled
                                    child: Stack(
                                      children: [
                                        // Background celebration icon
                                        Center(
                                          child: Icon(
                                            Icons.celebration,
                                            size: ResponsiveUtils.spacing4 * 16, // ~54px scaled
                                            color: Colors.green[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: ResponsiveUtils.spacing4 * 3), // ~10px
                                  Text(
                                    'Congratulations!',
                                    style: TextStyle(
                                      fontSize: ResponsiveUtils.fontSize20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: ResponsiveUtils.spacing4 * 2), // ~7px
                                  Text(
                                    'You solved the cryptogram!',
                                    style: TextStyle(fontSize: ResponsiveUtils.fontSize14),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: ResponsiveUtils.spacing4 * 3), // ~10px
                                  Text(
                                    '🎉 Enjoy your achievement! 🎉',
                                    style: TextStyle(
                                      fontSize: ResponsiveUtils.fontSize12,
                                      fontStyle: FontStyle.italic,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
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
        ],
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return Colors.green;
      case 'medium':
        return Colors.green.shade600;
      case 'hard':
        return Colors.green.shade800;
      default:
        return Colors.green.shade400;
    }
  }

  Widget _buildCryptogramDisplay() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          Text(
            'Tap letters to solve the cryptogram',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 16),
          // Ensure the cryptogram has enough space and can scroll if needed
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: 100,
              maxHeight: MediaQuery.of(context).size.height * 0.4, // Limit height but ensure visibility
            ),
            child: _buildInteractiveCryptogram(),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractiveCryptogram() {
    final words = _currentPuzzle.encryptedText.split(' ');
    
    // Debug: Check for specific W.E.B. Du Bois quote truncation
    if (_currentPuzzle.encryptedText.contains('repression') || _currentPuzzle.author?.contains('Du Bois') == true) {
      debugPrint('🎯 W.E.B. DU BOIS QUOTE DEBUG:');
      debugPrint('🎯 Original text: "${_currentPuzzle.originalText}"');
      debugPrint('🎯 Encrypted text: "${_currentPuzzle.encryptedText}"');
      debugPrint('🎯 Words split: $words');
      debugPrint('🎯 Last word: "${words.last}"');
      debugPrint('🎯 Last word length: ${words.last.length}');
      
      // Check if "repression" word is intact
      for (int i = 0; i < words.length; i++) {
        final word = words[i];
        if (word.contains('REPRESSION') || word.length >= 10) {
          debugPrint('🎯 Word $i: "$word" (length: ${word.length})');
          // Check character by character
          for (int j = 0; j < word.length; j++) {
            debugPrint('🎯   Char $j: "${word[j]}"');
          }
        }
      }
    }
    
    // Debug: Check for Madam CJ Walker millionaire truncation
    if (_currentPuzzle.encryptedText.contains('millionaire') || _currentPuzzle.originalText.contains('Madam CJ Walker')) {
      debugPrint('🏛️ MADAM CJ WALKER QUOTE DEBUG:');
      debugPrint('🏛️ Original text: "${_currentPuzzle.originalText}"');
      debugPrint('🏛️ Encrypted text: "${_currentPuzzle.encryptedText}"');
      debugPrint('🏛️ Words split: $words');
      
      // Check if "millionaire" word is intact
      for (int i = 0; i < words.length; i++) {
        final word = words[i];
        if (word.contains('MILLIONAIRE') || word.length >= 11) {
          debugPrint('🏛️ Word $i: "$word" (length: ${word.length})');
          // Check character by character for truncation
          for (int j = 0; j < word.length; j++) {
            debugPrint('🏛️   Char $j: "${word[j]}"');
          }
        }
      }
    }
    
    // Debug: Check for apostrophe issues in UI layer
    if (_currentPuzzle.encryptedText.contains('people') || _currentPuzzle.encryptedText.contains('America')) {
      debugPrint('🎨 UI LAYER DEBUG:');
      debugPrint('🎨 Encrypted text: "${_currentPuzzle.encryptedText}"');
      debugPrint('🎨 Contains "people s": ${_currentPuzzle.encryptedText.contains("people s")}');
      debugPrint('🎨 Contains "people\'s": ${_currentPuzzle.encryptedText.contains("people's")}');
      debugPrint('🎨 Contains "America s": ${_currentPuzzle.encryptedText.contains("America s")}');
      debugPrint('🎨 Contains "America\'s": ${_currentPuzzle.encryptedText.contains("America's")}');
      debugPrint('🎨 Words split: $words');
    }
    
    // Debug: Check for "railroad" truncation in Who Am I puzzles
    if (_currentPuzzle.category == 'Who Am I') {
      debugPrint('🎭 CRYPTOGRAM DEBUG:');
      debugPrint('🎭 Original text: "${_currentPuzzle.originalText}"');
      debugPrint('🎭 Encrypted text: "${_currentPuzzle.encryptedText}"');
      debugPrint('🎭 Words split: $words');
      
      // Look for the word containing "railroad"
      for (int i = 0; i < words.length; i++) {
        final word = words[i];
        if (word.length >= 6) { // "railroad" is 8 chars, encrypted might be different
          debugPrint('🎭 Word $i: "$word" (length: ${word.length})');
        }
      }
    }
    
    // Get screen width to determine if we need to break long words
    final screenWidth = MediaQuery.of(context).size.width;
    final maxCharactersPerLine = ((screenWidth - 32) / 18.6).floor(); // Updated for 18px width + 0.6px margin
    
    debugPrint('📱 Screen width: $screenWidth, Max chars per line: $maxCharactersPerLine');
    
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children: words.map((word) => Row(
            mainAxisSize: MainAxisSize.min,
            children: word.split('').map((char) => _buildCharacterWidget(char)).toList(),
          )).toList(),
        ),
      ),
    );
  }

  Widget _buildCharacterWidget(String char) {
    // Debug: Track apostrophe and character rendering
    if (char == "'" || char == "'" || char == ' ') {
      debugPrint('🎨 CHAR DEBUG: Rendering char: "$char" (code: ${char.codeUnitAt(0)})');
    }
    
    // Debug: Track long word character rendering for W.E.B. Du Bois quote
    if (_currentPuzzle.encryptedText.contains('repression') || _currentPuzzle.author?.contains('Du Bois') == true) {
      if (char == 'N' || char == 'M' || char == 'R') {
        debugPrint('🎯 CHAR RENDER: "$char" in Du Bois quote');
      }
    }
    
    // Handle non-letter characters (punctuation, numbers, etc.)
    if (!RegExp(r'[A-Z]').hasMatch(char)) {
      // Check if this punctuation should be revealed in the solution area
      final isRevealed = _currentPuzzle.revealedLetters.contains(char);
      
      // Special handling for numbers (0-9) - they should be displayed normally
      if (RegExp(r'[0-9]').hasMatch(char)) {
        return Container(
          width: 18, // Further reduced from 20 to 18 for Galaxy A10e compatibility
          height: 55,
          margin: const EdgeInsets.symmetric(horizontal: 0.3), // Further reduced margin
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Solution area - show number if revealed (no border for numbers)
              Container(
                height: 22,
                alignment: Alignment.center,
                child: Text(
                  isRevealed ? char : '', // Show number in solution if revealed
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Courier',
                    color: isRevealed ? Colors.green[700] : Colors.blue[700],
                    fontWeight: FontWeight.bold,
                    height: 1.0,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              // Number positioned in encrypted area
              Expanded(
                child: Container(
                  alignment: Alignment.topCenter,
                  child: Text(
                    char, // Display the number as-is, no conversion
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'Courier',
                      color: isRevealed ? Colors.green[400] : Colors.grey[600],
                      fontWeight: FontWeight.bold,
                      height: 1.0, // Consistent line height
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }
      
      // Handle other punctuation (?, !, ., ', ,, etc.)
      return Container(
        width: 18, // Further reduced from 20 to 18 for Galaxy A10e compatibility
        height: 55,
        margin: const EdgeInsets.symmetric(horizontal: 0.3), // Further reduced margin
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Solution area - show punctuation if revealed (no border for punctuation)
            Container(
              height: 22,
              alignment: Alignment.center,
              child: Text(
                isRevealed ? char : '', // Show punctuation in solution if revealed
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Courier',
                  color: isRevealed ? Colors.green[700] : Colors.blue[700],
                  fontWeight: FontWeight.bold,
                  height: 1.0,
                ),
              ),
            ),
            const SizedBox(height: 3),
            // Punctuation positioned in encrypted area
            Expanded(
              child: Container(
                alignment: Alignment.topCenter,
                child: Text(
                  char,
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'Courier',
                    color: isRevealed ? Colors.green[400] : Colors.grey[600],
                    fontWeight: FontWeight.bold,
                    height: 1.0, // Consistent line height
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // For encrypted letters, show the classic cryptogram format
    final isRevealed = _currentPuzzle.revealedLetters.contains(_getOriginalLetter(char));
    final userInput = _currentPuzzle.userSolution[char] ?? '';
    
    // Convert stored letter back to number if appropriate for display
    String displayInput = userInput;
    if (userInput.isNotEmpty && _currentPuzzle.originalText.contains(RegExp(r'[0-9]'))) {
      final letterToNumber = {
        'A': '0', 'B': '1', 'C': '2', 'D': '3', 'E': '4',
        'F': '5', 'G': '6', 'H': '7', 'I': '8', 'J': '9'
      };
      // Only convert to number if the original character at this position was actually a number
      final originalLetter = _getOriginalLetter(char);
      // CRITICAL FIX: Only convert if original character is a number, not a letter
      if (RegExp(r'[0-9]').hasMatch(originalLetter) && letterToNumber.containsKey(userInput)) {
        displayInput = letterToNumber[userInput]!;
      }
    }
    
    // Display revealed letters properly (should always show the actual letter)
    String revealedDisplay = '';
    if (isRevealed) {
      final originalLetter = _getOriginalLetter(char);
      revealedDisplay = originalLetter; // Always show the actual letter, never convert to number
    }
    
    // Debug for all puzzles to track revealed letter display issues
    if (isRevealed || _currentPuzzle.difficulty == 'Easy') {
      debugPrint('🔤 REVEAL DEBUG - Char: $char, Original: ${_getOriginalLetter(char)}, IsRevealed: $isRevealed, UserInput: "$userInput", DisplayInput: "$displayInput", RevealedDisplay: "$revealedDisplay"');
      if (isRevealed && revealedDisplay == char) {
        debugPrint('🔤 ❌ ERROR: Revealed letter "$char" is showing as itself instead of original "${_getOriginalLetter(char)}"');
      }
    }
    
    // Debug for number/letter conversion issues
    if (userInput.isNotEmpty) {
      final originalLetter = _getOriginalLetter(char);
      if (originalLetter != userInput && displayInput != userInput) {
        debugPrint('🔤 CONVERSION DEBUG - Char: $char, Original: "$originalLetter", UserInput: "$userInput", DisplayInput: "$displayInput"');
        if (originalLetter == '7' || originalLetter == 'H' || userInput == 'H') {
          debugPrint('🔤 NUMBER/LETTER H/7 - Original: "$originalLetter" (isNumber: ${RegExp(r'[0-9]').hasMatch(originalLetter)}), Stored: "$userInput", Displayed: "$displayInput"');
        }
      }
    }

    return GestureDetector(
      onTap: isRevealed ? null : () => _showLetterInputDialog(char), // Don't allow tapping revealed letters
      child: Container(
        width: 18, // Further reduced from 20 to 18 for Galaxy A10e compatibility
        height: 55,
        margin: const EdgeInsets.symmetric(horizontal: 0.3), // Further reduced margin
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Solution letter (top line)
            Container(
              height: 22,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.black, width: 1)),
              ),
              child: Text(
                isRevealed ? revealedDisplay : displayInput,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Courier',
                  fontWeight: FontWeight.bold,
                  color: isRevealed ? Colors.green[700] : Colors.blue[700],
                  height: 1.0, // Consistent line height
                ),
              ),
            ),
            const SizedBox(height: 3),
            // Encrypted letter (bottom)
            Expanded(
              child: Container(
                alignment: Alignment.topCenter,
                child: Text(
                  char,
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'Courier',
                    color: isRevealed ? Colors.green[400] : Colors.grey[600], // Different color for revealed letters
                    fontWeight: FontWeight.bold,
                    height: 1.0, // Consistent line height
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLetterInputDialog(String cipherLetter) {
    final TextEditingController dialogController = TextEditingController();
    final currentInput = _currentPuzzle.userSolution[cipherLetter] ?? '';
    
    // Convert stored letter back to number for display if appropriate
    String displayCurrentInput = currentInput;
    if (currentInput.isNotEmpty && _currentPuzzle.originalText.contains(RegExp(r'[0-9]'))) {
      final letterToNumber = {
        'A': '0', 'B': '1', 'C': '2', 'D': '3', 'E': '4',
        'F': '5', 'G': '6', 'H': '7', 'I': '8', 'J': '9'
      };
      final originalLetter = _getOriginalLetter(cipherLetter);
      // CRITICAL FIX: Only convert if original character is a number, not a letter
      if (RegExp(r'[0-9]').hasMatch(originalLetter) && letterToNumber.containsKey(currentInput)) {
        displayCurrentInput = letterToNumber[currentInput]!;
      }
    }
    
    dialogController.text = displayCurrentInput;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        contentPadding: EdgeInsets.all(ResponsiveUtils.padding16),
        title: Text(
          'Enter letter or number for "$cipherLetter"',
          style: TextStyle(fontSize: ResponsiveUtils.fontSize18),
        ),
        content: SizedBox(
          width: double.minPositive, // Makes dialog more compact
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Encrypted letter: $cipherLetter',
                style: TextStyle(
                  fontSize: ResponsiveUtils.fontSize14,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: ResponsiveUtils.spacing4 * 2), // ~8px
              Container(
                constraints: BoxConstraints(
                  maxWidth: ResponsiveUtils.spacing4 * 20, // ~68px
                ),
                child: TextField(
                  controller: dialogController,
                  decoration: InputDecoration(
                    labelText: 'Letter or number',
                    labelStyle: TextStyle(fontSize: ResponsiveUtils.fontSize12),
                    border: const OutlineInputBorder(),
                    counterText: '',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: ResponsiveUtils.padding8,
                      vertical: ResponsiveUtils.padding8,
                    ),
                  ),
                  maxLength: 1,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: ResponsiveUtils.fontSize16,
                    fontWeight: FontWeight.bold,
                  ),
                  onSubmitted: (value) {
                    _updateLetterMapping(cipherLetter, value);
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton(
                onPressed: () {
                  _updateLetterMapping(cipherLetter, '');
                  Navigator.of(context).pop();
                },
                child: Text(
                  'Clear',
                  style: TextStyle(fontSize: ResponsiveUtils.fontSize12),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Cancel',
                  style: TextStyle(fontSize: ResponsiveUtils.fontSize12),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  _updateLetterMapping(cipherLetter, dialogController.text);
                  Navigator.of(context).pop();
                },
                child: Text(
                  'OK',
                  style: TextStyle(fontSize: ResponsiveUtils.fontSize12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _updateLetterMapping(String cipherLetter, String userInput) {
    setState(() {
      if (userInput.isEmpty) {
        _currentPuzzle.userSolution.remove(cipherLetter);
      } else {
        final input = userInput.toUpperCase();
        // Accept letters (A-Z), numbers (0-9), and apostrophes (')
        if (RegExp(r"[A-Z0-9']").hasMatch(input)) {
          // If user entered a number, convert it to corresponding letter for internal storage
          String letterForStorage = input;
          if (RegExp(r'[0-9]').hasMatch(input)) {
            final numberToLetter = {
              '0': 'A', '1': 'B', '2': 'C', '3': 'D', '4': 'E',
              '5': 'F', '6': 'G', '7': 'H', '8': 'I', '9': 'J'
            };
            letterForStorage = numberToLetter[input]!;
          }
          _currentPuzzle.userSolution[cipherLetter] = letterForStorage;
        }
      }
    });
    _checkSolution();
  }

  Widget _buildTitleSection() {
    return Card(
      elevation: 2,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade800, Colors.green.shade600],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              widget.category ?? 'Famous Quotes',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: _getDifficultyColor(widget.difficulty ?? 'Medium'),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                widget.difficulty?.toUpperCase() ?? 'MEDIUM',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Calculate the number of letters that have been correctly solved
  int _calculateSolvedLetters() {
    int solved = 0;
    for (int i = 0; i < _currentPuzzle.encryptedText.length; i++) {
      final encryptedChar = _currentPuzzle.encryptedText[i];
      
      // Skip non-letter characters
      if (!RegExp(r'[A-Z]').hasMatch(encryptedChar)) {
        continue;
      }
      
      final originalChar = _getOriginalLetter(encryptedChar);
      
      // Check if this letter is revealed by hint
      if (_currentPuzzle.revealedLetters.contains(originalChar)) {
        solved++;
        continue;
      }
      
      // Check if user has correctly entered this letter
      final userInput = _currentPuzzle.userSolution[encryptedChar];
      if (userInput != null && userInput == originalChar) {
        solved++;
      }
    }
    return solved;
  }

  /// Calculate the total number of letters in the puzzle (excluding punctuation)
  int _calculateTotalLetters() {
    return _currentPuzzle.encryptedText
        .split('')
        .where((char) => RegExp(r'[A-Z]').hasMatch(char))
        .length;
  }

  Widget _buildProgressSection(int solvedLetters, int totalLetters) {
    final progress = totalLetters > 0 ? solvedLetters / totalLetters : 0.0;
    
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Progress',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '$solvedLetters/$totalLetters letters solved',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 12,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(
                  progress < 0.3 ? Colors.green.shade300 :
                  progress < 0.7 ? Colors.green.shade500 :
                  Colors.green.shade700,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${(progress * 100).toStringAsFixed(0)}% Complete',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPuzzleDisplay() {
    return Card(
      elevation: 3,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.grey[50],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.psychology, color: Colors.indigo.shade600),
                const SizedBox(width: 8),
                Text(
                  'Decode the Quote',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildCryptogramDisplay(),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.edit, color: Colors.green.shade600),
                const SizedBox(width: 8),
                Text(
                  'Your Solution',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Solution is now integrated into the cryptogram display above
          ],
        ),
      ),
    );
  }

  Widget _buildActionsSection(UserProvider userProvider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: ResponsiveUtils.containerHeight56 - ResponsiveUtils.spacing4, // ~46px instead of 50px
          child: ElevatedButton.icon(
            onPressed: _useHintCoin,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius20 + ResponsiveUtils.spacing4), // ~19px
              ),
              elevation: 3,
            ),
            icon: Icon(Icons.lightbulb, size: ResponsiveUtils.iconSize20),
            label: Text(
              'Reveal Letter (1 coin)',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: ResponsiveUtils.fontSize12,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Helper class for achievement data
class Achievement {
  final String title;
  final String assetPath;
  final String message;

  const Achievement(this.title, this.assetPath, this.message);
}