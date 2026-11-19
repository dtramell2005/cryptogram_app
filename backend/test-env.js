require('dotenv').config();
console.log('🔑 Environment Check:');
console.log('STRIPE_SECRET_KEY:', process.env.STRIPE_SECRET_KEY ? 'SET ✅' : 'NOT SET ❌');
console.log('STRIPE_WEBHOOK_SECRET:', process.env.STRIPE_WEBHOOK_SECRET ? 'SET ✅' : 'NOT SET ❌');
console.log('PORT:', process.env.PORT || 'default 3000');
console.log('NODE_ENV:', process.env.NODE_ENV || 'not set');

if (process.env.STRIPE_SECRET_KEY) {
  console.log('Key starts with:', process.env.STRIPE_SECRET_KEY.substring(0, 15) + '...');
}

console.log('\n✅ Environment test complete!');
