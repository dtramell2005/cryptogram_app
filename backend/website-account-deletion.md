# Website Account Deletion Integration for Cryptogram App

This document shows how to wire your website account deletion form into the backend `/request-data-deletion-user` endpoint using Firebase Authentication.

## Overview

The flow is:
1. User signs in on your website using Firebase Authentication.
2. The website obtains the current user's Firebase ID token.
3. The website calls the backend endpoint `/request-data-deletion-user`.
4. The backend verifies the ID token, archives the user data, and deletes the account.

This is the recommended secure flow for a WordPress website or any web frontend.

## Prerequisites

- Your website must use Firebase Authentication for the app login flow.
- Your backend must be configured with Firebase Admin (`SERVICE_ACCOUNT_JSON` or `SERVICE_ACCOUNT_PATH`).
- Your backend must be running and reachable from the website.
- The website page should load the Firebase Web SDK.

## Example HTML + JavaScript for WordPress or plain web page

Use a WordPress Custom HTML block or your page builder's raw HTML widget.

```html
<!-- Add Firebase JS SDK scripts (update versions as needed) -->
<script src="https://www.gstatic.com/firebasejs/10.11.0/firebase-app-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.11.0/firebase-auth-compat.js"></script>

<div id="deletion-flow">
  <div id="signed-out-message" style="display:none;">
    <p>Please sign in to delete your account.</p>
  </div>

  <div id="signed-in-message" style="display:none;">
    <p>You are signed in as <span id="user-email"></span>.</p>
    <button id="start-deletion-button">Request Account Deletion</button>
  </div>

  <div id="confirmation-message" style="display:none;">
    <p>Are you sure you want to delete your account? This action cannot be undone.</p>
    <button id="confirm-deletion-button">Yes, delete my account</button>
    <button id="cancel-deletion-button">Cancel</button>
  </div>

  <div id="status-message" style="display:none; color: green;"></div>
  <div id="error-message" style="display:none; color: red;"></div>
</div>

<script>
  const firebaseConfig = {
    apiKey: 'YOUR_FIREBASE_API_KEY',
    authDomain: 'YOUR_FIREBASE_AUTH_DOMAIN',
    projectId: 'YOUR_FIREBASE_PROJECT_ID',
    // Add additional config values if needed
  };

  firebase.initializeApp(firebaseConfig);
  const auth = firebase.auth();

  const signedOutMessage = document.getElementById('signed-out-message');
  const signedInMessage = document.getElementById('signed-in-message');
  const confirmationMessage = document.getElementById('confirmation-message');
  const statusMessage = document.getElementById('status-message');
  const errorMessage = document.getElementById('error-message');
  const userEmailSpan = document.getElementById('user-email');
  const startButton = document.getElementById('start-deletion-button');
  const confirmButton = document.getElementById('confirm-deletion-button');
  const cancelButton = document.getElementById('cancel-deletion-button');

  const backendUrl = 'https://your-backend-domain.com';

  function showElement(el) {
    el.style.display = 'block';
  }

  function hideElement(el) {
    el.style.display = 'none';
  }

  function setStatus(text) {
    statusMessage.textContent = text;
    showElement(statusMessage);
  }

  function setError(text) {
    errorMessage.textContent = text;
    showElement(errorMessage);
  }

  function clearMessages() {
    hideElement(statusMessage);
    hideElement(errorMessage);
    statusMessage.textContent = '';
    errorMessage.textContent = '';
  }

  auth.onAuthStateChanged((user) => {
    clearMessages();
    if (user) {
      userEmailSpan.textContent = user.email || 'your account';
      hideElement(signedOutMessage);
      showElement(signedInMessage);
      hideElement(confirmationMessage);
    } else {
      hideElement(signedInMessage);
      hideElement(confirmationMessage);
      showElement(signedOutMessage);
    }
  });

  startButton.addEventListener('click', () => {
    hideElement(signedInMessage);
    showElement(confirmationMessage);
  });

  cancelButton.addEventListener('click', () => {
    hideElement(confirmationMessage);
    showElement(signedInMessage);
  });

  confirmButton.addEventListener('click', async () => {
    clearMessages();
    const user = auth.currentUser;
    if (!user) {
      setError('Please sign in before requesting account deletion.');
      return;
    }

    try {
      const idToken = await user.getIdToken();
      setStatus('Submitting account deletion request...');

      const response = await fetch(`${backendUrl}/request-data-deletion-user`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${idToken}`,
        },
        body: JSON.stringify({ dry_run: false }),
      });

      const body = await response.json();
      if (!response.ok) {
        throw new Error(body.message || 'Failed to submit deletion request.');
      }

      setStatus('Your account deletion request was submitted successfully.');
      hideElement(confirmationMessage);
    } catch (err) {
      setError(err.message || 'Account deletion request failed.');
      console.error(err);
    }
  });
</script>
```

## WordPress integration notes

- Place the HTML/JS block on the page for account deletion.
- Use the Firebase Web SDK scripts and your actual Firebase configuration values.
- Replace `https://your-backend-domain.com` with the real backend URL.
- The user must already be signed in with Firebase Authentication for this to work.

## Confirm deletion page variant

If you want a separate confirmation page, use the same JavaScript but render only the confirmation section. Example:

```html
<div id="confirm-deletion-page">
  <h2>Confirm Account Deletion</h2>
  <p>Deleting your account will remove your profile and game progress from our service.</p>
  <button id="confirm-deletion-button">Delete my account</button>
  <button id="cancel-deletion-button">Cancel</button>
  <div id="status-message" style="display:none;color:green"></div>
  <div id="error-message" style="display:none;color:red"></div>
</div>
```

The JavaScript remains the same. When the user taps the delete button, the site sends the request through the authenticated backend endpoint.

## Dry-run testing

To verify the flow without performing deletion, change the body to:

```js
body: JSON.stringify({ dry_run: true }),
```

This will create the archive record and return success without deleting the Firebase Auth user.

## Additional recommendation

- Add a final confirmation step, such as a checkbox: “I understand this action cannot be undone.”
- Add a message that the user must be signed in before they can delete their account.
- If you want, I can also provide a WordPress shortcode / plugin-style version of this form.
