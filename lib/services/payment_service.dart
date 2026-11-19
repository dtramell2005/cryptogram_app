import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;

class PaymentService {
  // Replace with your actual Stripe publishable key
  static const String _stripePublishableKey = 'pk_test_51Ropy9RFQBEZkqx2p68Z6HSO9wTkhFKWDNcFRNeCM5Sg5ZiMnTRkFzLXixVuumzurSBx1wu72EKsLLM3PG7STQ1N001m8X44pR';
  static const String _applePayMerchantIdentifier = String.fromEnvironment(
    'STRIPE_APPLE_PAY_MERCHANT_ID',
    defaultValue: 'merchant.com.example.cryptogramapp',
  );
  static const String _merchantCountryCode = 'US';
  
  // For Android emulator, use 10.0.2.2 instead of localhost
  // For iOS simulator, use localhost. For production, use your deployed backend URL
  static const String _backendUrl = 'http://10.0.2.2:3000';
  
  static bool _isInitialized = false;

  /// Initialize Stripe with your publishable key
  static Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      Stripe.publishableKey = _stripePublishableKey;
      Stripe.merchantIdentifier = _applePayMerchantIdentifier;
      await Stripe.instance.applySettings();
      _isInitialized = true;
      debugPrint('✅ Stripe initialized successfully');
    } catch (e) {
      debugPrint('❌ Stripe initialization failed: $e');
      rethrow;
    }
  }

  /// Process a hint coin purchase
  static Future<PaymentResult> purchaseHintCoins({
    required int coinAmount,
    required double priceInDollars,
    required String userEmail,
  }) async {
    try {
      // Step 1: Create payment intent on your backend
      final paymentIntent = await _createPaymentIntent(
        amount: (priceInDollars * 100).round(), // Stripe uses cents
        currency: 'usd',
        coinAmount: coinAmount,
        userEmail: userEmail,
      );

      if (paymentIntent == null) {
        return PaymentResult.failure('Failed to create payment intent');
      }

      // Step 2: Initialize payment sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: paymentIntent['client_secret'],
          merchantDisplayName: 'Cryptogram App - Foundational Black Americans',
          applePay: const PaymentSheetApplePay(
            merchantCountryCode: _merchantCountryCode,
            buttonType: PlatformButtonType.buy,
          ),
          style: ThemeMode.system,
          billingDetails: BillingDetails(
            email: userEmail,
          ),
        ),
      );

      // Step 3: Present payment sheet to user
      await Stripe.instance.presentPaymentSheet();

      // Step 4: Verify payment on backend
      final verified = await _verifyPayment(paymentIntent['id']);
      
      if (verified) {
        debugPrint('✅ Payment successful for $coinAmount coins');
        return PaymentResult.success(coinAmount);
      } else {
        return PaymentResult.failure('Payment verification failed');
      }

    } on StripeException catch (e) {
      debugPrint('❌ Stripe error: ${e.error.localizedMessage}');
      return PaymentResult.failure(e.error.localizedMessage ?? 'Payment failed');
    } catch (e) {
      debugPrint('❌ Payment error: $e');
      return PaymentResult.failure('Unexpected error occurred');
    }
  }

  /// Create payment intent on your backend server
  static Future<Map<String, dynamic>?> _createPaymentIntent({
    required int amount,
    required String currency,
    required int coinAmount,
    required String userEmail,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_backendUrl/create-payment-intent'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'amount': amount,
          'currency': currency,
          'coin_amount': coinAmount,
          'user_email': userEmail,
          'metadata': {
            'product': 'hint_coins',
            'app': 'cryptogram_foundational_black_americans',
          },
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        debugPrint('❌ Backend error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('❌ Network error creating payment intent: $e');
      return null;
    }
  }

  /// Verify payment completion on your backend
  static Future<bool> _verifyPayment(String paymentIntentId) async {
    try {
      final response = await http.post(
        Uri.parse('$_backendUrl/verify-payment'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'payment_intent_id': paymentIntentId,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('❌ Error verifying payment: $e');
      return false;
    }
  }
}

class PaymentResult {
  final bool isSuccess;
  final String? errorMessage;
  final int? coinsAwarded;

  PaymentResult._({
    required this.isSuccess,
    this.errorMessage,
    this.coinsAwarded,
  });

  factory PaymentResult.success(int coins) {
    return PaymentResult._(
      isSuccess: true,
      coinsAwarded: coins,
    );
  }

  factory PaymentResult.failure(String error) {
    return PaymentResult._(
      isSuccess: false,
      errorMessage: error,
    );
  }
}

/// Hint coin purchase packages
enum HintCoinPackage {
  starter(coins: 10, price: 0.99, id: 'starter_pack'),
  value(coins: 60, price: 4.99, id: 'value_pack'),
  premium(coins: 150, price: 9.99, id: 'premium_pack'),
  ultimate(coins: 350, price: 19.99, id: 'ultimate_pack');

  const HintCoinPackage({
    required this.coins,
    required this.price,
    required this.id,
  });

  final int coins;
  final double price;
  final String id;

  String get displayPrice => '\$${price.toStringAsFixed(2)}';
  
  String get description {
    switch (this) {
      case HintCoinPackage.starter:
        return 'Perfect for beginners';
      case HintCoinPackage.value:
        return 'Most popular choice';
      case HintCoinPackage.premium:
        return 'Great value for puzzlers';
      case HintCoinPackage.ultimate:
        return 'Maximum coin savings';
    }
  }
}
