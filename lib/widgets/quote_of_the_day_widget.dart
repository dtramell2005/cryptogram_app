import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cryptogram_app/services/quote_of_the_day_service.dart';
import 'package:cryptogram_app/services/quotes_service.dart';
import 'package:cryptogram_app/utils/responsive_utils.dart';

class QuoteOfTheDayWidget extends StatefulWidget {
  final bool showAuthor;
  final bool showBiography;
  final bool showEra;
  
  const QuoteOfTheDayWidget({
    super.key,
    this.showAuthor = true,
    this.showBiography = false,
    this.showEra = false,
  });

  @override
  State<QuoteOfTheDayWidget> createState() => _QuoteOfTheDayWidgetState();
}

class _QuoteOfTheDayWidgetState extends State<QuoteOfTheDayWidget>
    with WidgetsBindingObserver {
  final QuoteOfTheDayService _quoteService = QuoteOfTheDayService();
  Quote? _currentQuote;
  Map<String, int>? _stats;
  bool _isLoading = true;
  bool _isLoadingQuote = false;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadQuoteOfTheDay();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadQuoteOfTheDay();
    }
  }

  Future<void> _loadQuoteOfTheDay() async {
    if (_isLoadingQuote) return;
    _isLoadingQuote = true;
    _refreshTimer?.cancel();

    try {
      final quote = await _quoteService.getQuoteOfTheDay();
      final stats = await _quoteService.getQuoteStats();
      if (!mounted) return;
      setState(() {
        _currentQuote = quote;
        _stats = stats;
        _isLoading = false;
      });

      final timeUntilNextQuote =
          await _quoteService.getTimeUntilNextQuote();
      if (!mounted) return;
      _refreshTimer = Timer(timeUntilNextQuote, _loadQuoteOfTheDay);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      debugPrint('Error loading quote of the day: $e');
    } finally {
      _isLoadingQuote = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingWidget();
    }

    if (_currentQuote == null) {
      return _buildErrorWidget();
    }

    return _buildQuoteWidget();
  }

  Widget _buildLoadingWidget() {
    return Card(
      margin: EdgeInsets.all(ResponsiveUtils.padding16),
      child: Container(
        padding: EdgeInsets.all(ResponsiveUtils.padding20),
        child: Row(
          children: [
            SizedBox(
              width: ResponsiveUtils.iconSize20,
              height: ResponsiveUtils.iconSize20,
              child: const CircularProgressIndicator(),
            ),
            SizedBox(width: ResponsiveUtils.spacing16),
            Text(
              'Loading Quote of the Day...',
              style: TextStyle(
                fontSize: ResponsiveUtils.fontSize16,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Card(
      margin: EdgeInsets.all(ResponsiveUtils.padding16),
      child: Container(
        padding: EdgeInsets.all(ResponsiveUtils.padding20),
        child: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.orange,
              size: ResponsiveUtils.iconSize20,
            ),
            SizedBox(width: ResponsiveUtils.spacing16),
            Expanded(
              child: Text(
                'Unable to load Quote of the Day',
                style: TextStyle(
                  fontSize: ResponsiveUtils.fontSize16,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuoteWidget() {
    return Card(
      margin: EdgeInsets.all(ResponsiveUtils.padding16),
      elevation: 4,
      child: Container(
        padding: EdgeInsets.all(ResponsiveUtils.padding20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade50, Colors.indigo.shade50],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.format_quote,
                  color: Colors.indigo.shade600,
                  size: ResponsiveUtils.iconSize24,
                ),
                SizedBox(width: ResponsiveUtils.spacing8),
                Text(
                  'Quote of the Day',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.fontSize18,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo.shade700,
                  ),
                ),
                const Spacer(),
                if (_stats != null)
                  Tooltip(
                    message: '${_stats!['used']} of ${_stats!['total']} quotes shown',
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: ResponsiveUtils.padding8,
                        vertical: ResponsiveUtils.padding4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.indigo.shade100,
                        borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius8),
                      ),
                      child: Text(
                        '${_stats!['used']}/${_stats!['total']}',
                        style: TextStyle(
                          fontSize: ResponsiveUtils.fontSize12,
                          color: Colors.indigo.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            
            SizedBox(height: ResponsiveUtils.spacing16),
            
            // Quote text
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.padding16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius8),
                border: Border.all(color: Colors.indigo.shade200),
              ),
              child: Text(
                '"${_currentQuote!.text}"',
                style: TextStyle(
                  fontSize: ResponsiveUtils.fontSize16,
                  fontStyle: FontStyle.italic,
                  height: 1.4,
                  color: Colors.grey.shade800,
                ),
              ),
            ),
            
            if (widget.showAuthor) ...[
              SizedBox(height: ResponsiveUtils.spacing12),
              Row(
                children: [
                  Text(
                    '— ${_currentQuote!.author}',
                    style: TextStyle(
                      fontSize: ResponsiveUtils.fontSize14,
                      fontWeight: FontWeight.w600,
                      color: Colors.indigo.shade700,
                    ),
                  ),
                  if (widget.showEra && _currentQuote!.era.isNotEmpty) ...[
                    Text(
                      ' (${_currentQuote!.era})',
                      style: TextStyle(
                        fontSize: ResponsiveUtils.fontSize12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ],
              ),
            ],
            
            if (widget.showBiography && _currentQuote!.biography.isNotEmpty) ...[
              SizedBox(height: ResponsiveUtils.spacing12),
              Container(
                padding: EdgeInsets.all(ResponsiveUtils.padding12),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius8),
                  border: Border.all(color: Colors.indigo.shade100),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Historical Context',
                      style: TextStyle(
                        fontSize: ResponsiveUtils.fontSize12,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo.shade700,
                      ),
                    ),
                    SizedBox(height: ResponsiveUtils.spacing4),
                    Text(
                      _currentQuote!.biography,
                      style: TextStyle(
                        fontSize: ResponsiveUtils.fontSize12,
                        color: Colors.grey.shade700,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            if (_stats != null && _stats!['remaining'] == 0) ...[
              SizedBox(height: ResponsiveUtils.spacing12),
              Container(
                padding: EdgeInsets.all(ResponsiveUtils.padding8),
                decoration: BoxDecoration(
                  color: Colors.amber.shade100,
                  borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius8),
                  border: Border.all(color: Colors.amber.shade300),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.celebration,
                      color: Colors.amber.shade700,
                      size: ResponsiveUtils.iconSize16,
                    ),
                    SizedBox(width: ResponsiveUtils.spacing8),
                    Expanded(
                      child: Text(
                        'You\'ve seen all our quotes! The cycle will start over tomorrow.',
                        style: TextStyle(
                          fontSize: ResponsiveUtils.fontSize12,
                          color: Colors.amber.shade800,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}