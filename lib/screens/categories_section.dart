import 'package:flutter/material.dart';

class CategoriesSection extends StatelessWidget {
  const CategoriesSection({super.key});

  @override
  Widget build(BuildContext context) {
    // Original four puzzle categories with appropriate colors

    return const RepaintBoundary(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 8, top: 8),
              child: Text(
                'Categories',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 8),
            _CategoryCards(),
          ],
        ),
      ),
    );
  }
}

class _CategoryCards extends StatelessWidget {
  const _CategoryCards();

  @override
  Widget build(BuildContext context) {
    final categories = [
      {'title': 'Famous Quotes', 'color': Colors.green.shade400},
      {'title': 'Who Am I', 'color': Colors.green.shade500},
      {'title': 'Inventions', 'color': Colors.green.shade600},
      {'title': 'Historical Facts', 'color': Colors.green.shade700},
    ];

    return Column(
      children: [
        for (final category in categories)
          _CategoryCard(
            title: category['title'] as String,
            accentColor: category['color'] as Color,
          ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String title;
  final Color accentColor;

  const _CategoryCard({
    required this.title,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Card(
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: accentColor, width: 4)),
          ),
          child: ListTile(
            title: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: Text(
              'play',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: accentColor,
              ),
            ),
            onTap: () {
              debugPrint('🎯 CategoriesSection: Tapping on category "$title"');
              debugPrint('🎯 CategoriesSection: About to navigate to /puzzle');
              debugPrint('🎯 CategoriesSection: Arguments = {category: $title, difficulty: Medium}');

              try {
                Navigator.pushNamed(
                  context,
                  '/puzzle',
                  arguments: {
                    'category': title,
                    'difficulty': 'Medium',
                  },
                );
                debugPrint('🎯 CategoriesSection: Navigation call completed');
              } catch (e) {
                debugPrint('🎯 CategoriesSection: Navigation failed with error: $e');
              }
            },
          ),
        ),
      ),
    );
  }
}