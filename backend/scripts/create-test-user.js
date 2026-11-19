#!/usr/bin/env node
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '..', '.env') });
const admin = require('firebase-admin');

function initFirebaseAdmin() {
  if (admin.apps && admin.apps.length) return;

  if (process.env.SERVICE_ACCOUNT_JSON) {
    const serviceAccount = JSON.parse(process.env.SERVICE_ACCOUNT_JSON);
    admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
    console.log('✅ Firebase Admin initialized from SERVICE_ACCOUNT_JSON');
  } else if (process.env.SERVICE_ACCOUNT_PATH) {
    const saPath = path.join(__dirname, '..', process.env.SERVICE_ACCOUNT_PATH);
    admin.initializeApp({ credential: admin.credential.cert(require(saPath)) });
    console.log('✅ Firebase Admin initialized from SERVICE_ACCOUNT_PATH');
  } else {
    console.error('❌ Firebase Admin not initialized: set SERVICE_ACCOUNT_JSON or SERVICE_ACCOUNT_PATH in .env');
    process.exit(1);
  }
}

async function createOrUpdateTestUser() {
  initFirebaseAdmin();

  const email = process.env.TEST_USER_EMAIL || 'testone@testemail.com';
  const password = process.env.TEST_USER_PASSWORD || '123456';
  const displayName = process.env.TEST_USER_NAME || 'Test One';

  try {
    let userRecord = null;
    try {
      userRecord = await admin.auth().getUserByEmail(email);
      console.log(`ℹ️ User already exists: uid=${userRecord.uid}`);
      // Update password (admin can update password)
      await admin.auth().updateUser(userRecord.uid, { password, displayName });
      console.log('🔑 Updated existing user password and displayName');
    } catch (err) {
      if (err.code && err.code === 'auth/user-not-found') {
        userRecord = await admin.auth().createUser({ email, password, displayName });
        console.log(`✅ Created user: uid=${userRecord.uid}`);
      } else {
        throw err;
      }
    }

    // Ensure Firestore user document exists
    const firestore = admin.firestore();
    const userDocRef = firestore.collection('users').doc(userRecord.uid);
    const now = new Date().toISOString();
    await userDocRef.set({
      firebase_uid: userRecord.uid,
      name: displayName,
      email: email,
      avatar: 'default',
      createdAt: now,
    }, { merge: true });

    console.log('📄 Firestore user document created/updated');
    console.log('\nTest user ready:');
    console.log(`  Email: ${email}`);
    console.log(`  Password: ${password}`);
    console.log(`  UID: ${userRecord.uid}`);
    console.log('\nYou can now sign in with this account in the app or website.');
  } catch (err) {
    console.error('❌ Failed to create/update test user:', err);
    process.exit(1);
  }
}

createOrUpdateTestUser();
