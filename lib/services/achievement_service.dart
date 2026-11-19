import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AchievementService extends ChangeNotifier {
  static const String _solvedPuzzlesKey = 'solved_puzzles_count';
  int _solvedPuzzles = 0;

  int get solvedPuzzles => _solvedPuzzles;

  /// Initialize the service by loading saved data
  Future<void> initialize() async {
    await _loadSolvedPuzzles();
  }

  /// Load solved puzzles count from persistent storage
  Future<void> _loadSolvedPuzzles() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _solvedPuzzles = prefs.getInt(_solvedPuzzlesKey) ?? 0;
      notifyListeners();
      debugPrint('📊 Loaded solved puzzles count: $_solvedPuzzles');
    } catch (e) {
      debugPrint('⚠️ Error loading solved puzzles: $e');
      _solvedPuzzles = 0;
    }
  }

  /// Save solved puzzles count to persistent storage
  Future<void> _saveSolvedPuzzles() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_solvedPuzzlesKey, _solvedPuzzles);
      debugPrint('💾 Saved solved puzzles count: $_solvedPuzzles');
    } catch (e) {
      debugPrint('⚠️ Error saving solved puzzles: $e');
    }
  }

  /// Increment solved puzzles count when a puzzle is completed
  Future<void> incrementSolvedPuzzles() async {
    _solvedPuzzles++;
    await _saveSolvedPuzzles();
    notifyListeners();
    debugPrint('🎉 Puzzle completed! Total solved: $_solvedPuzzles');
    
    // Check for achievement milestones
    _checkAchievementMilestones();
  }

  /// Check if user has reached achievement milestones
  void _checkAchievementMilestones() {
    final milestones = [1, 5, 10, 20, 50, 100, 200, 500];
    
    if (milestones.contains(_solvedPuzzles)) {
      debugPrint('🏆 Achievement milestone reached: $_solvedPuzzles puzzles solved!');
      // You could add notification or celebration logic here
    }
  }

  /// Get the required puzzles for a specific achievement
  int getRequiredPuzzlesForAchievement(String achievementType) {
    switch (achievementType) {
      case 'bronzeMedal':
        return 50;
      case 'silverMedal':
        return 100;
      case 'goldMedal':
        return 200;
      case 'bronzeCup':
        return 300;
      case 'silverCup':
        return 400;
      case 'goldCup':
        return 500;
      case 'platinumCup':
        return 750;
      case 'diamondCup':
        return 1000;
      default:
        return 0;
    }
  }

  /// Check if a specific achievement is unlocked
  bool isAchievementUnlocked(String achievementType) {
    final required = getRequiredPuzzlesForAchievement(achievementType);
    return _solvedPuzzles >= required;
  }

  /// Get progress percentage for a specific achievement
  double getAchievementProgress(String achievementType) {
    final required = getRequiredPuzzlesForAchievement(achievementType);
    if (required == 0) return 1.0;
    return (_solvedPuzzles / required).clamp(0.0, 1.0);
  }

  /// Reset solved puzzles count (for testing purposes)
  Future<void> resetProgress() async {
    _solvedPuzzles = 0;
    await _saveSolvedPuzzles();
    notifyListeners();
    debugPrint('🔄 Achievement progress reset');
  }
}
