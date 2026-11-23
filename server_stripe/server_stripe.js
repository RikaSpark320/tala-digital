/**
 * server_stripe.js — Backend mínimo local para Tala Digital (Stripe MODO PRUEBA, MXN)
 *
 * Corre gratis en tu PC durante la demo (no requiere Cloud Functions ni plan Blaze):
 *   cd server_stripe
 *   npm install
 *   cp .env.example .env      (y pega tu sk_test_...)
 *   npm start
 *
 * Endpoints:
 *   GET  /health
 *   POST /create-payment-intent   { amount (centavos), concepto, referencia, email }
 *   GET  /payment-intent/:id      -> { id, status, amount, currency }
 */
require('dotenv').config();

const express = require('express');
const cors = require('cors');
const os = require('os');
const Stripe = require('stripe');

const SECRET = process.env.STRIPE_SECRET_KEY || '';
const PORT = Number(process.env.PORT || 4242);

if (!SECRET.startsWith('sk_test_')) {
  console.error('\n[ERROR] STRIPE_SECRET_KEY debe ser una llave de PRUEBA (sk_test_...). Revisa server_stripe/.env\n');
  process.exit(1);
}

const stripe = new Stripe(SECRET);
const app = express();

app.use(cors());
app.use(express.json({ limit: '100kb' }));

app.use((req, _res, next) => {
  console.log(`[${new Date().toLocaleTimeString('es-MX')}] ${req.method} ${req.path}`);
  next();
});

app.get('/health', (_req, res) => {
  res.json({ ok: true, servicio: 'Tala Digital - Stripe (modo prueba)', moneda: 'mxn' });
});

app.post('/create-payment-intent', async (req, res) => {
  try {
    const { amount, concepto, referencia, email } = req.body || {};
    const centavos = Number(amount);

    // Stripe exige un mínimo de $10.00 MXN (1000 centavos)
    if (!Number.isInteger(centavos) || centavos < 1000) {
      return res.status(400).json({ error: 'Monto inválido. El mínimo es $10.00 MXN.' });
    }
    if (centavos > 99999999) {
      return res.status(400).json({ error: 'Monto excede el máximo permitido.' });
    }

    const paymentIntent = await stripe.paymentIntents.create({
      amount: centavos,
      currency: 'mxn',
      automatic_payment_methods: { enabled: true },
      description: String(concepto || 'Pago Gobierno Municipal de Tala').slice(0, 200),
      receipt_email: typeof email === 'string' && email.includes('@') ? email : undefined,
      metadata: {
        referencia: String(referencia || '').slice(0, 200),
        municipio: 'Tala, Jalisco',
        app: 'Tala Digital',
      },
    });

    console.log(`   -> PaymentIntent ${paymentIntent.id} por $${(centavos / 100).toFixed(2)} MXN`);
    res.json({ clientSecret: paymentIntent.client_secret, paymentIntentId: paymentIntent.id });
  } catch (err) {
    console.error('   !! Error Stripe:', err.message);
    res.status(500).json({ error: err.message });
  }
});

app.get('/payment-intent/:id', async (req, res) => {
  try {
    const pi = await stripe.paymentIntents.retrieve(req.params.id);
    res.json({ id: pi.id, status: pi.status, amount: pi.amount, currency: pi.currency });
  } catch (err) {
    res.status(404).json({ error: err.message });
  }
});

app.listen(PORT, '0.0.0.0', () => {
  const ips = Object.values(os.networkInterfaces())
    .flat()
    .filter((i) => i && i.family === 'IPv4' && !i.internal)
    .map((i) => i.address);
  console.log('\n=== Tala Digital · Servidor Stripe (MODO PRUEBA) ===');
  console.log(`Emulador Android:  http://10.0.2.2:${PORT}`);
  ips.forEach((ip) => console.log(`Celular en Wi-Fi:  http://${ip}:${PORT}`));
  console.log('Tarjeta de prueba: 4242 4242 4242 4242 · fecha futura · CVC cualquiera\n');
});
