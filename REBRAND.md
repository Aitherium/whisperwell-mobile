# Whisperwell Mobile & Desktop — Rebrand & Release Guide

**Whisperwell** is OccupySaaS's cross-platform team messaging client (Android, iOS, Linux, macOS, Windows) derived from upstream [`zulip/zulip-flutter`](https://github.com/zulip/zulip-flutter) under the Apache License, Version 2.0.

It is configured out of the box to connect to **`openaw.org` Workspaces (`AitherRelayZulip`)**, self-hosted Whisperwell servers, and any standard Zulip-compatible `/api/v1/*` server.

---

## 1. Upstream Provenance & Apache-2.0 Compliance

| Field | Value |
| --- | --- |
| Upstream Repository | `https://github.com/zulip/zulip-flutter` |
| Upstream Base Commit | `e822dcfcf15d6ec4b1cc5aa53a0e42aa439cd31f` (2026-12-07) |
| License | Apache License, Version 2.0 (`LICENSE` preserved verbatim) |
| Attribution File | [`NOTICE`](./NOTICE) |
| Publisher Entity | OccupySaaS (D&B verified Play Store & App Store distribution) |

**Compliance summary:**
- `LICENSE` is untouched from upstream.
- `NOTICE` explicitly attributes Kandra Labs, Inc. and `zulip/zulip-flutter` (with exact upstream commit SHA) and records Apache-2.0 §6 trademark separation.
- Every modified source file carries a modification notice per Apache-2.0 §4(b).
- All bundled third-party font/library licenses (`assets/*/LICENSE*` and `lib/licenses.dart`) are preserved intact.

---

## 2. Rebranded Identifiers & Platform Metadata

| Platform / Surface | Upstream Value | Whisperwell Value | File(s) |
| --- | --- | --- | --- |
| **Android `applicationId`** | `com.zulipmobile` | `com.occupysaas.whisperwell` | `android/app/build.gradle.kts` |
| **Android App Label** | `Zulip` | `Whisperwell` | `android/app/src/main/AndroidManifest.xml` |
| **Android OAuth / Deep-Link Scheme** | `zulip://login` | `whisperwell://login` | `android/app/src/main/AndroidManifest.xml` |
| **Android Notification Sound Dir** | `Notifications/Zulip/` | `Notifications/Whisperwell/` | `android/app/src/main/kotlin/com/zulip/flutter/ZulipPlugin.kt`, `lib/notifications/android_display.dart` |
| **iOS Bundle Identifier** | `org.zulip.Zulip` | `com.occupysaas.whisperwell` | `ios/Runner.xcodeproj/project.pbxproj` |
| **iOS NotificationService Extension ID** | `org.zulip.Zulip.NotificationService` | `com.occupysaas.whisperwell.NotificationService` | `ios/Runner.xcodeproj/project.pbxproj` |
| **iOS RunnerUITests ID** | `org.zulip.Zulip.RunnerUITests` | `com.occupysaas.whisperwell.RunnerUITests` | `ios/Runner.xcodeproj/project.pbxproj` |
| **iOS Display / Bundle Name** | `Zulip` | `Whisperwell` | `ios/Runner/Info.plist` |
| **iOS Custom URL Scheme** | `org.zulip.Zulip` / `zulip` | `com.occupysaas.whisperwell` / `whisperwell` | `ios/Runner/Info.plist` |
| **iOS App Group ID** | `group.com.zulip.app` | `group.com.occupysaas.whisperwell` | `ios/Flutter/Zulip.xcconfig`, `lib/model/store.dart` |
| **iOS `DEVELOPMENT_TEAM`** | `66KHCWMEYB` (Kandra Labs) | *(cleared — set OccupySaaS Team ID in CI/Xcode)* | `ios/Flutter/Zulip.xcconfig` |
| **iOS Privacy Usage Strings** | `...Zulip messages.` | `...Whisperwell messages.` | `ios/Runner/Info.plist` |
| **macOS Product / Bundle ID** | `Zulip` / `com.zulip.flutter` | `Whisperwell` / `com.occupysaas.whisperwell` | `macos/Runner/Configs/AppInfo.xcconfig`, `macos/Runner/Info.plist`, `macos/Runner.xcodeproj/project.pbxproj`, `macos/Runner/Base.lproj/MainMenu.xib` |
| **Linux Binary / GTK App ID / Title** | `zulip` / `com.zulip.flutter` / `Zulip` | `whisperwell` / `com.occupysaas.whisperwell` / `Whisperwell` | `linux/CMakeLists.txt`, `linux/my_application.cc` |
| **Windows Binary / Product / Title** | `zulip` / `Zulip` | `whisperwell` / `Whisperwell` | `windows/CMakeLists.txt`, `windows/runner/main.cpp`, `windows/runner/Runner.rc` |
| **Patrol Integration Test IDs** | `Zulip` / `com.zulipmobile` / `org.zulip.Zulip` | `Whisperwell` / `com.occupysaas.whisperwell` | `pubspec.yaml` |
| **Flutter App Title & Release Notes** | `Zulip` / `zulip/zulip-flutter` | `Whisperwell` / `occupysaas/whisperwell-mobile` | `lib/widgets/app.dart`, `lib/widgets/about_zulip.dart` |
| **Onboarding Default Server Hint** | `your-org.zulipchat.com` | `https://www.openaw.org` (+ quick-fill button) | `lib/widgets/login.dart` |

