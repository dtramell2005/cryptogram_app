import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cryptogram_app/services/quote_of_the_day_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('QuoteOfTheDayService', () {
    test('keeps the quote for 24 hours, then advances', () async {
      SharedPreferences.setMockInitialValues({});
      var now = DateTime(2026, 12, 26, 10);
      final service = QuoteOfTheDayService(clock: () => now);

      final firstQuote = await service.getQuoteOfTheDay();

      now = now.add(const Duration(hours: 23, minutes: 59));
      final samePeriodQuote = await service.getQuoteOfTheDay();
      expect(samePeriodQuote.text, firstQuote.text);
      expect(
        await service.getTimeUntilNextQuote(),
        const Duration(minutes: 1),
      );

      now = now.add(const Duration(minutes: 1));
      final nextPeriodQuote = await service.getQuoteOfTheDay();
      expect(nextPeriodQuote.text, isNot(firstQuote.text));
      expect(
        await service.getTimeUntilNextQuote(),
        const Duration(hours: 24),
      );
    });
  });
}
