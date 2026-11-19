@echo off
echo 🔗 Setting up webhook endpoint for local testing
echo ===============================================

echo.
echo Step 1: Download and install ngrok
echo 👉 Go to: https://ngrok.com/download
echo 👉 Extract ngrok.exe to your PATH or current directory
echo.

echo Step 2: Start your backend server
echo 👉 Make sure your server is running on port 3000
echo.

echo Step 3: Create tunnel with ngrok
echo 👉 Run this command in a new terminal:
echo    ngrok http 3000
echo.

echo Step 4: Get your webhook URL
echo 👉 ngrok will show a URL like: https://abc123.ngrok.io
echo 👉 Your webhook URL will be: https://abc123.ngrok.io/webhook
echo.

echo Step 5: Add webhook in Stripe Dashboard
echo 👉 Go to: https://dashboard.stripe.com/test/webhooks
echo 👉 Click "Add endpoint"
echo 👉 Enter your webhook URL from step 4
echo 👉 Select events: payment_intent.succeeded, payment_intent.payment_failed
echo 👉 Copy the webhook signing secret (starts with whsec_)
echo.

echo Step 6: Update your .env file
echo 👉 Add the webhook secret:
echo    STRIPE_WEBHOOK_SECRET=whsec_your_actual_secret
echo.

echo Step 7: Restart your server
echo 👉 Stop your server (Ctrl+C)
echo 👉 Start it again: node "c:\development\project\cryptogram_app\backend\server.js"
echo.

echo 🎯 Quick Test Commands:
echo curl -X POST http://localhost:3000/health
echo.

pause
