import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cryptogram_app/services/quotes_service.dart';

class QuoteOfTheDayService {
  static const String _lastQuoteIndexKey = 'quote_of_the_day_index';
  static const String _lastQuoteDateKey = 'quote_of_the_day_date';
  static const String _usedQuotesKey = 'used_quotes_indices';
  
  final QuotesService _quotesService = QuotesService();
  
  /// Get the quote of the day for today
  Future<Quote> getQuoteOfTheDay() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _getTodayDateString();
    final lastQuoteDate = prefs.getString(_lastQuoteDateKey);
    
    // If it's a new day, get a new quote
    if (lastQuoteDate != today) {
      final newQuote = await _getNextUnusedQuote();
      await _saveQuoteOfTheDay(newQuote, today);
      return newQuote;
    }
    
    // Return today's quote if it's the same day
    final lastQuoteIndex = prefs.getInt(_lastQuoteIndexKey);
    if (lastQuoteIndex != null) {
      return _quotesService.getQuoteByIndex(lastQuoteIndex);
    }
    
    // Fallback: get a new quote if no saved quote exists
    final newQuote = await _getNextUnusedQuote();
    await _saveQuoteOfTheDay(newQuote, today);
    return newQuote;
  }
  
  /// Get the next unused quote from the available quotes
  Future<Quote> _getNextUnusedQuote() async {
    final prefs = await SharedPreferences.getInstance();
    final allQuotes = _quotesService.getAllQuotes();
    final usedQuotesJson = prefs.getStringList(_usedQuotesKey) ?? [];
    final usedQuoteIndices = usedQuotesJson.map((e) => int.parse(e)).toSet();
    
    // If all quotes have been used, reset the used quotes list
    if (usedQuoteIndices.length >= allQuotes.length) {
      await _resetUsedQuotes();
      return _getRandomQuote(allQuotes, <int>{});
    }
    
    // Find an unused quote
    return _getRandomQuote(allQuotes, usedQuoteIndices);
  }
  
  /// Get a random quote that hasn't been used
  Quote _getRandomQuote(List<Quote> allQuotes, Set<int> usedIndices) {
    final availableIndices = <int>[];
    
    for (int i = 0; i < allQuotes.length; i++) {
      if (!usedIndices.contains(i)) {
        availableIndices.add(i);
      }
    }
    
    if (availableIndices.isEmpty) {
      // Fallback: return first quote if something goes wrong
      return allQuotes.first;
    }
    
    final random = Random();
    final selectedIndex = availableIndices[random.nextInt(availableIndices.length)];
    return allQuotes[selectedIndex];
  }
  
  /// Save the current quote of the day
  Future<void> _saveQuoteOfTheDay(Quote quote, String date) async {
    final prefs = await SharedPreferences.getInstance();
    final allQuotes = _quotesService.getAllQuotes();
    
    // Find the index of this quote
    int quoteIndex = -1;
    for (int i = 0; i < allQuotes.length; i++) {
      if (allQuotes[i].text == quote.text && allQuotes[i].author == quote.author) {
        quoteIndex = i;
        break;
      }
    }
    
    if (quoteIndex != -1) {
      // Save the quote index and date
      await prefs.setInt(_lastQuoteIndexKey, quoteIndex);
      await prefs.setString(_lastQuoteDateKey, date);
      
      // Add this quote to the used quotes list
      final usedQuotesJson = prefs.getStringList(_usedQuotesKey) ?? [];
      if (!usedQuotesJson.contains(quoteIndex.toString())) {
        usedQuotesJson.add(quoteIndex.toString());
        await prefs.setStringList(_usedQuotesKey, usedQuotesJson);
      }
    }
  }
  
  /// Reset the used quotes list when all quotes have been shown
  Future<void> _resetUsedQuotes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_usedQuotesKey);
  }
  
  /// Get today's date as a string (YYYY-MM-DD format)
  String _getTodayDateString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
  
  /// Get statistics about quote usage
  Future<Map<String, int>> getQuoteStats() async {
    final prefs = await SharedPreferences.getInstance();
    final allQuotes = _quotesService.getAllQuotes();
    final usedQuotesJson = prefs.getStringList(_usedQuotesKey) ?? [];
    
    return {
      'total': allQuotes.length,
      'used': usedQuotesJson.length,
      'remaining': allQuotes.length - usedQuotesJson.length,
    };
  }
  
  /// Check if today's quote has been set
  Future<bool> hasTodaysQuote() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _getTodayDateString();
    final lastQuoteDate = prefs.getString(_lastQuoteDateKey);
    return lastQuoteDate == today;
  }
  
  /// Manually advance to next quote (for testing purposes)
  Future<Quote> getNextQuote() async {
    final today = _getTodayDateString();
    final newQuote = await _getNextUnusedQuote();
    await _saveQuoteOfTheDay(newQuote, today);
    return newQuote;
  }
  
  /// Reset all quote data (for testing purposes)
  Future<void> resetAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_lastQuoteIndexKey);
    await prefs.remove(_lastQuoteDateKey);
    await prefs.remove(_usedQuotesKey);
  }
}
