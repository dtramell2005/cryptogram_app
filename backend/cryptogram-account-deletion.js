(function () {
  function show(el) {
    if (el) el.style.display = 'block';
  }

  function hide(el) {
    if (el) el.style.display = 'none';
  }

  function setText(el, text) {
    if (el) el.textContent = text;
  }

  function init() {
    if (!window.CryptogramDeletionConfig) {
      console.error('CryptogramDeletionConfig not found');
      return;
    }

    const firebaseConfig = window.CryptogramDeletionConfig.firebaseConfig;
    if (!firebaseConfig || !firebaseConfig.apiKey) {
      console.error('Firebase config missing for Cryptogram account deletion');
      return;
    }

    const backendUrl = window.CryptogramDeletionConfig.backendUrl;
    if (!backendUrl) {
      console.error('Backend URL missing for Cryptogram account deletion');
      return;
    }

    firebase.initializeApp(firebaseConfig);
    const auth = firebase.auth();

    const signedOutMessage = document.getElementById('cad-signed-out-message');
    const signedInMessage = document.getElementById('cad-signed-in-message');
    const confirmationMessage = document.getElementById('cad-confirmation-message');
    const statusMessage = document.getElementById('cad-status-message');
    const errorMessage = document.getElementById('cad-error-message');
    const userEmailSpan = document.getElementById('cad-user-email');
    const startButton = document.getElementById('cad-start-button');
    const confirmButton = document.getElementById('cad-confirm-button');
    const cancelButton = document.getElementById('cad-cancel-button');

    function clearMessages() {
      hide(statusMessage);
      hide(errorMessage);
      setText(statusMessage, '');
      setText(errorMessage, '');
    }

    function setStatus(text) {
      setText(statusMessage, text);
      show(statusMessage);
      hide(errorMessage);
    }

    function setError(text) {
      setText(errorMessage, text);
      show(errorMessage);
      hide(statusMessage);
    }

    auth.onAuthStateChanged(function (user) {
      clearMessages();
      if (user) {
        setText(userEmailSpan, user.email || 'your account');
        show(signedInMessage);
        hide(signedOutMessage);
        hide(confirmationMessage);
      } else {
        hide(signedInMessage);
        hide(confirmationMessage);
        show(signedOutMessage);
      }
    });

    if (startButton) {
      startButton.addEventListener('click', function () {
        hide(signedInMessage);
        show(confirmationMessage);
      });
    }

    if (cancelButton) {
      cancelButton.addEventListener('click', function () {
        hide(confirmationMessage);
        show(signedInMessage);
      });
    }

    if (confirmButton) {
      confirmButton.addEventListener('click', async function () {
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
          hide(confirmationMessage);
        } catch (err) {
          setError(err.message || 'Account deletion request failed.');
          console.error(err);
        }
      });
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();