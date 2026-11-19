@echo off
echo 🚀 Setting up Cryptogram Payment Backend
echo =======================================

REM Navigate to backend directory
cd backend

REM Check if Node.js is installed
node --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Node.js is not installed. Please install Node.js from https://nodejs.org/
    pause
    exit /b 1
)

echo ✅ Node.js found
node --version

REM Install dependencies
echo 📦 Installing dependencies...
npm install

REM Check if .env exists
if not exist .env (
    echo ⚙️  Creating .env file from template...
    copy .env.example .env
    echo 📝 Please edit .env file with your actual Stripe keys
    echo    Get keys from: https://dashboard.stripe.com/apikeys
) else (
    echo ✅ .env file already exists
)

echo.
echo 🎯 Setup complete! Next steps:
echo.
echo 1. Edit backend\.env with your Stripe keys:
echo    STRIPE_SECRET_KEY=sk_test_your_actual_key
echo    STRIPE_WEBHOOK_SECRET=whsec_your_webhook_secret
echo.
echo 2. Start the development server:
echo    cd backend
echo    npm run dev
echo.
echo 3. Test the server:
echo    npm test
echo.
echo 4. Update Flutter app payment_service.dart:
echo    _stripePublishableKey = 'pk_test_your_publishable_key'
echo    _backendUrl = 'http://localhost:3000'
echo.
echo 5. Test payments with Flutter app using test cards
echo.
echo 🔗 Useful links:
echo    Stripe Dashboard: https://dashboard.stripe.com
echo    Test Cards: https://stripe.com/docs/testing#cards

pause
