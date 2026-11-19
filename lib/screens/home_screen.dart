import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cryptogram_app/core/provider/user_provider.dart';
import 'package:cryptogram_app/core/data/user.dart';
import 'package:cryptogram_app/screens/categories_section.dart';
import 'package:cryptogram_app/screens/challenge_screen.dart';
import 'package:cryptogram_app/widgets/quote_of_the_day_widget.dart';
import 'package:cryptogram_app/utils/responsive_utils.dart';
import 'package:cryptogram_app/screens/puzzle_screen.dart';

// Helper method for Challenge Your Mind card
Widget _buildChallengeYourMindCard(BuildContext context) {
  return RepaintBoundary(
    child: Card(
      color: Colors.green[900], // Green background
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Challenge Your Mind',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Start a new cryptogram puzzle and challenge yourself!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            _StartPuzzleButton(),
          ],
        ),
      ),
    ),
  );
}

class _StartPuzzleButton extends StatelessWidget {
  const _StartPuzzleButton();

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const PuzzleScreen(difficulty: 'Medium'),
          ),
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.green,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
      child: const Text('Start a Puzzle'),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // User Greeting
            const Padding(
              padding: EdgeInsets.only(top: 20, bottom: 10),
              child: Text(
                'Welcome to Cryptogram!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
            _buildDailyChallenge(context),
            _buildChallengeYourMindCard(context),
            // Quote of the Day Widget
            const QuoteOfTheDayWidget(
              showAuthor: true,
              showBiography: true,
              showEra: true,
            ),
            // Categories Section Widget
            const RepaintBoundary(child: CategoriesSection()),
            // Bottom Navigation Bar
            const RepaintBoundary(child: _BottomNavBar()),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyChallenge(BuildContext context) {
    return RepaintBoundary(
      child: Card(
        color: Colors.green[900], // Green background
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Daily Challenge',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Solve today\'s special cryptogram puzzle and test your skills!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              _StartChallengeButton(),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.green[900], // Consistent green
      title: Builder(
        builder: (context) {
          ResponsiveUtils.init(context);
          return const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'CRYPTOGRAM: THE FBA EDITION',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              SizedBox(height: 4),
              Text(
                'Decode quotes, inventions, and historical facts from Foundational Black Americans',
                style: TextStyle(
                  fontSize: 10,
                  color: Color.fromRGBO(255, 255, 255, 0.7),
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
                textAlign: TextAlign.center,
              ),
            ],
          );
        },
      ),
      centerTitle: true,
    );
  }
}

class _StartChallengeButton extends StatelessWidget {
  const _StartChallengeButton();

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ChallengeScreen(),
          ),
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.green,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
      child: const Text('Start Challenge'),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar();

  @override
  Widget build(BuildContext context) {
    final currentUser = Provider.of<UserProvider>(context).currentUser;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green[900], // Green background
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _NavItem(icon: Icons.home, label: 'Home', routeName: '/home'),
          _NavItem(icon: Icons.extension, label: 'Puzzles', routeName: '/puzzles'),
          _ProfileNavItem(currentUser: currentUser),
          _NavItem(icon: Icons.school, label: 'Learn', routeName: '/learn'),
          _NavItem(icon: Icons.emoji_events, label: 'Achievements', routeName: '/achievements'),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String routeName;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.routeName,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: GestureDetector(
        onTap: () {
          Navigator.pushNamed(context, routeName);
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileNavItem extends StatelessWidget {
  final User? currentUser;

  const _ProfileNavItem({this.currentUser});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: GestureDetector(
        onTap: () {
          final user = Provider.of<UserProvider>(context, listen: false).currentUser;
          if (user != null) {
            Navigator.pushNamed(context, '/profile');
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Please register or login first')),
            );
          }
        },
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person, color: Colors.white, size: 24),
            SizedBox(height: 4),
            Text(
              'Profile',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}