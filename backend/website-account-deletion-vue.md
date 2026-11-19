# Vue Account Deletion Component

This Vue component can be used in a Vue 3 app to request account deletion via `/request-data-deletion-user`.

```vue
<template>
  <div>
    <div v-if="!user">
      <p>Please sign in to delete your account.</p>
    </div>
    <div v-else>
      <p>You are signed in as <strong>{{ user.email }}</strong>.</p>
      <div v-if="!confirming">
        <button @click="startDeletion">Request Account Deletion</button>
      </div>
      <div v-else>
        <p>Are you sure you want to delete your account? This action cannot be undone.</p>
        <button @click="confirmDeletion">Yes, delete my account</button>
        <button @click="cancelDeletion">Cancel</button>
      </div>
      <p v-if="status" style="color: green;">{{ status }}</p>
      <p v-if="error" style="color: red;">{{ error }}</p>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue';
import { getAuth } from 'firebase/auth';

const props = defineProps({
  backendUrl: { type: String, required: true },
});

const user = ref(null);
const confirming = ref(false);
const status = ref('');
const error = ref('');

const auth = getAuth();

onMounted(() => {
  auth.onAuthStateChanged((currentUser) => {
    user.value = currentUser;
  });
});

const startDeletion = () => {
  confirming.value = true;
  status.value = '';
  error.value = '';
};

const cancelDeletion = () => {
  confirming.value = false;
};

const confirmDeletion = async () => {
  if (!user.value) {
    error.value = 'You must be signed in to delete your account.';
    return;
  }

  try {
    const idToken = await user.value.getIdToken();
    status.value = 'Submitting account deletion request...';
    error.value = '';

    const response = await fetch(`${props.backendUrl}/request-data-deletion-user`, {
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

    status.value = 'Your account deletion request was submitted successfully.';
    confirming.value = false;
  } catch (err) {
    error.value = err.message || 'Account deletion request failed.';
    status.value = '';
  }
};
</script>
