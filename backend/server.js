require('dotenv').config();
const express = require('express');
const cors = require('cors');
const twilio = require('twilio');

const app = express();
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: false }));

const {
  TWILIO_ACCOUNT_SID,
  TWILIO_API_KEY_SID,
  TWILIO_API_KEY_SECRET,
  TWILIO_PHONE_NUMBER,
  TWILIO_TWIML_APP_SID,
  PORT = 3000,
} = process.env;

// ─────────────────────────────────────────────────────────────
// GET /health  →  simple health check
// ─────────────────────────────────────────────────────────────
app.get('/health', (req, res) => {
  res.json({ status: 'ok', service: 'ringamo-backend', time: new Date().toISOString() });
});

// ─────────────────────────────────────────────────────────────
// POST /token  →  returns a Twilio Access Token for the device
//   Body (optional): { identity: "user123" }
// ─────────────────────────────────────────────────────────────
app.post('/token', (req, res) => {
  try {
    const identity = req.body.identity || 'ringamo_user';

    const AccessToken = twilio.jwt.AccessToken;
    const VoiceGrant = AccessToken.VoiceGrant;

    const voiceGrant = new VoiceGrant({
      outgoingApplicationSid: TWILIO_TWIML_APP_SID,
      incomingAllow: true, // allow incoming calls too
    });

    const token = new AccessToken(
      TWILIO_ACCOUNT_SID,
      TWILIO_API_KEY_SID,
      TWILIO_API_KEY_SECRET,
      {
        identity,
        ttl: 3600, // 1 hour expiry
      }
    );

    token.addGrant(voiceGrant);

    console.log(`[/token] Issued token for identity: ${identity}`);
    res.json({ token: token.toJwt(), identity });

  } catch (err) {
    console.error('[/token] Error:', err.message);
    res.status(500).json({ error: err.message });
  }
});

// ─────────────────────────────────────────────────────────────
// POST /voice  →  TwiML webhook Twilio calls when a call starts
//   Twilio sends: To, From, CallSid, etc.
// ─────────────────────────────────────────────────────────────
app.post('/voice', (req, res) => {
  const to = req.body.To;
  const from = TWILIO_PHONE_NUMBER;

  console.log(`[/voice] Outbound call → To: ${to}, From: ${from}`);

  const twiml = new twilio.twiml.VoiceResponse();

  if (to) {
    const dial = twiml.dial({ callerId: from, answerOnBridge: true });
    // If the "To" is a client identity (not a phone number), use <Client>
    if (to.startsWith('client:')) {
      dial.client(to.replace('client:', ''));
    } else {
      // Otherwise it's a real phone number → dial PSTN
      dial.number(to);
    }
  } else {
    twiml.say('No destination number provided. Goodbye.');
  }

  res.type('text/xml');
  res.send(twiml.toString());
});

// ─────────────────────────────────────────────────────────────
// Start server
// ─────────────────────────────────────────────────────────────
app.listen(PORT, () => {
  console.log(`
╔══════════════════════════════════════════╗
║       Ringamo Backend — Running          ║
║  Health : http://localhost:${PORT}/health   ║
║  Token  : POST /token                   ║
║  Voice  : POST /voice                   ║
╚══════════════════════════════════════════╝
  `);
});
