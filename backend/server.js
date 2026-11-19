const express = require('express');
const cors = require('cors');
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '.env') });
const stripe = require('stripe')(process.env.STRIPE_SECRET_KEY);
// Firebase Admin for server-side user/firestore operations (data deletion, archival)
const admin = require('firebase-admin');
const app = express();

// Middleware
app.use(cors());
app.use(express.json());

// Initialize Firebase Admin if credentials provided
try {
  if (process.env.SERVICE_ACCOUNT_JSON) {
    const serviceAccount = JSON.parse(process.env.SERVICE_ACCOUNT_JSON);
    admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
    console.log('✅ Firebase Admin initialized from SERVICE_ACCOUNT_JSON');
  } else if (process.env.SERVICE_ACCOUNT_PATH) {
    const saPath = path.join(__dirname, process.env.SERVICE_ACCOUNT_PATH);
    admin.initializeApp({ credential: admin.credential.cert(require(saPath)) });
    console.log('✅ Firebase Admin initialized from SERVICE_ACCOUNT_PATH');
  } else {
    console.log('⚠️ Firebase Admin not initialized: set SERVICE_ACCOUNT_JSON or SERVICE_ACCOUNT_PATH to enable server-side user management');
  }
} catch (err) {
  console.error('❌ Failed to initialize Firebase Admin:', err.message);
}

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ status: 'OK', timestamp: new Date().toISOString() });
});

// Create payment intent for hint coin purchases
app.post('/create-payment-intent', async (req, res) => {
  try {
    const { amount, currency, coin_amount, user_email, metadata } = req.body;

    // Validate input
    if (!amount || !currency || !coin_amount || !user_email) {
      return res.status(400).json({ 
        error: 'Missing required fields: amount, currency, coin_amount, user_email' 
      });
    }

    // Create payment intent
    const paymentIntent = await stripe.paymentIntents.create({
      amount: Math.round(amount), // Ensure integer
      currency: currency.toLowerCase(),
      metadata: {
        ...metadata,
        coin_amount: coin_amount.toString(),
        user_email: user_email,
        app: 'cryptogram_foundational_black_americans',
        product: 'hint_coins',
      },
      receipt_email: user_email,
      description: `${coin_amount} hint coins for Cryptogram App`,
    });

    console.log(`✅ Payment intent created: ${paymentIntent.id} for ${coin_amount} coins`);

    res.json({
      id: paymentIntent.id,
      client_secret: paymentIntent.client_secret,
      amount: paymentIntent.amount,
      currency: paymentIntent.currency,
    });

  } catch (error) {
    console.error('❌ Error creating payment intent:', error);
    res.status(500).json({ 
      error: 'Failed to create payment intent',
      message: error.message 
    });
  }
});

// Verify payment completion
app.post('/verify-payment', async (req, res) => {
  try {
    const { payment_intent_id } = req.body;

    if (!payment_intent_id) {
      return res.status(400).json({ error: 'Missing payment_intent_id' });
    }

    const paymentIntent = await stripe.paymentIntents.retrieve(payment_intent_id);
    
    if (paymentIntent.status === 'succeeded') {
      console.log(`✅ Payment verified: ${payment_intent_id}`);
      res.json({ 
        verified: true, 
        status: paymentIntent.status,
        coin_amount: paymentIntent.metadata.coin_amount,
        user_email: paymentIntent.metadata.user_email,
      });
    } else {
      console.log(`⚠️ Payment not succeeded: ${payment_intent_id} - Status: ${paymentIntent.status}`);
      res.status(400).json({ 
        verified: false, 
        status: paymentIntent.status 
      });
    }

  } catch (error) {
    console.error('❌ Error verifying payment:', error);
    res.status(500).json({ 
      error: 'Failed to verify payment',
      message: error.message 
    });
  }
});

// Webhook handler for payment events
app.post('/webhook', express.raw({ type: 'application/json' }), (req, res) => {
  const sig = req.headers['stripe-signature'];
  let event;

  try {
    event = stripe.webhooks.constructEvent(
      req.body, 
      sig, 
      process.env.STRIPE_WEBHOOK_SECRET
    );
  } catch (err) {
    console.log(`❌ Webhook signature verification failed:`, err.message);
    return res.status(400).send(`Webhook Error: ${err.message}`);
  }

  // Handle the event
  switch (event.type) {
    case 'payment_intent.succeeded':
      const paymentIntent = event.data.object;
      console.log(`🎉 Payment succeeded: ${paymentIntent.id}`);
      console.log(`   User: ${paymentIntent.metadata.user_email}`);
      console.log(`   Coins: ${paymentIntent.metadata.coin_amount}`);
      console.log(`   Amount: $${(paymentIntent.amount / 100).toFixed(2)}`);
      
      // Here you could update your database to add coins to the user's account
      // await updateUserCoins(paymentIntent.metadata.user_email, paymentIntent.metadata.coin_amount);
      
      break;

    case 'payment_intent.payment_failed':
      const failedPayment = event.data.object;
      console.log(`❌ Payment failed: ${failedPayment.id}`);
      console.log(`   User: ${failedPayment.metadata.user_email}`);
      console.log(`   Reason: ${failedPayment.last_payment_error?.message || 'Unknown'}`);
      break;

    default:
      console.log(`ℹ️ Unhandled event type: ${event.type}`);
  }

  res.json({ received: true });
});

