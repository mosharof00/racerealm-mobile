import 'package:firebase_core/firebase_core.dart';

/// Build configuration for this app's Firebase project.
FirebaseOptions? firebaseOptionsFromEnvironment() {
  const apiKey = String.fromEnvironment('RACE_REALM_FIREBASE_API_KEY');
  const appId = String.fromEnvironment('RACE_REALM_FIREBASE_APP_ID');
  const senderId = String.fromEnvironment('RACE_REALM_FIREBASE_SENDER_ID');
  const projectId = String.fromEnvironment('RACE_REALM_FIREBASE_PROJECT_ID');

  final values = [apiKey, appId, senderId, projectId];
  if (values.every((value) => value.isEmpty)) return null;
  if (values.any((value) => value.isEmpty)) {
    throw StateError('Supply all four Race Realm Firebase build settings.');
  }

  return const FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: senderId,
    projectId: projectId,
  );
}
