import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'puzzle_screen.dart';
import 'challenge_screen.dart';
import 'package:cryptogram_app/widgets/quote_of_the_day_widget.dart';
import 'package:cryptogram_app/utils/responsive_utils.dart';

class PuzzleSelectionScreen extends StatefulWidget {
  const PuzzleSelectionScreen({super.key});

  @override
  State<PuzzleSelectionScreen> createState() => _PuzzleSelectionScreenState();
}

class _PuzzleSelectionScreenState extends State<PuzzleSelectionScreen> {
  String _selectedDifficulty = 'Medium';

  @override
  Widget build(BuildContext context) {
    // Initialize ResponsiveUtils
    ResponsiveUtils.init(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Puzzle'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: ResponsiveUtils.paddingAll16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header section
            Container(
              width: double.infinity,
              alignment: Alignment.center,
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: ResponsiveUtils.paddingAll20,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                    Icon(
                      Icons.psychology,
                      size: ResponsiveUtils.scale(48),
                      color: Colors.green,
                    ),
                    SizedBox(height: ResponsiveUtils.scale(12)),
                    Text(
                      'Cryptogram Puzzles',
                      style: TextStyle(
                        fontSize: ResponsiveUtils.scale(24),
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: ResponsiveUtils.scale(8)),
                    Text(
                      'Decode messages about Foundational Black Americans',
                      style: TextStyle(
                        fontSize: ResponsiveUtils.scale(16),
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            ),

            SizedBox(height: ResponsiveUtils.scale(24)),

            // Quote of the Day
            const QuoteOfTheDayWidget(
              showAuthor: true,
              showBiography: true,
              showEra: true,
            ),

            SizedBox(height: ResponsiveUtils.scale(24)),

            // Difficulty selection
            Text(
              'Select Difficulty:',
              style: TextStyle(
                fontSize: ResponsiveUtils.scale(18),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: ResponsiveUtils.scale(12)),
            _buildDifficultySelection(),

            const SizedBox(height: 24),

            // Quick start options
            const Text(
              'Quick Start:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildQuickStartCard(
                    'Random Puzzle',
                    'Get a surprise puzzle',
                    Icons.shuffle,
                    Colors.green,
                    () => _startRandomPuzzle(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickStartCard(
                    'Daily Challenge',
                    'Today\'s special puzzle',
                    Icons.today,
                    Colors.green.shade600,
                    () => _startDailyChallenge(),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Category selection
            Text(
              'Browse by Category:',
              style: TextStyle(
                fontSize: ResponsiveUtils.scale(18),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: ResponsiveUtils.scale(12)),
            _buildCategoryGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildDifficultySelection() {
    return Row(
      children: [
        Expanded(child: _buildDifficultyCard('Easy', Colors.green.shade400)),
        const SizedBox(width: 8),
        Expanded(child: _buildDifficultyCard('Medium', Colors.green.shade600)),
        const SizedBox(width: 8),
        Expanded(child: _buildDifficultyCard('Hard', Colors.green.shade800)),
      ],
    );
  }

  Widget _buildDifficultyCard(String difficulty, Color color) {
    final isSelected = _selectedDifficulty == difficulty;
    
    return GestureDetector(
      onTap: () => setState(() => _selectedDifficulty = difficulty),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.1) : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              _getDifficultyIcon(difficulty),
              color: isSelected ? color : Colors.grey[400],
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              difficulty,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? color : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _getDifficultyDescription(difficulty),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  IconData _getDifficultyIcon(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return Icons.sentiment_satisfied;
      case 'Medium':
        return Icons.sentiment_neutral;
      case 'Hard':
        return Icons.sentiment_very_dissatisfied;
      default:
        return Icons.help;
    }
  }

  String _getDifficultyDescription(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return 'Some letters revealed';
      case 'Medium':
        return 'Standard puzzle';
      case 'Hard':
        return 'No hints given';
      default:
        return '';
    }
  }

  Widget _buildQuickStartCard(String title, String description, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: LinearGradient(
              colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0.05)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryGrid() {
    // Original four puzzle categories with appropriate icons and colors
    final categories = [
      {'name': 'Famous Quotes', 'icon': Icons.format_quote, 'color': Colors.green.shade400},
      {'name': 'Who Am I', 'icon': Icons.person, 'color': Colors.green.shade500},
      {'name': 'Inventions', 'icon': Icons.lightbulb, 'color': Colors.green.shade600},
      {'name': 'Historical Facts', 'icon': Icons.history, 'color': Colors.green.shade700},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: ResponsiveUtils.scale(8),
        mainAxisSpacing: ResponsiveUtils.scale(8),
        childAspectRatio: 1.3, // Increased ratio to reduce height
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        
        return GestureDetector(
          onTap: () => _startCategoryPuzzle(category['name'] as String),
          child: Card(
            elevation: 2,
            child: Container(
              padding: ResponsiveUtils.paddingAll12,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: LinearGradient(
                  colors: [
                    (category['color'] as Color).withValues(alpha: 0.1),
                    (category['color'] as Color).withValues(alpha: 0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    category['icon'] as IconData,
                    size: ResponsiveUtils.scale(32), // Increased from 28 to 32 (4px larger)
                    color: category['color'] as Color,
                  ),
                  SizedBox(height: ResponsiveUtils.scale(8)),
                  Text(
                    category['name'] as String,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: ResponsiveUtils.scale(16), // Increased from 12 to 16 (4px larger)
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _startRandomPuzzle() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PuzzleScreen(difficulty: _selectedDifficulty),
      ),
    );
  }

  void _startDailyChallenge() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ChallengeScreen(),
      ),
    );
  }

  void _startCategoryPuzzle(String category) {
    // Debug output to verify this method is being called correctly
    if (kDebugMode) {
      debugPrint('📝 Starting category puzzle: $category with difficulty: $_selectedDifficulty');
    }
    
    // Navigate to puzzle screen with the selected category
    // The PuzzleScreen will generate a quote puzzle from the category
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PuzzleScreen(
          difficulty: _selectedDifficulty,
          category: category,
        ),
      ),
    );
  }
}
