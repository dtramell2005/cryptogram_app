# React Account Deletion Component

Use this component in a React app or page to request account deletion via `/request-data-deletion-user`.

```jsx
import { useState, useEffect } from 'react';
import { getAuth } from 'firebase/auth';

export default function AccountDeletion({ backendUrl }) {
  const [user, setUser] = useState(null);
  const [status, setStatus] = useState('');
  const [error, setError] = useState('');
  const [confirming, setConfirming] = useState(false);

  useEffect(() => {
    const auth = getAuth();
    const unsubscribe = auth.onAuthStateChanged((user) => {
      setUser(user);
    });
    return unsubscribe;
  }, []);

  const handleRequestDeletion = () => {
    setConfirming(true);
    setStatus('');
    setError('');
  };

  const handleCancel = () => {
    setConfirming(false);
  };

  const handleConfirm = async () => {
    if (!user) {
      setError('You must be signed in to delete your account.');
      return;
    }

    try {
      const idToken = await user.getIdToken();
      setStatus('Submitting account deletion request...');
      setError('');

      const response = await fetch(`${backendUrl}/request-data-deletion-user`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${idToken}`,
        },
        body: JSON.stringify({ dry_run: false }),
      });

      const data = await response.json();
      if (!response.ok) {
        throw new Error(data.message || 'Deletion request failed');
      }

      setStatus('Your account deletion request was submitted successfully.');
      setConfirming(false);
    } catch (err) {
      setError(err.message || 'Account deletion request failed.');
      setStatus('');
    }
  };

  if (!user) {
    return <p>Please sign in to delete your account.</p>;
  }

  return (
    <div>
      <p>You are signed in as <strong>{user.email}</strong>.</p>
      {!confirming ? (
        <button onClick={handleRequestDeletion}>Request Account Deletion</button>
      ) : (
        <div>
          <p>Are you sure you want to delete your account? This action cannot be undone.</p>
          <button onClick={handleConfirm}>Yes, delete my account</button>
          <button onClick={handleCancel}>Cancel</button>
        </div>
      )}
      {status && <p style={{ color: 'green' }}>{status}</p>}
      {error && <p style={{ color: 'red' }}>{error}</p>}
    </div>
  );
}
```

### Usage

```jsx
import AccountDeletion from './AccountDeletion';

function DeleteAccountPage() {
  return <AccountDeletion backendUrl="https://your-backend-domain.com" />;
}
```
