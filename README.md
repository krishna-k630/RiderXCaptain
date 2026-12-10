# RideX Captain

Premium Flutter driver / provider application for the RideX platform.

**Package:** `ridex_captain`  
**Android / iOS ID:** `com.innoitlabs.ridex.captain`  
**Currency:** INR (₹)

## Phase status

- Phase 1: Foundation, auth, design system
- Phase 2: Registration & KYC
- **Phase 3 (current):** Captain shell, Google Maps, GPS, online/offline availability
- Phase 4–7: Ride requests, ride execution, earnings/wallet, backend prep

### Google Maps (native)

Set `MAPS_API_KEY` in `android/secrets.properties` (or `android/local.properties`) and `ios/Flutter/Secrets.xcconfig`.  
See `docs/phase3_maps.md`. Do not commit keys.

## Run (Phase 1)

```bash
flutter pub get
flutter run
```

Demo OTP (development only): `123456`  
Approved demo mobile: `9876543210`

Disable demo auth for production-like runs:

```bash
flutter run --dart-define=APP_ENV=production --dart-define=DEMO_AUTH_ENABLED=false
```

## Analyze & test

```bash
flutter analyze
flutter test
```

Do not commit API keys. See `.env.example`.
