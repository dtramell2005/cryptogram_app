import 'famous_quotes.dart';
import 'inventions_quotes.dart';
import 'historical_facts_quotes.dart';
import 'who_am_i_quotes.dart';
import 'quotes_service.dart';


final List<Quote> allQuotes = [
  ...famousQuotes,
  ...inventionsQuotes,
  ...historicalFactsQuotes,
  ...whoAmIQuotes,
];