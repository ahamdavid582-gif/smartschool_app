// Platform-aware export: use the Firebase-backed implementation on IO
// platforms and a lightweight in-memory stub on web/desktop to avoid
// compiling Firebase web/native plugins during development.
export 'firestore_data_service_io.dart' if (dart.library.html) 'firestore_data_service_web.dart';
