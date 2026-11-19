// This script sends a dry-run data deletion request to the local backend.
// Usage: set ADMIN_API_KEY and TARGET_EMAIL, then run `node scripts/test-request-deletion.js`

const ADMIN_API_KEY = process.env.ADMIN_API_KEY || 'change_this_to_a_strong_value';
const TARGET_EMAIL = process.env.TARGET_EMAIL || 'reviewer@cryptogramapp.test';
const BACKEND_URL = process.env.BACKEND_URL || 'http://localhost:3000';

(async () => {
  try {
    const resp = await fetch(`${BACKEND_URL}/request-data-deletion`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'x-admin-key': ADMIN_API_KEY,
      },
      body: JSON.stringify({ email: TARGET_EMAIL, dry_run: true })
    });

    const body = await resp.json();
    console.log('Response status:', resp.status);
    console.log('Response body:', JSON.stringify(body, null, 2));
  } catch (err) {
    console.error('Request failed:', err);
  }
})();