### Intentionally Preserved Internal Namespaces
To minimize merge conflicts when tracking upstream `zulip/zulip-flutter` security and feature updates:
- The Dart package name in `pubspec.yaml` remains `name: zulip` (internal import prefix only; `publish_to: 'none'`).
- The Android Gradle `namespace` (`com.zulip.flutter`) and internal Kotlin/Pigeon package (`package com.zulip.flutter`) are preserved separately from the Play Store `applicationId` (`com.occupysaas.whisperwell`).
- Internal Android notification-tap Pigeon URIs (`zulip://notification`) remain internal to the app's native-to-Dart bridge and are not exposed as OS-level intent filters.

---

## 3. OAuth / ZeroAuthy OIDC & `openaw.org` Server Integration

- **OS-level custom URL scheme**: Android (`AndroidManifest.xml`), iOS (`ios/Runner/Info.plist`), and macOS (`macos/Runner/Info.plist`) register **`whisperwell://`** (`whisperwell://login`) exclusively, preventing OS deep-link collisions if a user also has the upstream Zulip app installed.
- **Dart web-auth handler**: Both `lib/widgets/app.dart` (`didPushRouteInformation`) and `lib/api/model/web_auth.dart` (`WebAuthPayload.parse`) accept **`whisperwell://login?...`** (ZeroAuthy OIDC / `openaw.org` Workspaces / `AitherRelayZulip`) as well as **`zulip://login?...`** for protocol compatibility.
- **Server compatibility**: `AddAccountPage` (`lib/widgets/login.dart`) displays Whisperwell branding, uses `https://www.openaw.org` as the default server hint, and provides a one-tap **Use openaw.org** action while allowing users to type any custom self-hosted Whisperwell or Zulip `/api/v1/*` server URL.

---

## 4. Push Notifications & Removal of Kandra Labs Bouncer

Upstream `zulip-flutter` hardcoded Kandra Labs' Firebase project (`zulip-android`, project number `835904834568`, public API key) in `lib/firebase_options.dart` and Kandra Labs' hosted `push.zulipchat.com` Curve25519 E2EE bouncer public key in `lib/model/push_device.dart`.

**All Kandra Labs push credentials have been stripped.** Whisperwell uses compile-time `--dart-define` configuration so OccupySaaS can operate its own self-hosted FCM + APNs push gateway without ever contacting `push.zulipchat.com`:

| `--dart-define` Variable | Purpose |
| --- | --- |
| `WHISPERWELL_FCM_PROJECT_ID` | OccupySaaS Firebase project ID (e.g., `occupysaas-whisperwell`) |
| `WHISPERWELL_FCM_MESSAGING_SENDER_ID` | OccupySaaS Firebase numeric sender ID |
| `WHISPERWELL_FCM_API_KEY` | OccupySaaS Firebase Web/Client API key |
| `WHISPERWELL_FCM_ANDROID_APP_ID` | Firebase Android App ID registered for `com.occupysaas.whisperwell` |
| `WHISPERWELL_FCM_IOS_APP_ID` | Firebase iOS App ID registered for `com.occupysaas.whisperwell` |
| `WHISPERWELL_BOUNCER_PUBLIC_KEY` | Base64-encoded 32-byte Curve25519 public key for OccupySaaS's E2EE push gateway |

### Guarded Behavior When Unconfigured
- If `WHISPERWELL_FCM_*` variables are omitted (e.g., local dev builds or open-source builds without push credentials), `ZulipBinding.firebaseOptionsForPlatform()` returns `null` and `NotificationService.start()` exits cleanly without initializing Firebase.
- If `WHISPERWELL_BOUNCER_PUBLIC_KEY` is omitted or invalid (not 32 decoded bytes), `ZulipBinding.pushBouncerPublicKey` returns `null` and `PushDeviceManager._registerToken()` skips E2EE bouncer token encryption cleanly.
- Legacy direct FCM/APNs registration (`addFcmToken` / `addApnsToken`) remains functional against servers with Zulip Feature Level < 468 when FCM/APNs credentials are supplied.

