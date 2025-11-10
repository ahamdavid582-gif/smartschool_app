# Cloud Functions for SmartSchool OTP registration

This folder contains two HTTPS Cloud Functions to support OTP-based registration:

- `requestRegistration` (POST): accepts JSON { email } and generates a 6-digit OTP, stores a hashed version in `registration_codes/{email}`, and sends the OTP to the email via SendGrid (if configured). If SendGrid is not configured, the OTP is logged to the function logs (not secure) for development.

- `verifyRegistrationOtp` (POST): accepts JSON { email, otp }, verifies the OTP, creates a Firebase Auth user (if not already created) with emailVerified=true, creates/merges a `users/{uid}` Firestore document with `authorized: false`, and returns a `customToken` that the client can use to sign in.

Deployment steps (requires Firebase CLI):

1. Install Firebase CLI and login:
   ```bash
   npm install -g firebase-tools
   firebase login
   ```

2. Set project and functions region as needed, then deploy functions:
   ```bash
   cd functions
   npm install
   firebase deploy --only functions
   ```

3. Configure SendGrid (recommended):
   - Set the environment variables for functions:
     ```bash
     firebase functions:config:set sendgrid.key="YOUR_SENDGRID_KEY" sendgrid.sender="no-reply@yourdomain.com"
     ```
   - Alternatively, set `SENDGRID_API_KEY` and `SENDER_EMAIL` as environment variables in your deploy process or in your hosting environment.

Notes:
- The functions use `registration_codes/{email}` to store the hashed OTP. OTPs expire after `OTP_TTL_MINUTES` (defaults to 15). You can set that via the `OTP_TTL_MINUTES` environment variable.
- The verify function creates a Firestore `users/{uid}` document with `authorized: false`. An admin should flip `authorized` to `true` to allow the user to sign in. The client will sign in with the returned `customToken`, but the app checks the `authorized` flag and will sign out if not authorized.

Client integration:
- After deploying functions, set the `FUNCTIONS_BASE_URL` build-time environment variable when building the app. For example, if the HTTPS function URL is `https://us-central1-YOUR_PROJECT.cloudfunctions.net`, set:
  - For Flutter run: `flutter run -d chrome --dart-define=FUNCTIONS_BASE_URL=https://us-central1-YOUR_PROJECT.cloudfunctions.net`
  - For release builds: `flutter build apk --dart-define=FUNCTIONS_BASE_URL=https://us-central1-YOUR_PROJECT.cloudfunctions.net`

Security:
- Do not commit your SendGrid API key. Use Firebase functions config or environment variables.
- Consider limiting requests to `requestRegistration` to avoid abuse (rate-limit by IP or by email) and monitor `registration_codes` collection for attacks.
