# RideX Captain – Phase 3 Google Maps setup

## Shared Google Cloud project

Reuse the existing RideX project (same as Customer App `com.innoitlabs.ridex`).

Captain Android package: `com.innoitlabs.ridex.captain`  
Captain iOS bundle: `com.innoitlabs.ridex.captain`

## Android Maps SDK key

1. Copy `android/secrets.properties.example` → `android/secrets.properties`
2. Set `MAPS_API_KEY=` to your Android Maps SDK key (same key as Customer if it allows both package names + SHA-1s)
3. Restrict the key to:
   - Maps SDK for Android
   - Package `com.innoitlabs.ridex.captain`
   - Debug and release SHA-1 fingerprints
4. Confirm Google Cloud billing is active

Gradle injects the key into `AndroidManifest` via `manifestPlaceholders["MAPS_API_KEY"]`.

## iOS Maps SDK key

1. Copy `ios/Flutter/Secrets.xcconfig.example` → `ios/Flutter/Secrets.xcconfig`
2. Set `MAPS_API_KEY=` to a **separately restricted** iOS Maps SDK key
3. Restrict to bundle `com.innoitlabs.ridex.captain` and Maps SDK for iOS
4. `AppDelegate` calls `GMSServices.provideAPIKey` from `GMSApiKey` in Info.plist

## Blank map troubleshooting

Check Logcat for:

- `API_KEY_INVALID`
- `Authorization failure`
- `BillingNotEnabled`

Verify package name, SHA-1, Maps SDK enablement, and that the key is present in the merged manifest.

## Important

- Do not put Maps keys in Dart source.
- Do not put Routes API server keys in the mobile app.
- Initial map camera may briefly show a wide India overview until the first GPS fix; it is not a fake “current location”.
