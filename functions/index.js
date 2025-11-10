const functions = require('firebase-functions');
const admin = require('firebase-admin');
const crypto = require('crypto');
const sgMail = require('@sendgrid/mail');

admin.initializeApp();

const db = admin.firestore();

// Configure via environment variables:
// SENDGRID_API_KEY, SENDER_EMAIL, OTP_TTL_MINUTES (defaults to 15)
const SENDGRID_API_KEY = process.env.SENDGRID_API_KEY;
const SENDER_EMAIL = process.env.SENDER_EMAIL || 'no-reply@example.com';
const OTP_TTL_MINUTES = parseInt(process.env.OTP_TTL_MINUTES || '15', 10);

if (SENDGRID_API_KEY) {
  sgMail.setApiKey(SENDGRID_API_KEY);
} else {
  console.warn('SENDGRID_API_KEY not configured; emails will not be sent.');
}

function generateOtp() {
  // 6-digit numeric OTP
  return Math.floor(100000 + Math.random() * 900000).toString();
}

function hashOtp(otp) {
  return crypto.createHash('sha256').update(otp).digest('hex');
}

exports.requestRegistration = functions.https.onRequest(async (req, res) => {
  try {
    if (req.method !== 'POST') return res.status(405).send('Method Not Allowed');
    const { email } = req.body || {};
    if (!email) return res.status(400).send('Missing email');

    const otp = generateOtp();
    const hashed = hashOtp(otp);
    const now = admin.firestore.Timestamp.now();
    const expiresAt = admin.firestore.Timestamp.fromDate(new Date(Date.now() + OTP_TTL_MINUTES * 60 * 1000));

    await db.collection('registration_codes').doc(email).set({
      hashedOtp: hashed,
      createdAt: now,
      expiresAt: expiresAt,
      attempts: 0,
    });

    // Send OTP via SendGrid if configured
    if (SENDGRID_API_KEY) {
      const msg = {
        to: email,
        from: SENDER_EMAIL,
        subject: 'Your SmartSchool registration code',
        text: `Your verification code is: ${otp}`,
        html: `<p>Your verification code is: <strong>${otp}</strong></p>`,
      };
      await sgMail.send(msg);
    } else {
      console.log(`OTP for ${email}: ${otp}`);
    }

    return res.status(200).json({ ok: true });
  } catch (err) {
    console.error('requestRegistration error', err);
    return res.status(500).send('Internal Server Error');
  }
});

exports.verifyRegistrationOtp = functions.https.onRequest(async (req, res) => {
  try {
    if (req.method !== 'POST') return res.status(405).send('Method Not Allowed');
    const { email, otp } = req.body || {};
    if (!email || !otp) return res.status(400).send('Missing email or otp');

    const docRef = db.collection('registration_codes').doc(email);
    const snap = await docRef.get();
    if (!snap.exists) return res.status(400).send('No OTP requested for this email');
    const data = snap.data();
    const now = admin.firestore.Timestamp.now();
    if (data.expiresAt && data.expiresAt.toMillis && data.expiresAt.toMillis() < now.toMillis()) {
      await docRef.delete();
      return res.status(400).send('OTP expired');
    }

    const hashed = hashOtp(otp);
    if (hashed !== data.hashedOtp) {
      // increment attempts
      const attempts = (data.attempts || 0) + 1;
      await docRef.update({ attempts });
      return res.status(400).send('Invalid OTP');
    }

    // OTP valid: create Firebase Auth user (if not exists) and create a custom token
    let userRecord;
    try {
      userRecord = await admin.auth().getUserByEmail(email);
    } catch (e) {
      // not found -> create
      userRecord = await admin.auth().createUser({ email, emailVerified: true });
    }

    // Create a users document in Firestore with authorized=false by default
    await db.collection('users').doc(userRecord.uid).set({
      email: email,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      authorized: false,
    }, { merge: true });

    const customToken = await admin.auth().createCustomToken(userRecord.uid);

    // delete OTP doc now that it's used
    await docRef.delete();

    return res.status(200).json({ customToken });
  } catch (err) {
    console.error('verifyRegistrationOtp error', err);
    return res.status(500).send('Internal Server Error');
  }
});