async function archiveAndDeleteUser(uid, dryRun = false) {
  if (!admin || !admin.apps || admin.apps.length === 0) {
    throw new Error('Firebase Admin not initialized on server');
  }

  const firestore = admin.firestore();
  const userDocRef = firestore.collection('users').doc(uid);
  const userDoc = await userDocRef.get();

  const now = new Date();
  const retentionYears = 7;
  const retentionExpiry = new Date(now.getTime() + retentionYears * 365 * 24 * 60 * 60 * 1000);

  const archiveRef = firestore.collection('deleted_users').doc(`${uid}_${now.getTime()}`);
  const archiveData = {
    archivedAt: now.toISOString(),
    retentionExpiry: retentionExpiry.toISOString(),
    firebase_uid: uid,
    source: 'user_deletion_request',
    userData: userDoc.exists ? userDoc.data() : null,
  };

  await archiveRef.set(archiveData);

  if (dryRun) {
    console.log(`🧾 Dry-run archive created for user ${uid}; retentionExpiry=${retentionExpiry.toISOString()}`);
    return { success: true, uid, retentionExpiry: retentionExpiry.toISOString(), dryRun: true };
  }

  if (userDoc.exists) {
    await userDocRef.delete();
  }

  await admin.auth().deleteUser(uid);
  console.log(`🗑️ Archived and deleted user ${uid}; retentionExpiry=${retentionExpiry.toISOString()}`);

  return { success: true, uid, retentionExpiry: retentionExpiry.toISOString() };
}

/**
 * Request data deletion (protected)
 * Expected body: { firebase_uid?: string, email?: string }
 * Requires header: x-admin-key matching process.env.ADMIN_API_KEY
 * Behavior: archive user data into `deleted_users` with a retentionExpiry (7 years),
 * then delete Firebase Auth user and remove Firestore `users/{uid}` document.
 */
app.post('/request-data-deletion', async (req, res) => {
  const adminKey = req.headers['x-admin-key'] || req.body.admin_key;
  if (!process.env.ADMIN_API_KEY || adminKey !== process.env.ADMIN_API_KEY) {
    return res.status(403).json({ error: 'Forbidden: invalid admin key' });
  }

  try {
    const { firebase_uid, email } = req.body;
    let uid = firebase_uid;

    if (!uid && !email) {
      return res.status(400).json({ error: 'Provide firebase_uid or email' });
    }

    if (!uid && email) {
      const userRecord = await admin.auth().getUserByEmail(email);
      uid = userRecord.uid;
    }

    const dryRun = req.body.dry_run === true || req.query.dry_run === 'true';
    const result = await archiveAndDeleteUser(uid, dryRun);
    res.json(result);
  } catch (err) {
    console.error('❌ Error processing data deletion request:', err);
    res.status(500).json({ error: 'Failed to process data deletion', message: err.message });
  }
});

/**
 * Request data deletion for authenticated website users.
 * Expected Authorization header: Bearer <Firebase ID token>
 * Body: { dry_run?: boolean }
 */
app.post('/request-data-deletion-user', async (req, res) => {
  if (!admin || !admin.apps || admin.apps.length === 0) {
    return res.status(500).json({ error: 'Firebase Admin not initialized on server' });
  }

  const authHeader = req.header('Authorization') || '';
  const idToken = authHeader.startsWith('Bearer ') ? authHeader.substring(7) : null;
  if (!idToken) {
    return res.status(401).json({ error: 'Missing Authorization token' });
  }

  try {
    const decodedToken = await admin.auth().verifyIdToken(idToken);
    const uid = decodedToken.uid;
    const dryRun = req.body.dry_run === true || req.query.dry_run === 'true';
    const result = await archiveAndDeleteUser(uid, dryRun);
    res.json(result);
  } catch (err) {
    console.error('❌ Error processing authenticated data deletion request:', err);
    res.status(401).json({ error: 'Invalid or expired ID token', message: err.message });
  }
});

// Error handling middleware
app.use((error, req, res, next) => {
  console.error('❌ Server error:', error);
  res.status(500).json({ 
    error: 'Internal server error',
    message: process.env.NODE_ENV === 'development' ? error.message : 'Something went wrong'
  });
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({ error: 'Endpoint not found' });
});

const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`🚀 Cryptogram Payment Server running on port ${PORT}`);
  console.log(`📊 Health check: http://localhost:${PORT}/health`);
  console.log(`🔐 Environment: ${process.env.NODE_ENV || 'development'}`);
  
  if (!process.env.STRIPE_SECRET_KEY) {
    console.log('⚠️  WARNING: STRIPE_SECRET_KEY not set');
  }
  if (!process.env.STRIPE_WEBHOOK_SECRET) {
    console.log('⚠️  WARNING: STRIPE_WEBHOOK_SECRET not set');
  }
});

module.exports = app;
