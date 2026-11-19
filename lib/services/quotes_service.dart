import 'dart:math';
import 'all_quotes.dart';

class Quote {
  final String text;
  final String author;
  final String category;
  final String era;
  final String biography;

  const Quote({
    required this.text,
    required this.author,
    required this.category,
    required this.era,
    required this.biography,
  });
}

class QuotesService {
  static final QuotesService _instance = QuotesService._internal();
  factory QuotesService() => _instance;
  QuotesService._internal();

  final Random _random = Random();

  // Use allQuotes from all_quotes.dart for all logic
  List<Quote> getAllQuotes() => List.from(allQuotes);

  Quote getRandomQuote() {
    return allQuotes[_random.nextInt(allQuotes.length)];
  }

  List<Quote> getQuotesByCategory(String category) {
    return allQuotes.where((quote) =>
      quote.category.toLowerCase() == category.toLowerCase()
    ).toList();
  }

  List<Quote> getQuotesByAuthor(String author) {
    return allQuotes.where((quote) =>
      quote.author.toLowerCase().contains(author.toLowerCase())
    ).toList();
  }

  Quote getRandomQuoteByCategory(String category) {
    final categoryQuotes = getQuotesByCategory(category);
    if (categoryQuotes.isEmpty) return getRandomQuote();
    return categoryQuotes[_random.nextInt(categoryQuotes.length)];
  }

  List<String> getCategories() {
    final categories = allQuotes.map((quote) => quote.category).toSet().toList();
    categories.sort();
    return categories;
  }

  List<String> getAuthors() {
    final authors = allQuotes.map((quote) => quote.author).toSet().toList();
    authors.sort();
    return authors;
  }

  Quote getQuoteByDifficulty(String difficulty) {
    List<Quote> filteredQuotes;

    switch (difficulty.toLowerCase()) {
      case 'easy':
        filteredQuotes = allQuotes.where((quote) => quote.text.length < 50).toList();
        break;
      case 'medium':
        filteredQuotes = allQuotes.where((quote) =>
          quote.text.length >= 50 && quote.text.length <= 100
        ).toList();
        break;
      case 'hard':
        filteredQuotes = allQuotes.where((quote) => quote.text.length > 100).toList();
        break;
      default:
        filteredQuotes = allQuotes;
    }

    if (filteredQuotes.isEmpty) filteredQuotes = allQuotes;
    return filteredQuotes[_random.nextInt(filteredQuotes.length)];
  }

  List<Quote> searchQuotes(String searchTerm) {
    return allQuotes.where((quote) =>
      quote.text.toLowerCase().contains(searchTerm.toLowerCase()) ||
      quote.author.toLowerCase().contains(searchTerm.toLowerCase()) ||
      quote.category.toLowerCase().contains(searchTerm.toLowerCase())
    ).toList();
  }

  Quote getQuoteOfTheDay() {
    final daysSinceEpoch = DateTime.now().millisecondsSinceEpoch ~/ (1000 * 60 * 60 * 24);
    final index = daysSinceEpoch % allQuotes.length;
    return allQuotes[index];
  }

  Quote getQuoteByIndex(int index) {
    if (index >= 0 && index < allQuotes.length) {
      return allQuotes[index];
    }
    return allQuotes[0];
  }

  int getTotalQuoteCount() {
    return allQuotes.length;
  }
}
  