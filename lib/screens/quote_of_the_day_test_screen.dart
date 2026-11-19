import 'package:flutter/material.dart';
import 'package:cryptogram_app/services/quote_of_the_day_service.dart';
import 'package:cryptogram_app/widgets/quote_of_the_day_widget.dart';
import 'package:cryptogram_app/utils/responsive_utils.dart';

class QuoteOfTheDayTestScreen extends StatefulWidget {
  const QuoteOfTheDayTestScreen({super.key});

  @override
  State<QuoteOfTheDayTestScreen> createState() => _QuoteOfTheDayTestScreenState();
}

class _QuoteOfTheDayTestScreenState extends State<QuoteOfTheDayTestScreen> {
  final QuoteOfTheDayService _quoteService = QuoteOfTheDayService();
  Map<String, int>? _stats;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    ResponsiveUtils.init(context);
  }

  Future<void> _loadStats() async {
    final stats = await _quoteService.getQuoteStats();
    setState(() {
      _stats = stats;
    });
  }

  Future<void> _getNextQuote() async {
    await _quoteService.getNextQuote();
    await _loadStats();
    setState(() {}); // Trigger rebuild to refresh the widget
  }

  Future<void> _resetData() async {
    await _quoteService.resetAllData();
    await _loadStats();
    setState(() {}); // Trigger rebuild to refresh the widget
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quote of the Day Test'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Quote of the Day Widget
            const QuoteOfTheDayWidget(
              showAuthor: true,
              showBiography: true,
              showEra: true,
            ),
            
            // Statistics
            if (_stats != null)
              Card(
                margin: EdgeInsets.all(ResponsiveUtils.padding16),
                child: Padding(
                  padding: EdgeInsets.all(ResponsiveUtils.padding16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quote Statistics',
                        style: TextStyle(
                          fontSize: ResponsiveUtils.fontSize18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: ResponsiveUtils.spacing12),
                      Text('Total Quotes: ${_stats!['total']}'),
                      Text('Used Quotes: ${_stats!['used']}'),
                      Text('Remaining: ${_stats!['remaining']}'),
                      SizedBox(height: ResponsiveUtils.spacing8),
                      LinearProgressIndicator(
                        value: _stats!['total']! > 0 ? _stats!['used']! / _stats!['total']! : 0,
                        backgroundColor: Colors.grey.shade300,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.indigo),
                      ),
                    ],
                  ),
                ),
              ),
            
            // Test Controls
            Card(
              margin: EdgeInsets.all(ResponsiveUtils.padding16),
              child: Padding(
                padding: EdgeInsets.all(ResponsiveUtils.padding16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Test Controls',
                      style: TextStyle(
                        fontSize: ResponsiveUtils.fontSize18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: ResponsiveUtils.spacing16),
                    
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _getNextQuote,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Get Next Quote (Simulate Tomorrow)'),
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.spacing12),
                    
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _resetData,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Reset All Data'),
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.spacing16),
                    
                    Text(
                      'Note: In production, quotes change automatically every 24 hours. These buttons are for testing only.',
                      style: TextStyle(
                        fontSize: ResponsiveUtils.fontSize12,
                        color: Colors.grey.shade600,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
