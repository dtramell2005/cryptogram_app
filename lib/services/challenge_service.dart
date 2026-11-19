import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cryptogram_app/services/puzzle_service.dart';

class ChallengeService {
  static const String _lastChallengeCompletedKey = 'last_challenge_completed';
  static const String _lastChallengeFailedKey = 'last_challenge_failed';
  static const String _challengeStartTimeKey = 'challenge_start_time';
  static const String _activeChallengeKey = 'active_challenge';
  
  // Challenge time limits
  static const Duration challengeTimeLimit = Duration(minutes: 30);
  static const Duration cooldownAfterSuccess = Duration(hours: 48);
  static const Duration cooldownAfterFailure = Duration(hours: 24);
  
  final PuzzleService _puzzleService = PuzzleService();
  
  // Check if user can start a new challenge
  Future<bool> canStartChallenge() async {
    final prefs = await SharedPreferences.getInstance();
    
    final lastCompleted = prefs.getInt(_lastChallengeCompletedKey);
    final lastFailed = prefs.getInt(_lastChallengeFailedKey);
    final activeChallenge = prefs.getBool(_activeChallengeKey) ?? false;
    
    final now = DateTime.now().millisecondsSinceEpoch;
    
    // If there's an active challenge, check if it has expired
    if (activeChallenge) {
      final startTime = prefs.getInt(_challengeStartTimeKey);
      if (startTime != null) {
        final elapsed = Duration(milliseconds: now - startTime);
        if (elapsed >= challengeTimeLimit) {
          // Challenge has expired - mark as failed
          await _markChallengeFailed();
          return false;
        } else {
          // Challenge is still active
          return false;
        }
      }
    }
    
    // Check cooldown periods
    if (lastCompleted != null) {
      final timeSinceCompletion = Duration(milliseconds: now - lastCompleted);
      if (timeSinceCompletion < cooldownAfterSuccess) {
        return false;
      }
    }
    
    if (lastFailed != null) {
      final timeSinceFailure = Duration(milliseconds: now - lastFailed);
      if (timeSinceFailure < cooldownAfterFailure) {
        return false;
      }
    }
    
    return true;
  }
  
  // Get time remaining until next challenge is available
  Future<Duration?> getTimeUntilNextChallenge() async {
    final prefs = await SharedPreferences.getInstance();
    
    final lastCompleted = prefs.getInt(_lastChallengeCompletedKey);
    final lastFailed = prefs.getInt(_lastChallengeFailedKey);
    final activeChallenge = prefs.getBool(_activeChallengeKey) ?? false;
    
    final now = DateTime.now().millisecondsSinceEpoch;
    
    // If there's an active challenge, return time remaining
    if (activeChallenge) {
      final startTime = prefs.getInt(_challengeStartTimeKey);
      if (startTime != null) {
        final elapsed = Duration(milliseconds: now - startTime);
        if (elapsed < challengeTimeLimit) {
          return challengeTimeLimit - elapsed;
        }
      }
    }
    
    Duration? shortestWait;
    
    // Check completion cooldown
    if (lastCompleted != null) {
      final timeSinceCompletion = Duration(milliseconds: now - lastCompleted);
      if (timeSinceCompletion < cooldownAfterSuccess) {
        final remaining = cooldownAfterSuccess - timeSinceCompletion;
        shortestWait = remaining;
      }
    }
    
    // Check failure cooldown
    if (lastFailed != null) {
      final timeSinceFailure = Duration(milliseconds: now - lastFailed);
      if (timeSinceFailure < cooldownAfterFailure) {
        final remaining = cooldownAfterFailure - timeSinceFailure;
        if (shortestWait == null || remaining < shortestWait) {
          shortestWait = remaining;
        }
      }
    }
    
    return shortestWait;
  }
  
  // Start a new challenge
  Future<CryptogramPuzzle> startChallenge() async {
    if (!await canStartChallenge()) {
      throw Exception('Cannot start challenge at this time');
    }
    
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;
    
    // Mark challenge as active
    await prefs.setBool(_activeChallengeKey, true);
    await prefs.setInt(_challengeStartTimeKey, now);
    
    // Generate a hard puzzle (challenge puzzles are always random)
    final puzzle = _puzzleService.generateQuotePuzzle(difficulty: 'Hard');
    
    return puzzle;
  }
  
  // Complete a challenge successfully
  Future<void> completeChallenge() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;
    
    // Clear active challenge
    await prefs.setBool(_activeChallengeKey, false);
    await prefs.remove(_challengeStartTimeKey);
    
    // Mark completion time
    await prefs.setInt(_lastChallengeCompletedKey, now);
    
    // Clear any previous failure time
    await prefs.remove(_lastChallengeFailedKey);
  }
  
  // Mark challenge as failed (timeout or user quit)
  Future<void> _markChallengeFailed() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;
    
    // Clear active challenge
    await prefs.setBool(_activeChallengeKey, false);
    await prefs.remove(_challengeStartTimeKey);
    
    // Mark failure time
    await prefs.setInt(_lastChallengeFailedKey, now);
  }
  
  // Manually fail a challenge (user quits)
  Future<void> failChallenge() async {
    await _markChallengeFailed();
  }
  
  // Get remaining time for current challenge
  Future<Duration?> getRemainingChallengeTime() async {
    final prefs = await SharedPreferences.getInstance();
    final activeChallenge = prefs.getBool(_activeChallengeKey) ?? false;
    
    if (!activeChallenge) return null;
    
    final startTime = prefs.getInt(_challengeStartTimeKey);
    if (startTime == null) return null;
    
    final now = DateTime.now().millisecondsSinceEpoch;
    final elapsed = Duration(milliseconds: now - startTime);
    
    if (elapsed >= challengeTimeLimit) {
      // Challenge has expired
      await _markChallengeFailed();
      return Duration.zero;
    }
    
    return challengeTimeLimit - elapsed;
  }
  
  // Check if there's an active challenge
  Future<bool> hasActiveChallenge() async {
    final prefs = await SharedPreferences.getInstance();
    final activeChallenge = prefs.getBool(_activeChallengeKey) ?? false;
    
    if (!activeChallenge) return false;
    
    // Check if challenge has expired
    final remaining = await getRemainingChallengeTime();
    return remaining != null && remaining > Duration.zero;
  }
  
  // Format duration for display
  static String formatDuration(Duration duration) {
    if (duration.inHours > 0) {
      final hours = duration.inHours;
      final minutes = duration.inMinutes.remainder(60);
      return '${hours}h ${minutes}m';
    } else {
      final minutes = duration.inMinutes;
      final seconds = duration.inSeconds.remainder(60);
      return '${minutes}m ${seconds}s';
    }
  }
}
