# Cryptogram App Payment Backend Setup

This document explains how to set up your backend server to handle secure payments for your Cryptogram app focused on Foundational Black Americans.

## Required Backend Components

### 1. Payment Intent Creation Endpoint
**URL:** `POST /create-payment-intent`

```javascript
// Node.js Express example
const express = require('express');
const stripe = require('stripe')('sk_live_YOUR_SECRET_KEY'); // Use sk_test_ for testing

app.post('/create-payment-intent', async (req, res) => {
  try {
    const { amount, currency, coin_amount, user_email, metadata } = req.body;

    const paymentIntent = await stripe.paymentIntents.create({
      amount: amount, // Amount in cents
      currency: currency,
      metadata: {
        ...metadata,
        coin_amount: coin_amount.toString(),
        user_email: user_email,
      },
      receipt_email: user_email,
    });

    res.json({
      id: paymentIntent.id,
      client_secret: paymentIntent.client_secret,
    });
  } catch (error) {
    console.error('Error creating payment intent:', error);
    res.status(500).json({ error: error.message });
  }
});
```

### 2. Payment Verification Endpoint
**URL:** `POST /verify-payment`

```javascript
app.post('/verify-payment', async (req, res) => {
  try {
    const { payment_intent_id } = req.body;

    const paymentIntent = await stripe.paymentIntents.retrieve(payment_intent_id);
    
    if (paymentIntent.status === 'succeeded') {
      // Payment successful - you can add additional verification here
      res.json({ verified: true });
    } else {
      res.status(400).json({ verified: false, status: paymentIntent.status });
    }
  } catch (error) {
    console.error('Error verifying payment:', error);
    res.status(500).json({ error: error.message });
  }
});
```

### 3. Webhook Handler (Recommended)
**URL:** `POST /webhook`

```javascript
app.post('/webhook', express.raw({ type: 'application/json' }), (req, res) => {
  const sig = req.headers['stripe-signature'];
  let event;

  try {
    event = stripe.webhooks.constructEvent(req.body, sig, 'whsec_YOUR_WEBHOOK_SECRET');
  } catch (err) {
    console.log(`Webhook signature verification failed.`, err.message);
    return res.status(400).send(`Webhook Error: ${err.message}`);
  }

  // Handle the event
  switch (event.type) {
    case 'payment_intent.succeeded':
      const paymentIntent = event.data.object;
      console.log('Payment succeeded:', paymentIntent.id);
      
      // Add coins to user's account in your database
      const coinAmount = paymentIntent.metadata.coin_amount;
      const userEmail = paymentIntent.metadata.user_email;
      
      // Your database update logic here
      // await updateUserCoins(userEmail, coinAmount);
      
      break;
    default:
      console.log(`Unhandled event type ${event.type}`);
  }

  res.json({ received: true });
});
```

## Configuration Steps

### 1. Get Your Stripe Keys
1. Create a Stripe account at https://stripe.com
2. Connect your bank account for automatic deposits
3. Get your API keys from the Stripe Dashboard
4. Replace the placeholder keys in the app:

**In `payment_service.dart`:**
```dart
static const String _stripePublishableKey = 'pk_live_YOUR_ACTUAL_PUBLISHABLE_KEY';
static const String _backendUrl = 'https://your-actual-domain.com';
```

### Apple Pay Setup For iOS
1. Create an Apple Pay merchant identifier in Apple Developer, for example `merchant.com.yourcompany.cryptogramapp`.
2. Enable Apple Pay for the same merchant identifier in Stripe Dashboard.
3. Replace the placeholder merchant identifier in `ios/Runner/Runner.entitlements` with the real value.
4. Pass the same identifier to Flutter Stripe when you run or build the app:

```bash
flutter run --dart-define=STRIPE_APPLE_PAY_MERCHANT_ID=merchant.com.yourcompany.cryptogramapp
```

5. Use the same `STRIPE_APPLE_PAY_MERCHANT_ID` value in release builds and CI so the entitlement and Stripe runtime configuration stay in sync.

### 2. Deploy Your Backend
Popular options:
- **Heroku:** Easy deployment, free tier available
- **AWS Lambda:** Serverless, pay per request
- **DigitalOcean App Platform:** Simple, affordable
- **Vercel:** Great for Node.js backends

### 3. Set Up Webhooks
1. In Stripe Dashboard → Webhooks
2. Add endpoint: `https://your-backend.com/webhook`
3. Select events: `payment_intent.succeeded`, `payment_intent.payment_failed`
4. Copy the webhook secret to your backend

### 4. Test Mode Setup
Before going live:

```dart
// Use test keys for development
static const String _stripePublishableKey = 'pk_test_YOUR_TEST_KEY';
```

Use test card numbers:
- **Success:** 4242 4242 4242 4242
- **Decline:** 4000 0000 0000 0002

### 5. Security Best Practices
- Never store credit card information
- Use HTTPS everywhere
- Validate webhook signatures
- Log all transactions
- Set up monitoring for failed payments

## Money Flow to Your Checking Account

1. **Automatic Transfers:** Stripe automatically transfers funds to your bank account
2. **Schedule:** Daily, weekly, or monthly (configurable)
3. **Fees:** 2.9% + $0.30 per transaction
4. **Processing Time:** 2-7 business days for bank transfers

## Required Environment Variables

```bash
STRIPE_SECRET_KEY=sk_live_YOUR_SECRET_KEY
STRIPE_WEBHOOK_SECRET=whsec_YOUR_WEBHOOK_SECRET
PORT=3000
```

## Sample Package Pricing

The app includes these hint coin packages:
- **Starter Pack:** 10 coins for $0.99
- **Value Pack:** 60 coins for $4.99 (most popular)
- **Premium Pack:** 150 coins for $9.99
- **Ultimate Pack:** 350 coins for $19.99

## Testing Checklist

- [ ] Payment intent creation works
- [ ] Payment sheet displays correctly
- [ ] Successful payments add coins
- [ ] Failed payments show error messages
- [ ] Webhooks process correctly
- [ ] Bank account receives test deposits

## Support

For Stripe-specific issues:
- Stripe Documentation: https://stripe.com/docs
- Stripe Support: Available in dashboard

For integration help, check the payment logs in your backend server.
