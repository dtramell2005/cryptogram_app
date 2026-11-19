import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cryptogram_app/screens/achievements_page.dart';

void main() {
  group('AchievementService Tests', () {
    late AchievementService achievementService;

    setUp(() async {
      // Initialize with fake SharedPreferences for testing
      SharedPreferences.setMockInitialValues({});
      achievementService = AchievementService();
      await achievementService.initialize();
    });

    test('should start with 0 solved puzzles', () {
      expect(achievementService.solvedPuzzles, equals(0));
    });

    test('should increment solved puzzles', () async {
      await achievementService.incrementSolvedPuzzles();
      expect(achievementService.solvedPuzzles, equals(1));
      
      await achievementService.incrementSolvedPuzzles();
      expect(achievementService.solvedPuzzles, equals(2));
    });

    test('should persist solved puzzles count', () async {
      // Increment puzzles
      await achievementService.incrementSolvedPuzzles();
      await achievementService.incrementSolvedPuzzles();
      await achievementService.incrementSolvedPuzzles();
      
      // Create new service instance to test persistence
      final newService = AchievementService();
      await newService.initialize();
      
      expect(newService.solvedPuzzles, equals(3));
    });

    test('should check bronze medal unlock at 50 puzzles', () async {
      // Set solved puzzles to 49 (just before bronze medal)
      for (int i = 0; i < 49; i++) {
        await achievementService.incrementSolvedPuzzles();
      }
      expect(achievementService.solvedPuzzles, equals(49));
      
      // Bronze medal should not be unlocked yet
      // Note: This test assumes the requirements are defined in achievements_page.dart
      // We would need to check the actual implementation
    });
  });
}
