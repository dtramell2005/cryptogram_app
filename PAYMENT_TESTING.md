## Payment Integration Test

To test your payment integration in development mode:

### 1. Update Configuration
First, update the configuration in `lib/services/payment_service.dart`:

```dart
// Replace with your TEST keys (never use live keys in development)
static const String _stripePublishableKey = 'pk_test_YOUR_TEST_PUBLISHABLE_KEY';
static const String _backendUrl = 'https://your-test-backend.herokuapp.com';
```

### 2. Test Card Numbers
Use these test card numbers in Stripe's test mode:

- **Successful Payment:** 4242 4242 4242 4242
- **Declined Payment:** 4000 0000 0000 0002
- **Requires Authentication:** 4000 0025 0000 3155

**Card Details:**
- **Expiry:** Any future date (e.g., 12/25)
- **CVC:** Any 3 digits (e.g., 123)
- **ZIP:** Any 5 digits (e.g., 12345)

### 3. Test the Flow
1. Run your app: `flutter run`
2. Navigate to the Hint Coin Store
3. Try purchasing coins with the test card numbers
4. Verify that:
   - Payment sheet appears correctly
   - Successful payments add coins to the user account
   - Failed payments show appropriate error messages
   - No real money is charged (test mode only)

### 4. Backend Testing
Make sure your backend server is running and accessible. You can test the endpoints directly:

```bash
# Test payment intent creation
curl -X POST https://your-backend.com/create-payment-intent \
  -H "Content-Type: application/json" \
  -d '{
    "amount": 499,
    "currency": "usd",
    "coin_amount": 60,
    "user_email": "test@example.com"
  }'
```

### 5. Webhook Testing
Use Stripe CLI to test webhooks locally:

```bash
# Install Stripe CLI
stripe listen --forward-to localhost:3000/webhook

# Test webhook with sample event
stripe trigger payment_intent.succeeded
```

### 6. Going Live
When ready for production:

1. Replace test keys with live keys
2. Update backend URL to production server
3. Verify bank account is connected to Stripe
4. Test with small real transactions first
5. Monitor Stripe dashboard for successful payments

### 7. Security Checklist
- [ ] Using HTTPS everywhere
- [ ] Backend validates webhook signatures
- [ ] No sensitive keys in client code
- [ ] Payment errors are logged but not exposed to users
- [ ] User accounts properly track coin balances

Remember: Never use real credit card information during testing!
