# 🔗 Webhook Endpoint Setup Guide

## Step 1: Create Webhook in Stripe Dashboard

### Go to Stripe Webhooks
1. Open [Stripe Dashboard](https://dashboard.stripe.com/test/webhooks)
2. Click **"Add endpoint"**

### Configure Your Webhook
**Endpoint URL:** 
For local testing, you'll need to use a tunneling service since Stripe can't reach localhost. Here are your options:

#### Option A: Use ngrok (Recommended for testing)
```bash
# Install ngrok from https://ngrok.com
# Then run this command:
ngrok http 3000

# This will give you a URL like: https://abc123.ngrok.io
# Use this URL + /webhook: https://abc123.ngrok.io/webhook
```

#### Option B: Use a deployed server
If you deploy your backend to Heroku, Railway, etc., use:
```
https://your-app-name.herokuapp.com/webhook
```

### Events to Select
Select these events in Stripe dashboard:
- ✅ `payment_intent.succeeded`
- ✅ `payment_intent.payment_failed`
- ✅ `payment_intent.canceled`

### Get Webhook Secret
1. After creating the webhook, click on it
2. Go to **"Signing secret"** section
3. Click **"Reveal"** 
4. Copy the secret (starts with `whsec_`)

## Step 2: Update Your Configuration

Add the webhook secret to your `.env` file:
