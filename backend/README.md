# Cryptogram Payment Backend

Secure Node.js backend for processing hint coin purchases in the Cryptogram App celebrating Foundational Black Americans.

## Quick Start

### 1. Install Dependencies
```bash
cd backend
npm install
```

### 2. Configure Environment
```bash
# Copy the example environment file
cp .env.example .env

# Edit .env with your actual Stripe keys
# Get keys from: https://dashboard.stripe.com/apikeys
```

### 3. Start Development Server
```bash
npm run dev
```

### 4. Test the Server
```bash
npm test
```

## Endpoints

### Health Check
- **GET** `/health`
- Returns server status and timestamp

### Create Payment Intent
- **POST** `/create-payment-intent`
- Body: `{ amount, currency, coin_amount, user_email, metadata }`
- Returns: `{ id, client_secret, amount, currency }`

### Verify Payment
- **POST** `/verify-payment`
- Body: `{ payment_intent_id }`
- Returns: `{ verified, status, coin_amount, user_email }`

### Webhook Handler
- **POST** `/webhook`
- Handles Stripe webhook events
- Requires valid Stripe signature

### Request Data Deletion (Protected)
- **POST** `/request-data-deletion`
- Protected via `x-admin-key` header or `admin_key` in body matching `ADMIN_API_KEY` env var
- Body: `{ firebase_uid?: string, email?: string, dry_run?: boolean }`
- If `dry_run=true`, the server will only archive the user data into `deleted_users` and will not delete the user. Use for testing.
- On success: `{ success: true, uid, retentionExpiry, dryRun?: true }`

Example curl (dry-run):
```bash
curl -X POST http://localhost:3000/request-data-deletion \
  -H "Content-Type: application/json" \
  -H "x-admin-key: $ADMIN_API_KEY" \
  -d '{"email":"reviewer@cryptogramapp.test","dry_run":true}'
```

Local test script (dry-run):
```bash
cd backend
ADMIN_API_KEY=change_this_to_a_strong_value TARGET_EMAIL=reviewer@cryptogramapp.test BACKEND_URL=http://localhost:3000 npm run test-delete
```

### Request Data Deletion for Authenticated Website Users
- **POST** `/request-data-deletion-user`
- Protected via Firebase ID token in `Authorization: Bearer <idToken>` header
- Body: `{ dry_run?: boolean }`
- Uses the authenticated user’s own Firebase UID to archive and delete their account data
- On success: `{ success: true, uid, retentionExpiry, dryRun?: true }`

Example website client snippet:
```js
import { getAuth } from 'firebase/auth';

async function requestAccountDeletion(apiUrl) {
  const auth = getAuth();
  const user = auth.currentUser;
  if (!user) {
    throw new Error('User must be signed in');
  }

  const idToken = await user.getIdToken();
  const response = await fetch(`${apiUrl}/request-data-deletion-user`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${idToken}`,
    },
    body: JSON.stringify({ dry_run: false }),
  });

  if (!response.ok) {
    const errorBody = await response.json();
    throw new Error(errorBody.message || 'Deletion request failed');
  }

  return response.json();
}
```

If you want to test without deleting yet, set `dry_run: true`.

## Deployment Options

### Heroku (Recommended)
```bash
# Install Heroku CLI, then:
heroku create your-cryptogram-backend
heroku config:set STRIPE_SECRET_KEY=sk_live_your_key
heroku config:set STRIPE_WEBHOOK_SECRET=whsec_your_secret
git push heroku main
```

### Railway
```bash
# Connect your GitHub repo to Railway
# Set environment variables in Railway dashboard
```

### DigitalOcean App Platform
1. Connect GitHub repository
2. Set environment variables
3. Deploy automatically

## Environment Variables

```bash
STRIPE_SECRET_KEY=sk_test_or_sk_live_your_key
STRIPE_WEBHOOK_SECRET=whsec_your_webhook_secret
PORT=3000
NODE_ENV=development_or_production

# Optional (for Firebase Admin operations)
ADMIN_API_KEY=a_strong_random_value_for_endpoint_auth
SERVICE_ACCOUNT_JSON='{"type":"service_account", ... }' # OR set SERVICE_ACCOUNT_PATH=path/to/serviceAccountKey.json
```

## Testing

### Test Cards (Stripe Test Mode)
- **Success:** 4242 4242 4242 4242
- **Decline:** 4000 0000 0000 0002
- **Authentication Required:** 4000 0025 0000 3155

### Test Flow
1. Start server: `npm run dev`
2. Run tests: `npm test`
3. Check endpoints work correctly
4. Test with Flutter app

### Creating a Firebase test user (for website integration)

You can create or update a test Firebase user (and a Firestore `users` document) using the included Node script.

1. Add your Firebase service account to `.env` using either `SERVICE_ACCOUNT_PATH` or `SERVICE_ACCOUNT_JSON`.
2. (Optional) Set environment variables to override defaults:
  - `TEST_USER_EMAIL` (default: `testone@testemail.com`)
  - `TEST_USER_PASSWORD` (default: `123456`)
  - `TEST_USER_NAME` (default: `Test One`)
3. Run the script:

```bash
cd backend
node scripts/create-test-user.js
```

The script will create the Firebase Auth user if missing, update the password if the user exists, and create or merge a Firestore document at `users/{uid}`.

After the script runs, sign in with the test account in your app or on the website to verify the integration.

## Security

- All credit card data handled by Stripe (PCI compliant)
- Webhook signature verification
- Input validation on all endpoints
- CORS enabled for Flutter app
- Environment-based configuration

## Monitoring

- Check Stripe dashboard for payment status
- Server logs show payment events
- Health endpoint for uptime monitoring

## Going Live

1. Replace test keys with live keys
2. Set `NODE_ENV=production`
3. Deploy to production server
4. Update Flutter app with production URL
5. Test with small real transactions
6. Monitor Stripe dashboard for successful transfers

## Support

- Stripe Documentation: https://stripe.com/docs
- Node.js/Express: https://expressjs.com
- Deployment issues: Check platform-specific docs
