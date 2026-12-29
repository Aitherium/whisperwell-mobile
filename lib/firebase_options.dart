// Modified for Whisperwell (OccupySaaS) from upstream zulip/zulip-flutter.
// Kandra Labs' hardcoded Firebase project credentials have been removed.
// Configure OccupySaaS's self-hosted FCM/APNs push project via `--dart-define`.

import 'package:firebase_core/firebase_core.dart';

const _fcmProjectNumber =
  String.fromEnvironment('WHISPERWELL_FCM_MESSAGING_SENDER_ID');
const _fcmProjectId =
  String.fromEnvironment('WHISPERWELL_FCM_PROJECT_ID');
const _fcmApiKey =
  String.fromEnvironment('WHISPERWELL_FCM_API_KEY');
const _fcmAndroidAppId =
  String.fromEnvironment('WHISPERWELL_FCM_ANDROID_APP_ID');
const _fcmIosAppId =
  String.fromEnvironment('WHISPERWELL_FCM_IOS_APP_ID');

/// Whether Android push notifications (FCM) are configured for this build
/// via `--dart-define=WHISPERWELL_FCM_*` (OccupySaaS self-hosted push gateway).
const kWhisperwellPushConfiguredAndroid =
  _fcmProjectNumber != '' &&
  _fcmProjectId != '' &&
  _fcmApiKey != '' &&
  _fcmAndroidAppId != '';

/// Whether iOS push notification token binding (APNs) is configured for this
/// build via `--dart-define=WHISPERWELL_FCM_*`.
const kWhisperwellPushConfiguredIos =
  _fcmProjectNumber != '' &&
  _fcmProjectId != '' &&
  _fcmApiKey != '' &&
  _fcmIosAppId != '';

/// Configuration used for receiving notifications on Android via OccupySaaS's
/// self-hosted FCM project.
///
/// Returns null when `WHISPERWELL_FCM_*` `--dart-define`s are not provided,
/// ensuring unconfigured builds never fall back to Kandra Labs' hosted
/// push bouncer or upstream Firebase project.
const FirebaseOptions? kFirebaseOptionsAndroid = kWhisperwellPushConfiguredAndroid
  ? FirebaseOptions(
      appId: _fcmAndroidAppId,
      messagingSenderId: _fcmProjectNumber,
      projectId: _fcmProjectId,
      apiKey: _fcmApiKey,
    )
  : null;

/// Configuration used for obtaining the APNs notification token on iOS via
/// OccupySaaS's Firebase binding.
///
/// Returns null when `WHISPERWELL_FCM_*` `--dart-define`s are not provided.
const FirebaseOptions? kFirebaseOptionsIos = kWhisperwellPushConfiguredIos
  ? FirebaseOptions(
      appId: _fcmIosAppId,
      messagingSenderId: _fcmProjectNumber,
      projectId: _fcmProjectId,
      apiKey: _fcmApiKey,
    )
  : null;
