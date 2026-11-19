import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cryptogram_app/services/challenge_service.dart';
import 'package:cryptogram_app/services/puzzle_service.dart';
import 'package:cryptogram_app/services/achievement_service.dart';
import 'package:cryptogram_app/core/provider/user_provider.dart';
import 'package:cryptogram_app/screens/puzzle_screen.dart';
import 'package:cryptogram_app/utils/responsive_utils.dart';

class ChallengeScreen extends StatefulWidget {
  const ChallengeScreen({super.key});

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen> {
  final ChallengeService _challengeService = ChallengeService();
  final AchievementService _achievementService = AchievementService();
  
  Timer? _timer;
  Duration? _remainingTime;
  Duration? _cooldownTime;
  bool _canStartChallenge = false;
  bool _hasActiveChallenge = false;
  CryptogramPuzzle? _currentPuzzle;
  String _userInput = '';
  int _currentCoinCount = 0;
  bool _isInitialized = false;
  
  @override
  void initState() {
    super.initState();
    _checkChallengeStatus();
    _startStatusTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      ResponsiveUtils.init(context);
      _loadCoinCount();
      _isInitialized = true;
    }
  }
  
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
  
  void _startStatusTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateChallengeStatus();
    });
  }
  
  Future<void> _loadCoinCount() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    setState(() {
      _currentCoinCount = userProvider.currentUser?.hintCoins ?? 0;
    });
  }
  
  Future<void> _checkChallengeStatus() async {
    final canStart = await _challengeService.canStartChallenge();
    final hasActive = await _challengeService.hasActiveChallenge();
    final cooldown = await _challengeService.getTimeUntilNextChallenge();
    final remaining = await _challengeService.getRemainingChallengeTime();
    
    setState(() {
      _canStartChallenge = canStart;
      _hasActiveChallenge = hasActive;
      _cooldownTime = cooldown;
      _remainingTime = remaining;
    });
  }
  
  Future<void> _updateChallengeStatus() async {
    final remaining = await _challengeService.getRemainingChallengeTime();
    final cooldown = await _challengeService.getTimeUntilNextChallenge();
    final canStart = await _challengeService.canStartChallenge();
    final hasActive = await _challengeService.hasActiveChallenge();
    
    setState(() {
      _remainingTime = remaining;
      _cooldownTime = cooldown;
      _canStartChallenge = canStart;
      _hasActiveChallenge = hasActive;
    });
    
    // If challenge time expired, reset the challenge
    if (_hasActiveChallenge && (_remainingTime == null || _remainingTime! <= Duration.zero)) {
      await _challengeService.failChallenge();
      setState(() {
        _currentPuzzle = null;
        _userInput = '';
        _hasActiveChallenge = false;
      });
      await _checkChallengeStatus();
    }
  }
  
  Future<void> _startChallenge() async {
    try {
      final puzzle = await _challengeService.startChallenge();
      
      // Navigate to PuzzleScreen in challenge mode
      if (mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PuzzleScreen(
              puzzleData: PuzzleData(
                id: 'challenge-${DateTime.now().millisecondsSinceEpoch}',
                category: puzzle.category ?? 'Daily Challenge',
                originalText: puzzle.originalText,
                author: puzzle.author ?? 'Unknown',
                difficulty: 'Hard', // Challenges are always hard
                historicalContext: puzzle.historicalContext ?? 'Daily challenge puzzle',
              ),
              isChallenge: true,
            ),
          ),
        );
        
        // When returning from puzzle, refresh challenge status
        await _checkChallengeStatus();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error starting challenge: $e')),
        );
      }
    }
  }
  
  Future<void> _submitSolution() async {
    if (_currentPuzzle == null) return;
    
    final solution = _userInput.trim().toLowerCase();
    final correctSolution = _currentPuzzle!.originalText.toLowerCase();
    
    if (solution == correctSolution) {
      // Get UserProvider reference before any async operations
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      
      // Challenge completed successfully!
      await _challengeService.completeChallenge();
      
      // Award 5 hint coins through UserProvider
      await userProvider.addHintCoins(5);
      
      debugPrint('🎉 Challenge completed! Awarded 5 hint coins. Total: ${userProvider.currentUser?.hintCoins ?? 0}');
      
      // Update achievements
      await _achievementService.incrementSolvedPuzzles();
      
      setState(() {
        _currentPuzzle = null;
        _userInput = '';
        _hasActiveChallenge = false;
        _currentCoinCount = userProvider.currentUser?.hintCoins ?? 0;
      });
      
      await _checkChallengeStatus();
      
      if (mounted) {
        _showSuccessDialog();
      }
    } else {
      // Wrong answer
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Incorrect solution. Keep trying!'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }
  
  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Challenge Complete!'),
        content: const Text('Congratulations! You\'ve earned 5 hint coins and completed the daily challenge!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Awesome!'),
          ),
        ],
      ),
    );
  }
  
  Future<void> _quitChallenge() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quit Challenge'),
        content: const Text('Are you sure you want to quit? This will start a 24-hour cooldown.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Quit'),
          ),
        ],
      ),
    );
    
    if (result == true) {
      await _challengeService.failChallenge();
      setState(() {
        _currentPuzzle = null;
        _userInput = '';
        _hasActiveChallenge = false;
      });
      await _checkChallengeStatus();
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Challenge'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: EdgeInsets.all(ResponsiveUtils.padding16),
            child: Row(
              children: [
                Icon(Icons.monetization_on, color: Colors.amber, size: ResponsiveUtils.iconSize24),
                SizedBox(width: ResponsiveUtils.spacing8),
                Text(
                  '$_currentCoinCount',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.fontSize16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }
  
  Widget _buildBody() {
    if (_hasActiveChallenge && _currentPuzzle != null) {
      return _buildActiveChallenge();
    } else if (_canStartChallenge) {
      return _buildStartChallenge();
    } else {
      return _buildCooldown();
    }
  }
  
  Widget _buildActiveChallenge() {
    return Padding(
      padding: EdgeInsets.all(ResponsiveUtils.padding16),
      child: Column(
        children: [
          // Timer display
          Container(
            padding: EdgeInsets.all(ResponsiveUtils.padding16),
            decoration: BoxDecoration(
              color: Colors.red.shade100,
              borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius12),
              border: Border.all(color: Colors.red.shade300),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.timer, color: Colors.red, size: ResponsiveUtils.iconSize24),
                SizedBox(width: ResponsiveUtils.spacing12),
                Text(
                  'Time Remaining: ${_remainingTime != null ? ChallengeService.formatDuration(_remainingTime!) : "00:00"}',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.fontSize18,
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade700,
                  ),
                ),
              ],
            ),
          ),
          
          SizedBox(height: ResponsiveUtils.spacing24),
          
          // Puzzle display
          Container(
            padding: EdgeInsets.all(ResponsiveUtils.padding16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Solve this cryptogram:',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.fontSize16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: ResponsiveUtils.spacing12),
                Text(
                  _currentPuzzle!.encryptedText,
                  style: TextStyle(
                    fontSize: ResponsiveUtils.fontSize18,
                    fontFamily: 'Courier',
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: ResponsiveUtils.spacing12),
                if (_currentPuzzle!.hints.isNotEmpty)
                  Text(
                    'Hint: ${_currentPuzzle!.hints.first}',
                    style: TextStyle(
                      fontSize: ResponsiveUtils.fontSize14,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey.shade600,
                    ),
                  ),
              ],
            ),
          ),
          
          SizedBox(height: ResponsiveUtils.spacing24),
          
          // Input field
          TextField(
            onChanged: (value) => setState(() => _userInput = value),
            decoration: InputDecoration(
              labelText: 'Your Solution',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius12),
              ),
              hintText: 'Enter the decoded message',
            ),
            style: TextStyle(fontSize: ResponsiveUtils.fontSize16),
            maxLines: 3,
          ),
          
          SizedBox(height: ResponsiveUtils.spacing24),
          
          // Action buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _userInput.trim().isNotEmpty ? _submitSolution : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: ResponsiveUtils.padding16),
                  ),
                  child: Text(
                    'Submit Solution',
                    style: TextStyle(fontSize: ResponsiveUtils.fontSize16),
                  ),
                ),
              ),
              SizedBox(width: ResponsiveUtils.spacing12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _quitChallenge,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: ResponsiveUtils.padding16),
                  ),
                  child: Text(
                    'Quit Challenge',
                    style: TextStyle(fontSize: ResponsiveUtils.fontSize16),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildStartChallenge() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(ResponsiveUtils.padding16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.padding24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.purple, Colors.deepPurple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius16),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.emoji_events,
                    size: ResponsiveUtils.iconSize32 * 2,
                    color: Colors.amber,
                  ),
                  SizedBox(height: ResponsiveUtils.spacing16),
                  Text(
                    'Daily Challenge',
                    style: TextStyle(
                      fontSize: ResponsiveUtils.fontSize24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: ResponsiveUtils.spacing12),
                  Text(
                    'Solve a hard cryptogram in 30 minutes\nReward: 5 Hint Coins',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: ResponsiveUtils.fontSize16,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            
            SizedBox(height: ResponsiveUtils.spacing32),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _startChallenge,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(vertical: ResponsiveUtils.padding20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius12),
                  ),
                ),
                child: Text(
                  'Start Challenge',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.fontSize18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildCooldown() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(ResponsiveUtils.padding16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.schedule,
              size: ResponsiveUtils.iconSize32 * 3,
              color: Colors.grey,
            ),
            SizedBox(height: ResponsiveUtils.spacing24),
            Text(
              'Challenge on Cooldown',
              style: TextStyle(
                fontSize: ResponsiveUtils.fontSize24,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
            SizedBox(height: ResponsiveUtils.spacing16),
            if (_cooldownTime != null)
              Text(
                'Next challenge available in:\n${ChallengeService.formatDuration(_cooldownTime!)}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: ResponsiveUtils.fontSize18,
                  color: Colors.grey.shade600,
                ),
              ),
            SizedBox(height: ResponsiveUtils.spacing24),
            Text(
              'Come back later to take on the next daily challenge!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: ResponsiveUtils.fontSize16,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
