const http = require('http');

// Test the server health endpoint
function testHealthEndpoint() {
  const options = {
    hostname: 'localhost',
    port: 3000,
    path: '/health',
    method: 'GET',
    headers: {
      'Content-Type': 'application/json',
    },
  };

  console.log('🧪 Testing server health...');

  const req = http.request(options, (res) => {
    let data = '';

    res.on('data', (chunk) => {
      data += chunk;
    });

    res.on('end', () => {
      if (res.statusCode === 200) {
        console.log('✅ Health check passed');
        console.log('Response:', JSON.parse(data));
        testPaymentIntent();
      } else {
        console.log('❌ Health check failed');
        console.log('Status:', res.statusCode);
        console.log('Response:', data);
      }
    });
  });

  req.on('error', (error) => {
    console.log('❌ Connection error:', error.message);
    console.log('Make sure the server is running: npm start');
  });

  req.end();
}

// Test payment intent creation
function testPaymentIntent() {
  const testData = JSON.stringify({
    amount: 499, // $4.99 for value pack
    currency: 'usd',
    coin_amount: 60,
    user_email: 'test@example.com',
    metadata: {
      test: true,
    },
  });

  const options = {
    hostname: 'localhost',
    port: 3000,
    path: '/create-payment-intent',
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Content-Length': Buffer.byteLength(testData),
    },
  };

  console.log('\n🧪 Testing payment intent creation...');

  const req = http.request(options, (res) => {
    let data = '';

    res.on('data', (chunk) => {
      data += chunk;
    });

    res.on('end', () => {
      if (res.statusCode === 200) {
        console.log('✅ Payment intent creation test passed');
        const response = JSON.parse(data);
        console.log('Payment Intent ID:', response.id);
        console.log('Amount:', `$${(response.amount / 100).toFixed(2)}`);
        
        // Test verification with the created payment intent
        if (response.id) {
          testPaymentVerification(response.id);
        }
      } else {
        console.log('❌ Payment intent creation test failed');
        console.log('Status:', res.statusCode);
        console.log('Response:', data);
        
        if (res.statusCode === 500) {
          console.log('\n💡 This likely means your Stripe keys are not configured.');
          console.log('   1. Copy .env.example to .env');
          console.log('   2. Add your actual Stripe test keys');
          console.log('   3. Restart the server');
        }
      }
    });
  });

  req.on('error', (error) => {
    console.log('❌ Request error:', error.message);
  });

  req.write(testData);
  req.end();
}

// Test payment verification
function testPaymentVerification(paymentIntentId) {
  const testData = JSON.stringify({
    payment_intent_id: paymentIntentId,
  });

  const options = {
    hostname: 'localhost',
    port: 3000,
    path: '/verify-payment',
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Content-Length': Buffer.byteLength(testData),
    },
  };

  console.log('\n🧪 Testing payment verification...');

  const req = http.request(options, (res) => {
    let data = '';

    res.on('data', (chunk) => {
      data += chunk;
    });

    res.on('end', () => {
      if (res.statusCode === 200 || res.statusCode === 400) {
        const response = JSON.parse(data);
        if (response.verified) {
          console.log('✅ Payment verification test passed');
        } else {
          console.log('ℹ️  Payment verification returned false (expected for test)');
          console.log('   Status:', response.status);
        }
        console.log('\n🎉 All backend tests completed!');
        console.log('\n📱 Next steps:');
        console.log('   1. Update your Flutter app with this backend URL');
        console.log('   2. Test with the Flutter app using Stripe test cards');
        console.log('   3. Deploy to production when ready');
      } else {
        console.log('❌ Payment verification test failed');
        console.log('Status:', res.statusCode);
        console.log('Response:', data);
      }
    });
  });

  req.on('error', (error) => {
    console.log('❌ Request error:', error.message);
  });

  req.write(testData);
  req.end();
}

// Run the tests
console.log('🚀 Testing Cryptogram Payment Backend');
console.log('=====================================');
testHealthEndpoint();
