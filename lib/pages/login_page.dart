// lib/pages/login_page.dart
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:cloud_firestore/cloud_firestore.dart';

class LoginPage extends StatefulWidget {
  final VoidCallback onLoginSuccess; 
  const LoginPage({super.key, required this.onLoginSuccess});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _loading = false;

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and password')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      await AuthService().signIn(email, password);
      // Extra safeguard: ensure the signed-in user is authorized in Firestore
      try {
        final uid = fb_auth.FirebaseAuth.instance.currentUser?.uid ?? (AuthService().currentUser?.uid ?? null);
        if (uid != null) {
          final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
          final data = doc.data();
          final authorized = data != null ? (data['authorized'] as bool? ?? false) : false;
          if (!authorized) {
            await AuthService().signOut();
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account not authorized. Contact an administrator.')));
            return;
          }
        }
      } catch (e) {
        // Firestore check failure: conservative approach - sign out and show error
        await AuthService().signOut();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Authorization check failed: $e')));
        return;
      }
      if (!mounted) return;
      Navigator.pop(context);
      widget.onLoginSuccess();
    } on fb_auth.FirebaseAuthException catch (e) {
      // Log full FirebaseAuthException for easier diagnosis in adb logcat
      debugPrint('FirebaseAuthException caught in LoginPage.login() - code: ${e.code}, message: ${e.message}');
      if (e.code == 'email-not-verified') {
        // Offer resend verification
        await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Email not verified'),
            content: const Text('Your email is not verified. Check your inbox or resend the verification email.'),
            actions: [
              TextButton(
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  try {
                    await AuthService().resendVerification(email, password);
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Verification email resent')));
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to resend: $e')));
                  }
                },
                child: const Text('Resend'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      } else {
        // Surface the error and also log details for adb capture
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? 'Sign-in failed')));
        debugPrint('FirebaseAuthException details: ${e.code} - ${e.message}');
      }
    } catch (e, st) {
      // Log unexpected errors with stack trace to help debugging via logcat
      debugPrint('Unexpected sign-in error: $e');
      debugPrint('Stack trace: $st');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sign-in error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 400,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('SmartSchool Login',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          TextField(
            controller: emailController,
            decoration: const InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: passwordController,
            decoration: const InputDecoration(
              labelText: 'Password',
              border: OutlineInputBorder(),
            ),
            obscureText: true,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : login,
              child: _loading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Login'),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: _showRegisterDialog,
                child: const Text('Register'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showRegisterDialog() async {
    final regEmail = TextEditingController();
    final regPassword = TextEditingController();
    var registering = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx2, setState2) {
        return AlertDialog(
          title: const Text('Register'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: regEmail, decoration: const InputDecoration(labelText: 'Email')),
              const SizedBox(height: 8),
              TextField(controller: regPassword, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            TextButton(
              onPressed: registering
                  ? null
                  : () async {
                      final email = regEmail.text.trim();
                      final password = regPassword.text;
                      if (email.isEmpty || password.isEmpty) return;
                      setState2(() => registering = true);
                      try {
                        // Use Firebase Auth built-in email verification flow.
                        // This will create the user, send the verification email and sign out.
                        await AuthService().signUp(email, password);
                        if (!mounted) return;
                        // Show dialog instructing the user to check their inbox.
                        await showDialog(
                          context: context,
                          builder: (ctxVerify) => AlertDialog(
                            title: const Text('Verify your email'),
                            content: const Text('A verification email was sent. Please click the link in the email to verify your address, then press "I have verified".'),
                            actions: [
                              TextButton(
                                onPressed: () async {
                                  // Resend verification: this will transiently sign in then sign out
                                  try {
                                    await AuthService().resendVerification(email, password);
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Verification email resent')));
                                  } catch (e) {
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to resend verification: $e')));
                                  }
                                },
                                child: const Text('Resend'),
                              ),
                              TextButton(
                                onPressed: () async {
                                  // Attempt to sign in — signIn will enforce emailVerified and will throw
                                  // with code 'email-not-verified' if the link wasn't clicked yet.
                                  try {
                                    await AuthService().signIn(email, password);
                                    if (!mounted) return;
                                    Navigator.of(ctxVerify).pop();
                                    Navigator.of(ctx).pop(); // close register dialog
                                    Navigator.pop(context); // close login dialog
                                    widget.onLoginSuccess();
                                  } on fb_auth.FirebaseAuthException catch (e) {
                                    debugPrint('signIn after verification check failed: ${e.code} - ${e.message}');
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? 'Verification check failed')));
                                  } catch (e, st) {
                                    debugPrint('Unexpected error during verification check: $e');
                                    debugPrint('Stack: $st');
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Verification check error: $e')));
                                  }
                                },
                                child: const Text('I have verified'),
                              ),
                              TextButton(onPressed: () => Navigator.of(ctxVerify).pop(), child: const Text('Close')),
                            ],
                          ),
                        );
                      } catch (e, st) {
                        // Log registration/sign-up failures for adb logcat
                        debugPrint('signUp/sendEmailVerification failed: $e');
                        debugPrint('Stack trace: $st');
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Registration failed: $e')));
                      } finally {
                        setState2(() => registering = false);
                      }
                    },
              child: registering ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Register'),
            ),
          ],
        );
      }),
    );
  }
}
