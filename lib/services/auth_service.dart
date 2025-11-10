// Platform-aware export. Uses the Firebase-backed implementation on native
// (IO) platforms and a lightweight stub on web to avoid web/desktop plugin
// compilation issues during development.
export 'auth_service_io.dart' if (dart.library.html) 'auth_service_web.dart';
