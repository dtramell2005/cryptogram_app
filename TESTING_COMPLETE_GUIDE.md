# 🧪 Complete Payment Testing Guide

## Quick Test Setup (Development)

### 1. Backend Server Setup
```bash
# From your cryptogram_app directory
cd backend
npm install
npm run dev
```

Your server should start on `http://localhost:3000`

### 2. Update Flutter App Configuration

In `lib/services/payment_service.dart`, update these lines:

```dart
// Replace with your test keys
static const String _stripePublishableKey = 'pk_test_YOUR_ACTUAL_TEST_KEY';
static const String _backendUrl = 'http://localhost:3000';
```

### 3. Get Your Stripe Test Keys

1. Go to [Stripe Dashboard](https://dashboard.stripe.com/test/apikeys)
2. Copy your **Publishable key** (starts with `pk_test_`)
3. Copy your **Secret key** (starts with `sk_test_`)

### 4. Configure Backend Environment

Edit `backend/.env`:
```bash
STRIPE_SECRET_KEY=sk_test_YOUR_ACTUAL_SECRET_KEY
STRIPE_WEBHOOK_SECRET=whsec_YOUR_WEBHOOK_SECRET  # Optional for testing
PORT=3000
NODE_ENV=development
```

## Test the Backend

```bash
cd backend
npm test
```

Expected output:
```
🧪 Testing server health...
✅ Health check passed
🧪 Testing payment intent creation...
✅ Payment intent creation test passed
🧪 Testing payment verification...
ℹ️  Payment verification returned false (expected for test)
🎉 All backend tests completed!
```

## Test the Flutter App

### 1. Run Your App
```bash
flutter run
```

### 2. Navigate to Hint Coin Store
- Open your app
- Go to Hint Coin Store screen
- Try purchasing coins

### 3. Use Test Card Numbers

**Successful Payment:**
- Card: `4242 4242 4242 4242`
- Expiry: `12/25` (any future date)
- CVC: `123` (any 3 digits)
- ZIP: `12345` (any 5 digits)

**Declined Payment:**
- Card: `4000 0000 0000 0002`
- Use same expiry/CVC/ZIP as above

**Requires Authentication:**
- Card: `4000 0025 0000 3155`
- Will show additional authentication step

### 4. Expected Flow

1. **Tap "Buy Coins"** → Processing dialog appears
2. **Stripe Payment Sheet** → Opens with card input
3. **Enter Test Card** → Use numbers above
4. **Complete Payment** → Returns to app
5. **Success Dialog** → Shows coins added
6. **Check Balance** → Coins should be added to account

## Troubleshooting

### "Payment service initialization failed"
- Check your `_stripePublishableKey` in `payment_service.dart`
- Make sure it starts with `pk_test_`

### "Failed to create payment intent"
- Check backend is running on `http://localhost:3000`
- Verify `STRIPE_SECRET_KEY` in `backend/.env`
- Check backend logs for errors

### "Network error"
- Ensure backend server is running: `npm run dev`
- Check `_backendUrl` points to `http://localhost:3000`
- Verify no firewall blocking port 3000

### "Invalid API Key"
- Double-check your Stripe keys are correct
- Make sure you're using TEST keys (pk_test_ and sk_test_)
- Verify keys are from the same Stripe account

## Payment Packages Available

Your app includes these hint coin packages:

| Package | Coins | Price | Best For |
|---------|-------|-------|----------|
| Starter | 10 | $0.99 | New players |
| Value | 60 | $4.99 | Regular players |
| Premium | 150 | $9.99 | Avid puzzlers |
| Ultimate | 350 | $19.99 | Serious gamers |

## Going Live Checklist

When ready for production:

- [ ] Get live Stripe keys (pk_live_ and sk_live_)
- [ ] Deploy backend to production server
- [ ] Update Flutter app with production backend URL
- [ ] Test with real small transactions
- [ ] Connect bank account to Stripe for payouts
- [ ] Set up webhook endpoints in production
- [ ] Monitor Stripe dashboard for successful payments

## Support Resources

- **Stripe Test Cards:** https://stripe.com/docs/testing#cards
- **Stripe Dashboard:** https://dashboard.stripe.com
- **Flutter Stripe Docs:** https://pub.dev/packages/flutter_stripe
- **Backend Logs:** Check terminal running `npm run dev`

---

💡 **Remember:** Never use real credit card information during testing! Always use Stripe's test card numbers.
