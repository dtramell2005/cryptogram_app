import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cryptogram_app/core/provider/user_provider.dart';
import 'package:cryptogram_app/services/payment_service.dart';
import 'package:cryptogram_app/services/ad_service.dart';
import 'package:cryptogram_app/utils/responsive_utils.dart';

class HintCoinStoreScreen extends StatefulWidget {
  const HintCoinStoreScreen({super.key});

  @override
  State<HintCoinStoreScreen> createState() => _HintCoinStoreScreenState();
}

class _HintCoinStoreScreenState extends State<HintCoinStoreScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _showAdReward() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    
    // Check if ad service is available
    if (!AdService.instance.isInitialized) {
      _showErrorDialog('Ad service is not available. Please try again later.');
      return;
    }

    // Check if ad is ready
    if (!AdService.instance.isRewardedAdReady) {
      _showErrorDialog('No ads available right now. Please try again in a moment.');
      return;
    }

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Loading Ad'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            SizedBox(height: ResponsiveUtils.spacing16),
            const Text('Preparing your reward ad...'),
            SizedBox(height: ResponsiveUtils.spacing8),
            Text(
              'Watch the full ad to earn 1 hint coin!',
              style: TextStyle(fontSize: ResponsiveUtils.fontSize12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );

    try {
      // Show the rewarded ad
      final bool adWatched = await AdService.instance.showRewardedAd();
      
      if (!mounted) return;
      Navigator.pop(context); // Close loading dialog
      
      if (adWatched) {
        // User watched the full ad, award the coin
        await userProvider.addHintCoins(1);
        
        // Show reward dialog
        _showRewardDialog(1, true);
        
        debugPrint('✅ User earned 1 hint coin from ad');
      } else {
        // User didn't complete the ad
        _showErrorDialog('Ad was not completed. No coins awarded.');
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Close loading dialog
      
      debugPrint('❌ Error showing rewarded ad: $e');
      _showErrorDialog('Failed to show ad. Please try again later.');
    }
  }

  Widget _buildAdCoinOption() {
    final bool adAvailable = AdService.instance.isInitialized && AdService.instance.isRewardedAdReady;
    
    return _buildCoinOption(
      title: '1 Coin',
      subtitle: adAvailable ? 'Watch advertisement' : 'Loading ad...',
      price: 'FREE',
      coins: 1,
      colors: adAvailable 
        ? [Colors.green.shade400, Colors.green.shade600]
        : [Colors.grey.shade400, Colors.grey.shade600],
      icon: adAvailable ? Icons.play_circle_filled : Icons.hourglass_empty,
      onTap: adAvailable ? _showAdReward : () => _showErrorDialog('Ad is loading. Please wait a moment.'),
      isFree: true,
    );
  }

  Future<void> _purchaseCoins(int amount, String price) async {
    // Show processing dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Processing Purchase'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            SizedBox(height: ResponsiveUtils.spacing16),
            Text('Securing payment for $amount coins...'),
            SizedBox(height: ResponsiveUtils.spacing8),
            Text(
              'Your payment is processed securely through Stripe',
              style: TextStyle(fontSize: ResponsiveUtils.fontSize12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );

    try {
      // Initialize payment service if needed
      await PaymentService.initialize();

      // Get user email for payment processing
      // ignore: use_build_context_synchronously
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final userEmail = userProvider.currentUser?.email ?? 'user@example.com';

      // Convert price string to double (remove $ and convert)
      final priceValue = double.parse(price.replaceAll('\$', ''));

      // Process the payment
      final result = await PaymentService.purchaseHintCoins(
        coinAmount: amount,
        priceInDollars: priceValue,
        userEmail: userEmail,
      );

      if (!mounted) return;
      Navigator.pop(context); // Close processing dialog

      if (result.isSuccess && result.coinsAwarded != null) {
        // Payment successful - add coins to user account
        userProvider.addHintCoins(result.coinsAwarded!);
        _showRewardDialog(result.coinsAwarded!, false);
      } else {
        // Payment failed - show error
        _showErrorDialog(result.errorMessage ?? 'Payment failed');
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Close processing dialog
      _showErrorDialog('An unexpected error occurred: $e');
    }
  }

  void _showRewardDialog(int coins, bool wasAd) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius20)),
        title: Row(
          children: [
            Icon(
              Icons.celebration,
              color: Colors.green.shade600,
              size: ResponsiveUtils.iconSize28,
            ),
            SizedBox(width: ResponsiveUtils.spacing8),
            const Text('Success!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.padding16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade100, Colors.green.shade200],
                ),
                borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.monetization_on, color: Colors.green, size: ResponsiveUtils.iconSize24),
                  SizedBox(width: ResponsiveUtils.spacing8),
                  Text(
                    '+$coins ${coins == 1 ? 'Coin' : 'Coins'}',
                    style: TextStyle(
                      fontSize: ResponsiveUtils.fontSize18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: ResponsiveUtils.spacing12),
            Text(
              wasAd 
                ? 'Thank you for watching the ad!'
                : 'Your purchase was successful!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: ResponsiveUtils.fontSize16),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius12),
              ),
            ),
            child: const Text('Great!'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Reduced corner radius
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 8), // Reduced padding
        title: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.red.shade600,
              size: 22, // Further reduced
            ),
            const SizedBox(width: 5), // Further reduced
            Expanded(
              child: Text(
                'Payment Failed',
                style: const TextStyle(fontSize: 16), // Explicit smaller font
              ),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.85, // Limit dialog width
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8), // Further reduced
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.red.shade100, Colors.red.shade200],
                  ),
                  borderRadius: BorderRadius.circular(10), // Smaller radius
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning, color: Colors.red, size: 16), // Further reduced
                    const SizedBox(width: 4), // Further reduced
                    Expanded(
                      child: Text(
                        message,
                        style: const TextStyle(
                          fontSize: 11, // Further reduced
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8), // Further reduced
              const Text(
                'Please try again or contact support if the problem persists.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey), // Further reduced
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'Privacy Policy\n\n'
            'This app collects minimal data to provide the best gaming experience.\n\n'
            '• We do not share your personal information with third parties\n'
            '• Game progress is stored locally on your device\n'
            '• Ad networks may collect anonymized usage data\n'
            '• In-app purchases are processed securely through your app store\n\n'
            'For questions about privacy, contact us at privacy@cryptogramapp.com',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context); // Initialize responsive utils
    final userProvider = Provider.of<UserProvider>(context);
    final currentCoins = userProvider.currentUser?.hintCoins ?? 0;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.green.shade100,
              Colors.green.shade50,
              Colors.grey.shade50,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Padding(
                padding: EdgeInsets.all(ResponsiveUtils.padding16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.black87),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius12),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Hint Coin Store',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: ResponsiveUtils.fontSize20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    SizedBox(width: ResponsiveUtils.spacing40 + ResponsiveUtils.spacing8), // Balance the back button
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(ResponsiveUtils.padding8),
                  child: Column(
                    children: [
                      // Current Coins Display
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _pulseAnimation.value,
                            child: Container(
                              padding: EdgeInsets.all(ResponsiveUtils.padding24),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.green.shade600, Colors.green.shade800],
                                ),
                                borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.green.withValues(alpha: 0.4),
                                    blurRadius: ResponsiveUtils.spacing20,
                                    offset: Offset(0, ResponsiveUtils.spacing8),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.monetization_on,
                                        color: Colors.white,
                                        size: ResponsiveUtils.iconSize32,
                                      ),
                                      SizedBox(width: ResponsiveUtils.spacing12),
                                      Text(
                                        'Coins: $currentCoins',
                                        style: TextStyle(
                                          fontSize: ResponsiveUtils.fontSize28,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: ResponsiveUtils.spacing8),
                                  Text(
                                    'Each hint costs 1 coin',
                                    style: TextStyle(
                                      fontSize: ResponsiveUtils.fontSize16,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      SizedBox(height: ResponsiveUtils.spacing40),

                      // Free Option - Watch Ad
                      _buildAdCoinOption(),

                      const SizedBox(height: 16),

                      // Purchase Option 1 - Starter Pack
                      _buildCoinOption(
                        title: 'Starter Pack',
                        subtitle: '10 coins for beginners',
                        price: '\$0.99',
                        coins: 10,
                        colors: [Colors.blue.shade600, Colors.blue.shade800],
                        icon: Icons.shopping_cart,
                        onTap: () => _purchaseCoins(10, '\$0.99'),
                        isFree: false,
                      ),

                      const SizedBox(height: 16),

                      // Purchase Option 2 - Value Pack
                      _buildCoinOption(
                        title: 'Value Pack',
                        subtitle: '60 coins - Most popular!',
                        price: '\$4.99',
                        coins: 60,
                        colors: [Colors.green.shade600, Colors.green.shade800],
                        icon: Icons.star,
                        onTap: () => _purchaseCoins(60, '\$4.99'),
                        isFree: false,
                        isPopular: true,
                      ),

                      const SizedBox(height: 16),

                      // Purchase Option 3 - Premium Pack
                      _buildCoinOption(
                        title: 'Premium Pack',
                        subtitle: '150 coins - Great savings!',
                        price: '\$9.99',
                        coins: 150,
                        colors: [Colors.purple.shade600, Colors.purple.shade800],
                        icon: Icons.diamond,
                        onTap: () => _purchaseCoins(150, '\$9.99'),
                        isFree: false,
                      ),

                      const SizedBox(height: 16),

                      // Purchase Option 4 - Ultimate Pack
                      _buildCoinOption(
                        title: 'Ultimate Pack',
                        subtitle: '350 coins - Best value!',
                        price: '\$19.99',
                        coins: 350,
                        colors: [Colors.orange.shade600, Colors.orange.shade800],
                        icon: Icons.emoji_events,
                        onTap: () => _purchaseCoins(350, '\$19.99'),
                        isFree: false,
                      ),

                      SizedBox(height: ResponsiveUtils.spacing40),

                      // Privacy Policy Link
                      TextButton(
                        onPressed: _showPrivacyPolicy,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.grey.shade600,
                          padding: EdgeInsets.symmetric(
                            horizontal: ResponsiveUtils.padding16, 
                            vertical: ResponsiveUtils.padding8
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.privacy_tip, size: ResponsiveUtils.iconSize16),
                            SizedBox(width: ResponsiveUtils.spacing4),
                            Text(
                              'Privacy Policy',
                              style: TextStyle(
                                fontSize: ResponsiveUtils.fontSize14,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCoinOption({
    required String title,
    required String subtitle,
    required String price,
    required int coins,
    required List<Color> colors,
    required IconData icon,
    required VoidCallback onTap,
    required bool isFree,
    bool isPopular = false,
  }) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          margin: isPopular ? EdgeInsets.only(top: ResponsiveUtils.spacing8) : null,
          child: Material(
            elevation: ResponsiveUtils.spacing8,
            borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius16),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius16),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius16),
                  onTap: onTap,
                  child: Padding(
                    padding: EdgeInsets.all(ResponsiveUtils.padding12),
                    child: Row(
                      children: [
                        // Icon
                        Container(
                          padding: EdgeInsets.all(ResponsiveUtils.padding12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius12),
                          ),
                          child: Icon(
                            icon,
                            color: Colors.white,
                            size: ResponsiveUtils.iconSize28,
                          ),
                        ),
                        SizedBox(width: ResponsiveUtils.spacing12),
                        
                        // Content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  fontSize: ResponsiveUtils.fontSize20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: ResponsiveUtils.spacing4),
                              Text(
                                subtitle,
                                style: TextStyle(
                                  fontSize: ResponsiveUtils.fontSize14,
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        // Price/Action
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: ResponsiveUtils.padding12, 
                            vertical: ResponsiveUtils.padding8
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius20),
                          ),
                          child: Text(
                            isFree ? 'GET' : price,
                            style: TextStyle(
                              fontSize: ResponsiveUtils.fontSize16,
                              fontWeight: FontWeight.bold,
                              color: colors.last,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        
        // Popular badge
        if (isPopular)
          Positioned(
            top: 0,
            left: ResponsiveUtils.spacing20,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveUtils.padding12, 
                vertical: ResponsiveUtils.padding4
              ),
              decoration: BoxDecoration(
                color: Colors.green.shade500,
                borderRadius: BorderRadius.circular(ResponsiveUtils.borderRadius12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withValues(alpha: 0.3),
                    blurRadius: ResponsiveUtils.spacing8,
                    offset: Offset(0, ResponsiveUtils.spacing2),
                  ),
                ],
              ),
              child: Text(
                'BEST VALUE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: ResponsiveUtils.fontSize12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
