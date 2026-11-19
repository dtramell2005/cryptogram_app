#!/usr/bin/env node
const path = require('path');
const https = require('https');
require('dotenv').config({ path: path.join(__dirname, '..', '.env') });

const FIREBASE_API_KEY = process.env.FIREBASE_API_KEY;
const TEST_USER_EMAIL = process.env.TEST_USER_EMAIL || 'testone@testemail.com';
const TEST_USER_PASSWORD = process.env.TEST_USER_PASSWORD || '123456';

if (!FIREBASE_API_KEY) {
  console.error('❌ FIREBASE_API_KEY is required. Set it in backend/.env or as an environment variable.');
  process.exit(1);
}

const postData = JSON.stringify({
  email: TEST_USER_EMAIL,
  password: TEST_USER_PASSWORD,
  returnSecureToken: true,
});

const url = `https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=${FIREBASE_API_KEY}`;
const endpoint = new URL(url);

const options = {
  hostname: endpoint.hostname,
  path: endpoint.pathname + endpoint.search,
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Content-Length': Buffer.byteLength(postData),
  },
};

const req = https.request(options, (res) => {
  let responseBody = '';

  res.on('data', (chunk) => {
    responseBody += chunk;
  });

  res.on('end', () => {
    try {
      const body = JSON.parse(responseBody);
      if (res.statusCode === 200 && body.idToken) {
        console.log('✅ Firebase ID token retrieved successfully.');
        console.log('ID token:');
        console.log(body.idToken);
        console.log('\nYou can now use this token in the Authorization header:');
        console.log(`Authorization: Bearer ${body.idToken}`);
      } else {
        console.error('❌ Failed to get ID token.');
        console.error('Response status:', res.statusCode);
        console.error('Response body:', JSON.stringify(body, null, 2));
      }
    } catch (err) {
      console.error('❌ Failed to parse Firebase response:', err.message);
      console.error(responseBody);
    }
  });
});

req.on('error', (err) => {
  console.error('❌ Request failed:', err.message);
});

req.write(postData);
req.end();
