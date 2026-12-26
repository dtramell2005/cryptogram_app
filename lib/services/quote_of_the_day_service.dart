import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cryptogram_app/services/quotes_service.dart';

class QuoteOfTheDayService {
  static const String _lastQuoteIndexKey = 'quote_of_the_day_index';
  static const String _lastQuoteTimestampKey = 'quote_of_the_day_timestamp';
  static const String _legacyLastQuoteDateKey = 'quote_of_the_day_date';
  static const String _usedQuotesKey = 'used_quotes_indices';
  static const Duration _quoteDuration = Duration(hours: 24);
  
  QuoteOfTheDayService({DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final QuotesService _quotesService = QuotesService();
  final DateTime Function() _clock;
  
  /// Get the quote that is current for this 24-hour period.
  Future<Quote> getQuoteOfTheDay() async {
    final prefs = await SharedPreferences.getInstance();
    final now = _clock();
    final lastQuoteTimestamp = prefs.getInt(_lastQuoteTimestampKey);
    final lastQuoteTime = lastQuoteTimestamp == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(lastQuoteTimestamp);
    
    if (lastQuoteTime == null ||
        now.difference(lastQuoteTime) >= _quoteDuration) {
      final newQuote = await _getNextUnusedQuote();
      await _saveQuoteOfTheDay(newQuote, now);
      return newQuote;
    }
    
    final lastQuoteIndex = prefs.getInt(_lastQuoteIndexKey);
    if (lastQuoteIndex != null) {
      return _quotesService.getQuoteByIndex(lastQuoteIndex);
    }
    
    final newQuote = await _getNextUnusedQuote();
    await _saveQuoteOfTheDay(newQuote, now);
    return newQuote;
  }

  /// Get the time remaining before the current quote expires.
  Future<Duration> getTimeUntilNextQuote() async {
    final prefs = await SharedPreferences.getInstance();
    final lastQuoteTimestamp = prefs.getInt(_lastQuoteTimestampKey);
    if (lastQuoteTimestamp == null) return Duration.zero;

    final lastQuoteTime =
        DateTime.fromMillisecondsSinceEpoch(lastQuoteTimestamp);
    final remaining = _quoteDuration - _clock().difference(lastQuoteTime);
    return remaining.isNegative ? Duration.zero : remaining;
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
  Future<void> _saveQuoteOfTheDay(Quote quote, DateTime savedAt) async {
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
      // Save the quote index and its 24-hour expiration start.
      await prefs.setInt(_lastQuoteIndexKey, quoteIndex);
      await prefs.setInt(
        _lastQuoteTimestampKey,
        savedAt.millisecondsSinceEpoch,
      );
      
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
  
  /// Check if a quote is set and still within its 24-hour period.
  Future<bool> hasTodaysQuote() async {
    final prefs = await SharedPreferences.getInstance();
    final lastQuoteTimestamp = prefs.getInt(_lastQuoteTimestampKey);
    if (lastQuoteTimestamp == null) return false;

    final lastQuoteTime =
        DateTime.fromMillisecondsSinceEpoch(lastQuoteTimestamp);
    return _clock().difference(lastQuoteTime) < _quoteDuration;
  }
  
  /// Manually advance to next quote (for testing purposes)
  Future<Quote> getNextQuote() async {
    final newQuote = await _getNextUnusedQuote();
    await _saveQuoteOfTheDay(newQuote, _clock());
    return newQuote;
  }
  
  /// Reset all quote data (for testing purposes)
  Future<void> resetAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_lastQuoteIndexKey);
    await prefs.remove(_lastQuoteTimestampKey);
    await prefs.remove(_legacyLastQuoteDateKey);
    await prefs.remove(_usedQuotesKey);
  }
}
