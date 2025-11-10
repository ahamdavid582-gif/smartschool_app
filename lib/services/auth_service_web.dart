import 'dart:async';
import 'dart:html' as html;

/// Minimal web/desktop stub for AuthService to allow running the UI
/// in environments where the Firebase web/native plugins fail to compile.
class _WebUser {
  final String? email;
  _WebUser(this.email);
}

class AuthService {
  AuthService._privateConstructor() {
    // restore persisted web user if present
    final saved = html.window.localStorage['smartschool_user_email'];
    if (saved != null && saved.isNotEmpty) {
      _current = _WebUser(saved);
      _controller.add(_current);
    } else {
      _controller.add(null);
    }
  }
  static final AuthService _instance = AuthService._privateConstructor();
  factory AuthService() => _instance;

  final StreamController<_WebUser?> _controller = StreamController.broadcast();
  _WebUser? _current;

  // Stream of a simple user-like object (has `email`), compatible with callers
  Stream<dynamic> get authStateChanges => _controller.stream;

  dynamic get currentUser => _current;

  Future<void> signIn(String email, String password) async {
    // fake sign-in
    _current = _WebUser(email);
    // persist simple email to localStorage so the web stub survives reloads
    try {
      html.window.localStorage['smartschool_user_email'] = email;
    } catch (_) {}
    _controller.add(_current);
    return Future.value();
  }

  Future<void> signUp(String email, String password) async {
    // fake sign-up -> sign-in
    _current = _WebUser(email);
    try {
      html.window.localStorage['smartschool_user_email'] = email;
    } catch (_) {}
    _controller.add(_current);
    return Future.value();
  }

  Future<void> sendEmailVerification() async {
    // no-op in web stub
    return Future.value();
  }

  Future<bool> isEmailVerified() async {
    // Always true in stub to avoid blocking test flows; change if needed for testing
    return Future.value(true);
  }

  Future<void> resendVerification(String email, String password) async {
    // no-op in web stub
    return Future.value();
  }

  Future<void> signOut() async {
    _current = null;
    try {
      html.window.localStorage.remove('smartschool_user_email');
    } catch (_) {}
    _controller.add(null);
    return Future.value();
  }
}
