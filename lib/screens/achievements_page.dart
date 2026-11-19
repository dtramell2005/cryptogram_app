import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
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
}

class AchievementsPage extends StatefulWidget {
  const AchievementsPage({super.key});

  @override
  State<AchievementsPage> createState() => _AchievementsPageState();
}

class _AchievementsPageState extends State<AchievementsPage> {
  bool _showConfetti = false;
  String? _currentAchievementAsset;
  String? _currentAchievementText;
  bool _isConfettiPlaying = false;

  @override
  Widget build(BuildContext context) {
    final puzzleService = Provider.of<AchievementService>(context);
    final solvedCount = puzzleService.solvedPuzzles;

    // Check for achievements when solved count changes
    if (solvedCount > 0) {
      _checkAchievements(solvedCount);
    }

    final hasAnyAchievements = solvedCount >= 50; // Minimum for first achievement

    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements'),
        backgroundColor: Colors.green[900],
        actions: [
          // Debug button for testing (remove in production)
          if (const bool.fromEnvironment('DEBUG_MODE', defaultValue: true))
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                Provider.of<AchievementService>(context, listen: false)
                    .incrementSolvedPuzzles();
              },
              tooltip: 'Add puzzle for testing',
            ),
        ],
      ),
      body: Stack(
        children: [
          if (!hasAnyAchievements)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/medals/bronzeMedal.svg',
                    width: 100,
                    height: 100,
                    colorFilter: const ColorFilter.mode(
                      Colors.grey,
                      BlendMode.saturation,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'No Achievements Yet',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      'Complete more puzzles to unlock achievements! '
                      'Your first Bronze Medal unlocks at 50 puzzles solved.\n\n'
                      'You currently have $solvedCount puzzles solved. '
                      'Keep going - you need ${50 - solvedCount} more!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                _buildAchievementCard(
                  'Bronze Medal',
                  'Solve 50 puzzles',
                  'assets/medals/bronzeMedal.svg',
                  isUnlocked: solvedCount >= 50,
                ),
                _buildAchievementCard(
                  'Silver Medal',
                  'Solve 100 puzzles',
                  'assets/medals/silverMedal.svg',
                  isUnlocked: solvedCount >= 100,
                ),
                _buildAchievementCard(
                  'Gold Medal',
                  'Solve 200 puzzles',
                  'assets/medals/goldMedal.svg',
                  isUnlocked: solvedCount >= 200,
                ),
                _buildAchievementCard(
                  'Bronze Cup',
                  'Solve 300 puzzles',
                  'assets/cups/bronzeCup.svg',
                  isUnlocked: solvedCount >= 300,
                ),
                _buildAchievementCard(
                  'Silver Cup',
                  'Solve 400 puzzles',
                  'assets/cups/silverCup.svg',
                  isUnlocked: solvedCount >= 400,
                ),
                _buildAchievementCard(
                  'Gold Cup',
                  'Solve 600 puzzles',
                  'assets/cups/goldCup.svg',
                  isUnlocked: solvedCount >= 600,
                ),
                _buildAchievementCard(
                  'Platinum Cup',
                  'Solve 800 puzzles',
                  'assets/cups/platinumCup.svg',
                  isUnlocked: solvedCount >= 800,
                ),
                _buildAchievementCard(
                  'Diamond Cup',
                  'Solve 1000 puzzles',
                  'assets/cups/diamondCup.svg',
                  isUnlocked: solvedCount >= 1000,
                ),
              ],
            ),

          // Confetti overlay
          if (_showConfetti)
            IgnorePointer(
              child: Center(
                child: Lottie.asset(
                  'assets/animations/confetti.json',
                  width: MediaQuery.of(context).size.width,
                  repeat: false,
                  onLoaded: (composition) {
                    setState(() => _isConfettiPlaying = true);
                    Future.delayed(composition.duration, () {
                      if (mounted) {
                        setState(() {
                          _showConfetti = false;
                          _isConfettiPlaying = false;
                        });
                      }
                    });
                  },
                ),
              ),
            ),

          // Achievement popup
          if (_currentAchievementAsset != null && !_isConfettiPlaying)
            Center(
              child: AlertDialog(
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      _currentAchievementAsset!,
                      width: 128,
                      height: 128,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _currentAchievementText!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 18),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _currentAchievementAsset = null;
                        _currentAchievementText = null;
                      });
                    },
                    child: const Text('OK'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _checkAchievements(int solvedCount) {
    String? assetPath;
    String? achievementText;

    if (solvedCount == 50) {
      assetPath = 'assets/medals/bronzeMedal.svg';
      achievementText = 'Congratulations! You earned a Bronze Medal!';
    } else if (solvedCount == 100) {
      assetPath = 'assets/medals/silverMedal.svg';
      achievementText = 'Amazing! You earned a Silver Medal!';
    } else if (solvedCount == 200) {
      assetPath = 'assets/medals/goldMedal.svg';
      achievementText = 'Incredible! You earned a Gold Medal!';
    } else if (solvedCount == 300) {
      assetPath = 'assets/cups/bronzeCup.svg';
      achievementText = 'Fantastic! You earned a Bronze Cup!';
    } else if (solvedCount == 400) {
      assetPath = 'assets/cups/silverCup.svg';
      achievementText = 'Outstanding! You earned a Silver Cup!';
    } else if (solvedCount == 600) {
      assetPath = 'assets/cups/goldCup.svg';
      achievementText = 'Legendary! You earned a Gold Cup!';
    } else if (solvedCount == 800) {
      assetPath = 'assets/cups/platinumCup.svg';
      achievementText = 'Masterful! You earned a Platinum Cup!';
    } else if (solvedCount == 1000) {
      assetPath = 'assets/cups/diamondCup.svg';
      achievementText = 'Unstoppable! You earned a Diamond Cup!';
    }

    if (assetPath != null && !_isConfettiPlaying) {
      setState(() {
        _showConfetti = true;
        _currentAchievementAsset = assetPath;
        _currentAchievementText = achievementText;
      });
    }
  }

  Widget _buildAchievementCard(String title, String description, String assetPath,
      {required bool isUnlocked}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      color: isUnlocked ? Colors.green[50] : Colors.grey[200],
      child: InkWell(
        onTap: () => _onAchievementTap(title, description, isUnlocked),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              SvgPicture.asset(
                assetPath,
                width: 64,
                height: 64,
                colorFilter: isUnlocked
                    ? null
                    : const ColorFilter.mode(Colors.grey, BlendMode.saturation),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                        color: isUnlocked ? Colors.green[900] : Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        color: isUnlocked ? Colors.black87 : Colors.grey,
                      ),
                    ),
                    if (!isUnlocked) const SizedBox(height: 4),
                    if (!isUnlocked)
                      Text(
                        'Locked - Tap for details',
                        style: TextStyle(
                          color: Colors.green[700],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onAchievementTap(String title, String description, bool isUnlocked) {
    final puzzleService = Provider.of<AchievementService>(context, listen: false);
    final solvedCount = puzzleService.solvedPuzzles;
    
    if (isUnlocked) {
      // Show celebration message for unlocked achievements
      _showAchievementDialog(
        title: 'Achievement Unlocked! 🎉',
        message: 'Congratulations! You have earned the $title by completing the challenge: $description',
        isSuccess: true,
      );
    } else {
      // Show encouraging message for locked achievements
      int requiredPuzzles = _getRequiredPuzzles(title);
      int remaining = requiredPuzzles - solvedCount;
      
      _showAchievementDialog(
        title: 'Keep Going! 💪',
        message: 'You need to $description to unlock this achievement.\n\n'
                'Current progress: $solvedCount puzzles solved\n'
                'You need $remaining more puzzles!\n\n'
                'Keep solving puzzles and celebrating Foundational Black Americans to unlock this achievement!',
        isSuccess: false,
      );
    }
  }

  int _getRequiredPuzzles(String title) {
    switch (title) {
      case 'Bronze Medal': return 50;
      case 'Silver Medal': return 100;
      case 'Gold Medal': return 200;
      case 'Bronze Cup': return 300;
      case 'Silver Cup': return 400;
      case 'Gold Cup': return 600;
      case 'Platinum Cup': return 800;
      case 'Diamond Cup': return 1000;
      default: return 0;
    }
  }

  void _showAchievementDialog({
    required String title,
    required String message,
    required bool isSuccess,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            title,
            style: TextStyle(
              color: isSuccess ? Colors.green[800] : Colors.orange[800],
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            message,
            style: const TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                isSuccess ? 'Awesome!' : 'Got it!',
                style: TextStyle(
                  color: isSuccess ? Colors.green[800] : Colors.orange[800],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}