### Configuring OccupySaaS Self-Hosted Push
1. Create a Firebase project under OccupySaaS's Google Cloud organization and register Android app `com.occupysaas.whisperwell` and iOS app `com.occupysaas.whisperwell`.
2. In Apple Developer Portal (under OccupySaaS's D&B Team), generate an APNs Auth Key (`.p8`) for `com.occupysaas.whisperwell` and upload it to OccupySaaS's push gateway / `AitherRelayZulip`.
3. Provision a 32-byte Curve25519 keypair on OccupySaaS's push gateway and export the base64 public key into GitHub repository variable/secret `WHISPERWELL_BOUNCER_PUBLIC_KEY`.
4. Add the `WHISPERWELL_FCM_*` values to GitHub repository variables/secrets used by `.github/workflows/release-whisperwell.yml`.

---

## 5. Visual Assets Checklist (Required Before Public Store Submission)

> **Trademark requirement (Apache-2.0 §6):** Upstream Zulip app icons and monochrome notification icons remain in the repository strictly as temporary build placeholders. Replace ALL of the following with OccupySaaS Whisperwell artwork before publishing to Google Play or the Apple App Store:

- **Android launcher & adaptive icons**:
  - `android/app/src/main/res/mipmap-anydpi/ic_launcher.xml`
  - `android/app/src/main/res/mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher_background.webp`
  - `android/app/src/main/res/mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher_monochrome.webp`
- **Android notification status-bar icon**:
  - `android/app/src/main/res/drawable-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/zulip_notification.webp`
- **iOS AppIcon**:
  - `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-*.png`
- **macOS AppIcon**:
  - `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_*.png`
- **Windows Icon**:
  - `windows/runner/resources/app_icon.ico`
- **In-app brand colors & splash**:
  - `ios/Runner/Assets.xcassets/LaunchBackground.colorset/Contents.json`
  - `android/app/src/main/res/drawable/launch_background.xml`

---

## 6. Store-Release Checklist (OccupySaaS D&B)

### Repository Transfer & CI Secrets
1. Transfer or mirror repo to `occupysaas/whisperwell-mobile`.
2. Configure GitHub Actions Secrets in `occupysaas/whisperwell-mobile`:
   - **Android Signing**:
     - `ANDROID_KEYSTORE_BASE64` — base64-encoded JKS/PKCS12 upload keystore
     - `ANDROID_KEYSTORE_PASSWORD`
     - `ANDROID_KEY_ALIAS`
     - `ANDROID_KEY_PASSWORD`
   - **iOS Signing (OccupySaaS Apple Developer Org / D&B)**:
     - `APPLE_DEVELOPMENT_TEAM` — OccupySaaS 10-character Apple Team ID
     - `IOS_CERTIFICATE_BASE64` — base64-encoded Apple Distribution `.p12`
     - `IOS_CERTIFICATE_PASSWORD`
     - `IOS_PROVISIONING_PROFILE_BASE64` — App Store profile for `com.occupysaas.whisperwell`
     - `IOS_NOTIF_EXT_PROVISIONING_PROFILE_BASE64` — App Store profile for `com.occupysaas.whisperwell.NotificationService`
   - **Push Notifications (optional until self-hosted gateway is live)**:
     - `WHISPERWELL_FCM_PROJECT_ID`, `WHISPERWELL_FCM_MESSAGING_SENDER_ID`, `WHISPERWELL_FCM_API_KEY`, `WHISPERWELL_FCM_ANDROID_APP_ID`, `WHISPERWELL_FCM_IOS_APP_ID`, `WHISPERWELL_BOUNCER_PUBLIC_KEY`

### Google Play Console (OccupySaaS D&B)
- [ ] Create app with package name `com.occupysaas.whisperwell`.
- [ ] Enroll in Play App Signing and upload the release `.aab` produced by `.github/workflows/release-whisperwell.yml`.
- [ ] Replace placeholder launcher/notification icons with Whisperwell brand assets (§5).
- [ ] Complete Data Safety form, Privacy Policy URL (`https://www.openaw.org/privacy` or OccupySaaS policy), and account deletion disclosures.
- [ ] Register `whisperwell://login` as an allowed redirect URI in ZeroAuthy OIDC / `openaw.org`.

### Apple App Store Connect (OccupySaaS D&B)
- [ ] Register App IDs in OccupySaaS's Apple Developer account:
  - `com.occupysaas.whisperwell` (Capabilities: Push Notifications, App Groups -> `group.com.occupysaas.whisperwell`)
  - `com.occupysaas.whisperwell.NotificationService` (Capabilities: App Groups -> `group.com.occupysaas.whisperwell`)
- [ ] Register App Group `group.com.occupysaas.whisperwell`.
- [ ] Replace placeholder iOS `AppIcon.appiconset` assets with Whisperwell brand assets (§5).
- [ ] Set `aps-environment` to `production` in release provisioning / entitlements (handled automatically by Xcode export when using App Store provisioning profile).
- [ ] Upload signed `.ipa` via TestFlight, verify ZeroAuthy OIDC `whisperwell://login` flow and `openaw.org` workspace login, then submit for App Store Review.
