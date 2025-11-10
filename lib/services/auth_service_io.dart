import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthService {
  AuthService._privateConstructor();
  static final AuthService _instance = AuthService._privateConstructor();
  factory AuthService() => _instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    // refresh user to get latest emailVerified state
    await cred.user?.reload();
    final u = _auth.currentUser ?? cred.user;
    if (u != null && !u.emailVerified) {
      // sign out to prevent unverified access
      await _auth.signOut();
      throw FirebaseAuthException(code: 'email-not-verified', message: 'Please verify your email address before signing in.');
    }
    // ensure user is authorized in Firestore users collection
    try {
      final uid = cred.user?.uid;
      if (uid != null) {
        final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
        final data = doc.data();
        final authorized = data != null ? (data['authorized'] as bool? ?? false) : false;
        if (!authorized) {
          await _auth.signOut();
          throw FirebaseAuthException(code: 'not-authorized', message: 'Your account is not authorized. Contact an administrator.');
        }
      }
    } catch (e) {
      // If Firestore check fails, conservative behavior: sign out and block
      await _auth.signOut();
      rethrow;
    }
    return cred;
  }

  Future<UserCredential> signUp(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    try {
      final uid = cred.user?.uid;
      if (uid != null) {
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      // best-effort: if writing user doc fails, continue without stopping sign-up
      print('Failed to write user doc: $e');
    }

    // send email verification and sign out so the user must verify their email
    try {
      await cred.user?.sendEmailVerification();
    } catch (e) {
      print('Failed to send email verification: $e');
    }
    // sign out to enforce verification before usage
    await _auth.signOut();
    return cred;
  }

  /// Send a verification email to the currently signed-in user (if any).
  Future<void> sendEmailVerification() async {
    final u = _auth.currentUser;
    if (u != null && !u.emailVerified) {
      await u.sendEmailVerification();
    }
  }

  /// Reload the current user data from Firebase and return whether the email is verified.
  Future<bool> isEmailVerified() async {
    final u = _auth.currentUser;
    if (u == null) return false;
    await u.reload();
    return _auth.currentUser?.emailVerified ?? u.emailVerified;
  }

  /// Resend a verification email by signing in transiently (will sign out again).
  Future<void> resendVerification(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    try {
      await cred.user?.sendEmailVerification();
    } finally {
      // ensure we sign out so the app enforces verification before normal use
      await _auth.signOut();
    }
  }

  /// Request a registration OTP to be sent to [email].
  /// This calls a callable Cloud Function 'requestRegistration' which must be
  /// deployed in your Firebase project. The function should generate and send
  /// an OTP to the email address and store a hashed/expiring code server-side.
  Future<void> requestRegistration(String email) async {
    // Calls an HTTPS Cloud Function endpoint. Set the endpoint URL via
    // the FUNCTIONS_BASE_URL environment variable at build time or edit
    // the _functionsBaseUrl constant below with your deployed functions URL.
    const _functionsBaseUrl = String.fromEnvironment('FUNCTIONS_BASE_URL', defaultValue: '');
    if (_functionsBaseUrl.isEmpty) throw Exception('FUNCTIONS_BASE_URL not configured');
    final url = Uri.parse('$_functionsBaseUrl/requestRegistration');
    final res = await http.post(url, headers: {'Content-Type': 'application/json'}, body: jsonEncode({'email': email}));
    if (res.statusCode != 200) throw Exception('requestRegistration failed: ${res.statusCode} ${res.body}');
  }

  /// Verify the registration OTP. Calls a Cloud Function 'verifyRegistrationOtp'
  /// which should validate the OTP, create the Firebase Auth user via the
  /// Admin SDK, and return a customToken for immediate sign-in.
  /// On success this method signs the client in using the returned custom token.
  Future<void> verifyRegistrationOtp(String email, String otp) async {
    const _functionsBaseUrl = String.fromEnvironment('FUNCTIONS_BASE_URL', defaultValue: '');
    if (_functionsBaseUrl.isEmpty) throw Exception('FUNCTIONS_BASE_URL not configured');
    final url = Uri.parse('$_functionsBaseUrl/verifyRegistrationOtp');
    final res = await http.post(url, headers: {'Content-Type': 'application/json'}, body: jsonEncode({'email': email, 'otp': otp}));
    if (res.statusCode != 200) throw Exception('verifyRegistrationOtp failed: ${res.statusCode} ${res.body}');
    final data = jsonDecode(res.body) as Map<String, dynamic>?;
    final token = data != null ? data['customToken'] as String? : null;
    if (token == null) throw Exception('No customToken returned from server');
    // Sign in with the custom token so the client receives a persistent session
    await _auth.signInWithCustomToken(token);

    // After signing in, confirm the user is authorized in Firestore
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final data2 = doc.data();
      final authorized = data2 != null ? (data2['authorized'] as bool? ?? false) : false;
      if (!authorized) {
        await _auth.signOut();
        throw FirebaseAuthException(code: 'not-authorized', message: 'Your account is not authorized. Contact an administrator.');
      }
    }
  }

  Future<void> signOut() async {
    return await _auth.signOut();
  }
}
